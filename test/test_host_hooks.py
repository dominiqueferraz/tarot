import json
from pathlib import Path
import tempfile
import unittest

from bin.host_hooks import host_config


class HostHooksTest(unittest.TestCase):
    def setUp(self):
        scratch = tempfile.TemporaryDirectory()
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name).resolve()
        self.cache = self.root / "cache"
        self.options = {"user_defines": {"flutter_soloud": {"no_xiph_libs": True}}}
        for name in ("objective_c", "flutter_soloud"):
            hook = self.root / name / "hook/build.dart"
            hook.parent.mkdir(parents=True)
            hook.write_text(name)
        self.source = self.root / "flutter_soloud/src/audio.cpp"
        self.source.parent.mkdir()
        self.source.write_text("original")

    def checkout(self, name, version="1"):
        directory = self.root / name / ".dart_tool"
        directory.mkdir(parents=True)
        packages = ["flutter_soloud", "objective_c", "unrelated"]
        config = directory / "package_config.json"
        config.write_text(json.dumps({"packages": [
            {"name": "tarot_squared", "rootUri": "../"},
            *({"name": p, "rootUri": (self.root / p).as_uri()} for p in packages),
        ]}))
        config.with_name("package_graph.json").write_text(json.dumps({
            "roots": ["tarot_squared"],
            "packages": [
                {"name": "tarot_squared", "version": version, "dependencies": packages},
                *({"name": p, "dependencies": []} for p in packages),
            ],
        }))
        return config

    def test_reuse_across_worktrees_and_app_versions(self):
        first = host_config(self.checkout("first"), self.cache, b"clang", self.options)
        second = host_config(self.checkout("second", "2"), self.cache, b"clang", self.options)
        self.assertEqual(first, second)
        self.assertEqual(json.loads(first.with_name("pubspec.yaml").read_text())["hooks"], self.options)
        self.assertNotIn("unrelated", first.read_text())

    def test_build_inputs_invalidate_the_cache(self):
        config = self.checkout("work")
        initial = host_config(config, self.cache, b"clang", self.options)
        self.assertNotEqual(initial, host_config(config, self.cache, b"new SDK", self.options))
        self.assertNotEqual(initial, host_config(config, self.cache, b"clang", {}))
        self.source.write_text("modified")
        changed = host_config(config, self.cache, b"clang", self.options)
        self.assertNotEqual(initial, changed)
        (self.root / "flutter_soloud/hook/build.dart").write_text("new hook")
        self.assertNotEqual(changed, host_config(config, self.cache, b"clang", self.options))

    def test_inconsistent_cache_uses_regular_checkout(self):
        config = self.checkout("work")
        shared = host_config(config, self.cache, b"clang", self.options)
        shared.with_name("pubspec.yaml").write_text("{}")
        self.assertEqual(config, host_config(config, self.cache, b"clang", self.options))

    def test_new_hook_uses_regular_checkout(self):
        config = self.checkout("work")
        hook = self.root / "unrelated/hook/build.dart"
        hook.parent.mkdir(parents=True)
        hook.touch()
        self.assertEqual(config, host_config(config, self.cache, b"clang", self.options))
