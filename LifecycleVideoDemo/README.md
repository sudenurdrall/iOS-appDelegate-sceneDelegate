# LifecycleVideoDemo (UIKit)

Bu demo; günlük hayatta kullanılabilir mini bir **Todo** uygulaması gibi davranır, ama arka planda **iOS uygulama yaşam döngüsü + App States** event’lerini log’layarak sunum için hazırdır.

## İçerik

- **Tab bar + 4 ekran**
  - **Bugün**: Günlük özet + hızlı aksiyonlar + lifecycle “peek”
  - **Todo**: Kalıcı todo listesi (UserDefaults)
  - **Öğren**: Kısa/ücretsiz videolarla App State kavramlarını “metafor” olarak gösteren video feed (autoplay: tek cell)
  - **Loglar**: AppDelegate / SceneDelegate / ViewController event’lerini canlı liste

## Çalıştırma

1. Xcode ile `LifecycleVideoDemo/LifecycleVideoDemo.xcodeproj` dosyasını açın
2. Bir Simulator seçin ve **Run** edin

## Demo akışı (sunum için)

1. **Logs** tabına geçin ve log’ların aktığını gösterin
2. **Home’a gidip geri gelin**
   - `sceneDidEnterBackground`, `sceneWillEnterForeground`, `sceneDidBecomeActive` vb.
3. **Control Center / Bildirim Merkezi aç-kapat**
   - `Inactive` geçişleri (resign / become active) daha net görünür
4. **Öğren** tabında scroll yapın
   - `UICollectionView` cell reuse + autoplay koordinasyonu
5. **Settings** (gear ikonları) üzerinden
   - In-app logging / console logging / max event / autoplay ayarlarını değiştirin

## Lifecycle nerede?

- `LifecycleVideoDemo/LifecycleVideoDemo/Sources/App/AppDelegate.swift`
- `LifecycleVideoDemo/LifecycleVideoDemo/Sources/App/SceneDelegate.swift`
- Ekranların ViewController lifecycle method’ları:
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Today/TodayViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Todos/TodosViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Videos/VideoFeedViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Videos/VideoDetailViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Logs/LogsViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Settings/SettingsViewController.swift`
  - `LifecycleVideoDemo/LifecycleVideoDemo/Sources/UI/RootTabBarController.swift`

## Video URL’leri

Varsayılan olarak fallback URL’ler `LifecycleVideoDemo/LifecycleVideoDemo/Sources/Features/Videos/VideoItem.swift` içinde.

API’den çekmek için:

1. **Settings → Pixabay API key** alanından key gir
2. **Öğren** tabına dön ve refresh (↻) yap

İstek/response debug log’ları:

- Xcode console (`🌐 [Pixabay] ...`)
- App içi **Loglar** tabı → **Net** filtresi

## Not

Projeyi yeniden üretmek isterseniz: `ruby LifecycleVideoDemo/generate_project.rb`
