package group.kleinfour.games.tarot

import android.app.Activity
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.res.Configuration
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    private var exportResult: MethodChannel.Result? = null
    private var exportSource: File? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "tarot/playthrough_export"
        ).setMethodCallHandler { call, result ->
            if (call.method == "save") {
                val path = call.arguments as? String
                if (path == null || exportResult != null) {
                    result.error("export_unavailable", null, null)
                } else {
                    savePlaythroughs(File(path), result)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun savePlaythroughs(source: File, result: MethodChannel.Result) {
        val picker = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/json"
            putExtra(Intent.EXTRA_TITLE, source.name)
        }
        exportSource = source
        exportResult = result
        try {
            startActivityForResult(picker, PLAYTHROUGH_EXPORT_REQUEST)
        } catch (error: android.content.ActivityNotFoundException) {
            exportSource = null
            exportResult = null
            result.error("export_unavailable", null, null)
        }
    }

    @Deprecated("Uses the activity result API provided by FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != PLAYTHROUGH_EXPORT_REQUEST) return
        val result = exportResult ?: return
        val source = exportSource
        val destination = data?.data
        if (resultCode != Activity.RESULT_OK || source == null || destination == null) {
            exportResult = null
            exportSource = null
            result.success(false)
            return
        }
        Thread {
            val failure = try {
                val output = contentResolver.openOutputStream(destination, "w")
                    ?: throw IOException("No destination stream")
                output.use { stream -> source.inputStream().use { it.copyTo(stream) } }
                null
            } catch (error: IOException) {
                error
            } catch (error: SecurityException) {
                error
            }
            runOnUiThread {
                exportResult = null
                exportSource = null
                if (failure == null) {
                    result.success(true)
                } else {
                    result.error("export_failed", null, null)
                }
            }
        }.start()
    }

    companion object {
        private const val PLAYTHROUGH_EXPORT_REQUEST = 7401
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        updateOrientation(resources.configuration)
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        updateOrientation(newConfig)
    }

    private fun updateOrientation(config: Configuration) {
        val orientation = if (config.smallestScreenWidthDp >= 600) {
            ActivityInfo.SCREEN_ORIENTATION_UNSPECIFIED
        } else {
            ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        }
        if (requestedOrientation != orientation) requestedOrientation = orientation
    }
}
