import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    print("🎬 SCENE -> willConnectTo | Scene bağlanıyor ve ilk arayüz hazırlanıyor")

    guard let windowScene = scene as? UIWindowScene else {
      print("❌ SCENE -> Gelen scene UIWindowScene değil")
      return
    }

    let window = UIWindow(windowScene: windowScene)
    window.rootViewController = RootTabBarController()
    window.makeKeyAndVisible()

    self.window = window

    print("🪟 SCENE -> RootTabBarController oluşturuldu ve ekrana basıldı")

    if let urlContext = connectionOptions.urlContexts.first {
      let url = urlContext.url
      print("🔗 SCENE -> Uygulama scene aşamasında deep link ile açıldı: \(url.absoluteString)")
    }

    if let shortcutItem = connectionOptions.shortcutItem {
      print("⚡️ SCENE -> Uygulama scene aşamasında quick action ile açıldı: \(shortcutItem.type)")
    }
  }

  func sceneDidDisconnect(_ scene: UIScene) {
    print("🔌 SCENE -> didDisconnect | Scene sistemden ayrıldı")
  }

  func sceneDidBecomeActive(_ scene: UIScene) {
    print("🟢 SCENE -> didBecomeActive | Scene aktif ve kullanıcıyla etkileşime hazır")

    let lastViewedCity = UserDefaults.standard.string(forKey: "lastViewedCity") ?? "İstanbul"
    print("🏙 SCENE -> Son görüntülenen şehir: \(lastViewedCity)")
  }

  func sceneWillResignActive(_ scene: UIScene) {
    print("🟡 SCENE -> willResignActive | Scene aktifliğini kaybetmek üzere")
  }

  func sceneWillEnterForeground(_ scene: UIScene) {
    print("🌤 SCENE -> willEnterForeground | Scene foreground'a geliyor")

    if let lastBg = UserDefaults.standard.object(forKey: "lastSceneBackgroundDate") as? Date {
      let seconds = Int(Date().timeIntervalSince(lastBg))
      print("⏱ SCENE -> Uygulama yaklaşık \(seconds) saniye arka planda kaldı")
    }
  }

  func sceneDidEnterBackground(_ scene: UIScene) {
    print("🌙 SCENE -> didEnterBackground | Scene arka plana geçti")

    UserDefaults.standard.set(Date(), forKey: "lastSceneBackgroundDate")
    print("💾 SCENE -> Scene arka plan zamanı kaydedildi")
  }
}
