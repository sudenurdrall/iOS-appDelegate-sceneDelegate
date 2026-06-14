import UIKit

enum AppStyle {
    /// Deep sky-blue — travel/explore primary colour
    static let tintColor = UIColor(red: 0.10, green: 0.48, blue: 0.90, alpha: 1.0)

    /// Deterministic gradient colour pair for a given slug/code string.
    /// Each unique string always maps to the same palette entry.
    static func gradientColors(for key: String) -> (UIColor, UIColor) {
        let palettes: [(UIColor, UIColor)] = [
            (UIColor(red: 0.13, green: 0.35, blue: 0.80, alpha: 1), UIColor(red: 0.38, green: 0.20, blue: 0.75, alpha: 1)),
            (UIColor(red: 0.90, green: 0.35, blue: 0.20, alpha: 1), UIColor(red: 0.80, green: 0.15, blue: 0.45, alpha: 1)),
            (UIColor(red: 0.10, green: 0.60, blue: 0.50, alpha: 1), UIColor(red: 0.10, green: 0.45, blue: 0.80, alpha: 1)),
            (UIColor(red: 0.85, green: 0.55, blue: 0.10, alpha: 1), UIColor(red: 0.85, green: 0.30, blue: 0.20, alpha: 1)),
            (UIColor(red: 0.25, green: 0.55, blue: 0.30, alpha: 1), UIColor(red: 0.10, green: 0.40, blue: 0.60, alpha: 1)),
            (UIColor(red: 0.50, green: 0.10, blue: 0.60, alpha: 1), UIColor(red: 0.85, green: 0.20, blue: 0.55, alpha: 1)),
        ]
        return palettes[abs(key.hashValue) % palettes.count]
    }

    static func apply() {
        UIView.appearance().tintColor = tintColor

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundEffect = UIBlurEffect(style: .systemMaterial)
        navAppearance.titleTextAttributes      = [.foregroundColor: UIColor.label]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor.label]

        UINavigationBar.appearance().standardAppearance   = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance    = navAppearance
        UINavigationBar.appearance().tintColor            = tintColor

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithDefaultBackground()
        tabAppearance.backgroundEffect = UIBlurEffect(style: .systemMaterial)
        UITabBar.appearance().standardAppearance = tabAppearance
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tabAppearance
        }
        UITabBar.appearance().tintColor = tintColor
    }
}
