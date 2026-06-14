import UIKit

// MARK: - RootTabBarController
// Uygulamanın kök tab bar controller'ı.
// UITabBarController'dan türediği için BaseViewController'ı kullanamaz;
// lifecycle metodları kendi log() metoduyla console'a basılır.

final class RootTabBarController: UITabBarController {

    private func log(_ fn: String, _ extra: String? = nil) {
        let s = extra.map { " — \($0)" } ?? ""
        print("📱 [RootTabBarController] \(fn)\(s)")
    }

    // MARK: - Lifecycle

    init() {
        super.init(nibName: nil, bundle: nil)
        // debug
        log(#function)
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        // debug
        log(#function)
    }

    // Nib/Storyboard ile yaratılırsa çağrılır (bu projede genelde tetiklenmez).
    override func awakeFromNib() {
        super.awakeFromNib()
        log(#function)
    }

    // View ilk kez oluşturulurken çağrılır.
    override func loadView() {
        log(#function, "before super")
        super.loadView()
        view.accessibilityIdentifier = "RootTabBarController"
        log(#function, "after super")
    }

    deinit {
        // debug
        log("deinit")
    }

    override func viewDidLoad() {
        // debug
        log(#function)
        super.viewDidLoad()

        // Tab 1 — Keşfet (Discover)
        let discover = UINavigationController(rootViewController: DiscoverViewController())
        discover.navigationBar.prefersLargeTitles = true
        discover.tabBarItem = UITabBarItem(
            title: "Keşfet",
            image: UIImage(systemName: "globe.europe.africa"),
            tag: 0)

        // Tab 2 — Favoriler (Favourites)
        let favourites = UINavigationController(rootViewController: FavoritesViewController())
        favourites.navigationBar.prefersLargeTitles = true
        favourites.tabBarItem = UITabBarItem(
            title: "Favoriler",
            image: UIImage(systemName: "heart"),
            tag: 1)

        // Tab 3 — Ülkeler (Countries)
        let countries = UINavigationController(rootViewController: CountriesViewController())
        countries.navigationBar.prefersLargeTitles = true
        countries.tabBarItem = UITabBarItem(
            title: "Ülkeler",
            image: UIImage(systemName: "flag"),
            tag: 2)

        // Tab 4 — Lifecycle Demo
        let lifecycle = UINavigationController(rootViewController: CityGuideViewController())
        lifecycle.navigationBar.prefersLargeTitles = true
        lifecycle.tabBarItem = UITabBarItem(title: "Rehber", image: UIImage(systemName: "circle.dotted.circle"), tag: 3)

        viewControllers = [discover, favourites, countries, lifecycle]
    }

    override func viewWillAppear(_ animated: Bool) {
        // debug
        log(#function, "animated:\(animated)")
        super.viewWillAppear(animated)
    }

    override func viewDidAppear(_ animated: Bool) {
        // debug
        log(#function, "animated:\(animated)")
        super.viewDidAppear(animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        // debug
        log(#function, "animated:\(animated)")
        super.viewWillDisappear(animated)
    }

    override func viewDidDisappear(_ animated: Bool) {
        // debug
        log(#function, "animated:\(animated)")
        super.viewDidDisappear(animated)
    }
}
