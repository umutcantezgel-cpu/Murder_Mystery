import Flutter
import UIKit
import UserNotifications

/// Ein Eintrag im Menü am App-Symbol trägt seine Adresse als Kennung (`mordakte://app/weiter`). Die App öffnet sie bei
/// sich selbst, damit sie denselben Weg nimmt wie eine Adresse aus dem Browser: Flutter macht daraus eine Route.
/// Ebenso die Meldung der Zeitung (AppDelegate.swift), wenn sie die App erst startet.
class SceneDelegate: FlutterSceneDelegate {
  private var gewaehlt: URL?

  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    gewaehlt = connectionOptions.shortcutItem.flatMap { URL(string: $0.type) } ?? connectionOptions.notificationResponse?.adresse
  }

  override func sceneDidBecomeActive(_ scene: UIScene) {
    super.sceneDidBecomeActive(scene)
    guard let adresse = gewaehlt else { return }
    gewaehlt = nil
    scene.open(adresse, options: nil)
  }

  override func windowScene(
    _ windowScene: UIWindowScene,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    guard let adresse = URL(string: shortcutItem.type) else { return completionHandler(false) }
    windowScene.open(adresse, options: nil, completionHandler: completionHandler)
  }
}
