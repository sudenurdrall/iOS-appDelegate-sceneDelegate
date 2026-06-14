import UIKit

// MARK: - BaseViewController
//
// Bu proje storyboard/XIB kullanmadan (programmatic UI) kurulduğu için:
// - `awakeFromNib()` çoğu ekranda ÇALIŞMAZ (nib/storyboard tabanlı ekranlarda çalışır).
// - `loadView()` her ekranda ÇALIŞIR (view ilk kez oluşturulurken).
//
// İstediğin lifecycle metodları burada "tüm ekranlar" için tek yerden loglanır.
// Böylece Xcode Console + breakpoint ile sırayı kolayca izleyebilirsin.

class BaseViewController: UIViewController {

    // Log çıktısında kullanılacak ekran adı.
    // Subclass'ta override edilebilir; varsayılan olarak sınıf adını kullanır.
    var screenName: String { String(describing: type(of: self)) }

    // MARK: - init
    //
    // Ne işe yarar?
    // - VC instance'ı bellekte oluşturulduğu an çalışır.
    // - View henüz yüklenmemiştir (view == nil olabilir) → UI kurulumunu burada yapma.
    //
    // Burada ne yapılır? (örnek)
    // - Dependency injection (service/store/viewModel)
    // - State için başlangıç değerleri
    // - State restoration için identifier
    override init(nibName: String?, bundle: Bundle?) {
        super.init(nibName: nibName, bundle: bundle)
        restorationIdentifier = screenName
        logVC(#function)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        restorationIdentifier = screenName
        logVC("init(coder:)")
    }

    // MARK: - loadNib / awakeFromNib
    //
    // Ne işe yarar?
    // - VC storyboard/XIB'den yüklendiyse, nib load edildikten sonra çağrılır.
    //
    // Bu projede çoğu ekran programmatic olduğu için genelde tetiklenmez.
    override func awakeFromNib() {
        super.awakeFromNib()
        logVC(#function, "nib/storyboard kullanınca çalışır")
    }

    // MARK: - loadView
    //
    // Ne işe yarar?
    // - `view` ilk kez oluşturulurken çağrılır.
    // - Programmatic UI'da root view'ı burada üretmek mümkündür.
    //
    // Burada ne yapılır? (örnek)
    // - `view = UIView()` diyerek root view'ı elle kurmak
    // - Root view'a backgroundColor / accessibility identifier vermek
    override func loadView() {
        logVC(#function, "before super")
        super.loadView()

        // Örnek: debug için ekrana bir accessibilityIdentifier ver (UI testlerde de işe yarar).
        view.accessibilityIdentifier = screenName

        logVC(#function, "after super")
    }

    // MARK: - viewDidLoad
    //
    // Ne işe yarar?
    // - View hiyerarşisi belleğe yüklendikten SONRA, ekranda görünmeden ÖNCE çağrılır.
    // - Bu metod genelde sadece 1 kez çalışır.
    //
    // Burada ne yapılır? (örnek)
    // - Subview ekleme, constraint kurma
    // - Table/Collection register
    // - Delegate/DataSource atama
    // - Navigation item setup
    override func viewDidLoad() {
        super.viewDidLoad()
        logVC(#function)

        // Örnek: default arka plan (subclass isterse override edip değiştirir).
        if view.backgroundColor == nil {
            view.backgroundColor = .systemGroupedBackground
        }

        // Örnek: Back button'u sadeleştir (çoğu ekranda temiz görünür).
        navigationItem.backButtonDisplayMode = .minimal
    }

    // MARK: - viewWillAppear
    //
    // Ne işe yarar?
    // - Ekran her görüneceği zaman, görünmeden HEMEN ÖNCE çağrılır.
    //
    // Burada ne yapılır? (örnek)
    // - Ekrana her dönüşte data refresh (Favoriler gibi)
    // - NavigationBar görünümünü güncelleme
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        logVC(#function, "animated:\(animated)")
    }

    // MARK: - viewDidAppear
    //
    // Ne işe yarar?
    // - Ekran tamamen göründükten sonra çağrılır.
    //
    // Burada ne yapılır? (örnek)
    // - Timer/animasyon başlatmak (Discover heroTimer gibi)
    // - Analytics "screen_view" event
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        logVC(#function, "animated:\(animated)")
    }

    // MARK: - viewWillDisappear
    //
    // Ne işe yarar?
    // - Ekran kaybolmadan HEMEN ÖNCE çağrılır.
    //
    // Burada ne yapılır? (örnek)
    // - Timer/animasyon durdurmak
    // - Keyboard kapatmak (`endEditing(true)`)
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        logVC(#function, "animated:\(animated)")

        // Örnek: ekrandan çıkarken klavyeyi kapat.
        view.endEditing(true)
    }

    // MARK: - viewDidDisappear
    //
    // Ne işe yarar?
    // - Ekran tamamen kaybolduktan sonra çağrılır.
    //
    // Burada ne yapılır? (örnek)
    // - Basit state kaydı (son görülen ekran zamanı gibi)
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        logVC(#function, "animated:\(animated)")

        // Örnek: "en son ne zaman bu ekrandaydık?" bilgisini kaydet.
        UserDefaults.standard.set(Date(), forKey: "lifecycleDemo.lastSeen.\(screenName)")
    }

    // MARK: - deinit
    //
    // Ne işe yarar?
    // - VC bellekten atılırken çalışır.
    //
    // Burada ne yapılır? (örnek)
    // - Notification observer removal
    // - Timer invalidate
    deinit {
        logVC(#function)
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Logging

    /// Lifecycle olaylarını Xcode console'a yazar.
    ///
    ///     📱 [DiscoverViewController] viewDidLoad
    ///     📱 [DiscoverViewController] viewDidAppear — animated:true
    func logVC(_ fn: String = #function, _ extra: String? = nil) {
        let suffix = extra.map { " — \($0)" } ?? ""
        print("📱 [\(screenName)] \(fn)\(suffix)")
    }
}

