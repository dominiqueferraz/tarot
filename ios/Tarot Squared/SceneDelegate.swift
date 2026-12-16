import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  @available(iOS 27.0, *)
  override func supportedInterfaceOrientations(for windowScene: UIWindowScene) -> UIInterfaceOrientationMask {
    let size = windowScene.screen.bounds.size
    return windowScene.traitCollection.userInterfaceIdiom == .pad || min(size.width, size.height) >= 600
      ? .all : .portrait
  }
}
