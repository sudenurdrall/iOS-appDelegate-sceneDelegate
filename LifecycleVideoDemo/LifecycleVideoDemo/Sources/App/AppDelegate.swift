import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
  
  func application(
    _ application: UIApplication,
    willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
  ) -> Bool {
    print("🧠 APP -> willFinishLaunching | Uygulama açılmaya başlıyor")

    registerDefaultUserPreferences()

    return true
  }
  
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    print("🧠 APP -> didFinishLaunching | Uygulama açıldı, genel kurulumlar yapılıyor")
    
    setupAppearance()
    setupDefaultDataIfNeeded()
    increaseOpenCount()
    setupQuickActions()
    
    return true
  }

//   MARK: - App State Lifecycle
  
//  func applicationDidBecomeActive(_ application: UIApplication) {
//    print("🟢 APP -> didBecomeActive | Uygulama aktif hale geldi")
//    
//    let openCount = UserDefaults.standard.integer(forKey: "openCount")
//    print("📊 APP -> Toplam açılış sayısı: \(openCount)")
//  }
//  
//  func applicationWillResignActive(_ application: UIApplication) {
//    print("🟡 APP -> willResignActive | Uygulama aktif durumdan çıkmak üzere")
//    
//    print("⏸ APP -> Geçici olarak işlemler durdurulabilir (örn: animasyon pause)")
//  }
//  
//  func applicationDidEnterBackground(_ application: UIApplication) {
//    print("🌙 APP -> didEnterBackground | Uygulama arka plana geçti")
//    
//    UserDefaults.standard.set(Date(), forKey: "lastBackgroundDate")
//    print("💾 APP -> Arka plana geçiş zamanı kaydedildi")
//  }
//  
//  func applicationWillEnterForeground(_ application: UIApplication) {
//    print("🌤 APP -> willEnterForeground | Uygulama geri dönüyor")
//    
//    if let lastDate = UserDefaults.standard.object(forKey: "lastBackgroundDate") as? Date {
//      let seconds = Int(Date().timeIntervalSince(lastDate))
//      print("⏱ APP -> Yaklaşık \(seconds) saniye arka planda kaldı")
//    }
//  }
}

private extension AppDelegate {
  func registerDefaultUserPreferences() {
    UserDefaults.standard.register(defaults: [
      "appTheme": "system",       // Sistem teması varsayılan
      "notificationsEnabled": true,
      "preferredLanguage": "tr"
    ])
    print("⚙️ APP -> registerDefaultUserPreferences | Varsayılan kullanıcı tercihleri yüklendi")
  }

  func setupAppearance() {
    UINavigationBar.appearance().prefersLargeTitles = true
    UINavigationBar.appearance().tintColor = .systemBlue
    UITabBar.appearance().tintColor = .systemBlue
    
    print("🎨 APP -> setupAppearance | Uygulamanın genel görünümü ayarlandı")
  }
  
  func setupDefaultDataIfNeeded() {
    let defaults = UserDefaults.standard
    
    if defaults.string(forKey: "lastViewedCity") == nil {
      defaults.set("İstanbul", forKey: "lastViewedCity")
      print("🏙 APP -> Varsayılan şehir İstanbul olarak kaydedildi")
    }
    
    if defaults.object(forKey: "openCount") == nil {
      defaults.set(0, forKey: "openCount")
      print("📦 APP -> İlk açılış için başlangıç verileri oluşturuldu")
    }
  }
  
  func increaseOpenCount() {
    let defaults = UserDefaults.standard
    let currentCount = defaults.integer(forKey: "openCount")
    let newCount = currentCount + 1
    defaults.set(newCount, forKey: "openCount")
    
    print("📈 APP -> increaseOpenCount | Yeni açılış sayısı: \(newCount)")
  }
  
  func setupQuickActions() {
    let popularCities = UIMutableApplicationShortcutItem(
      type: "popularCities",
      localizedTitle: "Popüler Şehirler",
      localizedSubtitle: "En çok bakılan şehirleri aç",
      icon: UIApplicationShortcutIcon(type: .favorite),
      userInfo: nil
    )
    
    let favorites = UIMutableApplicationShortcutItem(
      type: "favorites",
      localizedTitle: "Favoriler",
      localizedSubtitle: "Kaydettiğin şehirleri aç",
      icon: UIApplicationShortcutIcon(type: .love),
      userInfo: nil
    )
    
    UIApplication.shared.shortcutItems = [popularCities, favorites]
    
    print("⚡️ APP -> setupQuickActions | Ana ekran kısayolları oluşturuldu")
  }
}
