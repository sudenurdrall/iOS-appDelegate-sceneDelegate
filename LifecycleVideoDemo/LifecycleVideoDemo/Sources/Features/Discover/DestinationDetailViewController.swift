import UIKit

final class DestinationDetailViewController: BaseViewController {
  
  private var destination: Destination

  private static var nextInstanceID: Int = 0
  private let instanceID: Int
  private let createdAt: Date
  
  private var didEnterBackgroundObserver: NSObjectProtocol?
  
  private let scrollView  = UIScrollView()
  private let contentView = UIView()
  
  private let heroView: UIView = {
    let v = UIView()
    v.clipsToBounds = true
    v.translatesAutoresizingMaskIntoConstraints = false
    return v
  }()
  
  private let heroBg: CAGradientLayer = {
    let g = CAGradientLayer()
    g.locations = [0, 1]
    return g
  }()
  
  private let heroImageView: UIImageView = {
    let iv = UIImageView()
    iv.contentMode = .scaleAspectFill
    iv.clipsToBounds = true
    iv.alpha = 0
    iv.translatesAutoresizingMaskIntoConstraints = false
    return iv
  }()
  
  private let heroFade: CAGradientLayer = {
    let g = CAGradientLayer()
    g.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(0.55).cgColor]
    g.locations = [0.5, 1.0]
    return g
  }()
  
  private let regionChip: UILabel = {
    let l = UILabel()
    l.font = .systemFont(ofSize: 12, weight: .semibold)
    l.textColor = .white
    l.backgroundColor = UIColor.white.withAlphaComponent(0.25)
    l.layer.cornerRadius = 10
    l.clipsToBounds = true
    l.textAlignment = .center
    l.translatesAutoresizingMaskIntoConstraints = false
    return l
  }()
  
  private let nameLabel: UILabel = {
    let l = UILabel()
    l.font = .systemFont(ofSize: 30, weight: .bold)
    l.textColor = .white
    l.numberOfLines = 0
    l.translatesAutoresizingMaskIntoConstraints = false
    return l
  }()
  
  private let extractLabel: UILabel = {
    let l = UILabel()
    l.font = .preferredFont(forTextStyle: .body)
    l.textColor = .secondaryLabel
    l.numberOfLines = 0
    l.translatesAutoresizingMaskIntoConstraints = false
    return l
  }()
  
  private let extractSpinner: UIActivityIndicatorView = {
    let a = UIActivityIndicatorView(style: .medium)
    a.hidesWhenStopped = true
    a.translatesAutoresizingMaskIntoConstraints = false
    return a
  }()
  
  private lazy var favouriteButton: UIButton = {
    var cfg = UIButton.Configuration.filled()
    cfg.cornerStyle = .large
    cfg.baseBackgroundColor = AppStyle.tintColor
    let btn = UIButton(configuration: cfg)
    btn.translatesAutoresizingMaskIntoConstraints = false
    btn.addTarget(self, action: #selector(favouriteTapped), for: .touchUpInside)
    return btn
  }()
  
  // MARK: Init
  
  init(destination: Destination) {
    Self.nextInstanceID += 1
    self.instanceID = Self.nextInstanceID
    self.createdAt = Date()
    self.destination = destination
    super.init(nibName: nil, bundle: nil)
    
    print("🧩 [DestinationDetailVC#\(instanceID)] init — destination=\(destination.slug) — isViewLoaded=\(isViewLoaded)")
    
    didEnterBackgroundObserver = NotificationCenter.default.addObserver(
      forName: UIApplication.didEnterBackgroundNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      guard let self else { return }
      print("🌙 [DestinationDetailVC#\(self.instanceID)] notification: didEnterBackground (detay ekranı açıkken geldi)")
    }
  }
  
  required init?(coder: NSCoder) { fatalError() }
  
  deinit {
    if let token = didEnterBackgroundObserver {
      NotificationCenter.default.removeObserver(token)
      didEnterBackgroundObserver = nil
    }
    
    let lifetimeSeconds = Int(Date().timeIntervalSince(createdAt))
    print("💥 [DestinationDetailVC#\(instanceID)] deinit — lifetime≈\(lifetimeSeconds)s (VC bellekten atıldı)")
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    view.backgroundColor = .systemBackground
    title = destination.name
    
    if isPresentedModally {
      navigationItem.rightBarButtonItem = UIBarButtonItem(
        barButtonSystemItem: .close, target: self, action: #selector(closeTapped))
    }
    
    setupLayout()
    populate()
    
    if destination.extract == nil {
      extractSpinner.startAnimating()
      WikipediaService.shared.fetchSummary(wikiTitle: destination.wikiTitle) { [weak self] s in
        guard let self = self else { return }
        self.extractSpinner.stopAnimating()
        if let s = s {
          self.destination.imageURL = s.thumbnail?.source ?? self.destination.imageURL
          self.destination.extract  = s.extract
          self.populate()
        }
      }
    }
  }
  
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)

    updateFavouriteButton()
  }
  
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)

    extractSpinner.stopAnimating()
    
    UserDefaults.standard.set(destination.slug, forKey: "lifecycleDemo.lastViewedDestination")
    
    print("👋 [DestinationDetailVC#\(instanceID)] viewWillDisappear — animated=\(animated) — isBeingDismissed=\(isBeingDismissed) — isMovingFromParent=\(isMovingFromParent)")
  }
  
  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
  
    print("👋 [DestinationDetailVC#\(instanceID)] viewDidDisappear — animated=\(animated)")
  }
  
  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    heroBg.frame   = heroView.bounds
    heroFade.frame = heroImageView.bounds
  }
  
  private func setupLayout() {
    scrollView.translatesAutoresizingMaskIntoConstraints = false
    contentView.translatesAutoresizingMaskIntoConstraints = false
    scrollView.addSubview(contentView)
    view.addSubview(scrollView)
    
    heroView.layer.insertSublayer(heroBg, at: 0)
    heroImageView.layer.addSublayer(heroFade)
    heroView.addSubview(heroImageView)
    heroView.addSubview(regionChip)
    heroView.addSubview(nameLabel)
    
    [heroView, extractSpinner, extractLabel, favouriteButton].forEach { contentView.addSubview($0) }
    
    NSLayoutConstraint.activate([
      scrollView.topAnchor.constraint(equalTo: view.topAnchor),
      scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
      
      contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
      contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
      contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
      contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
      contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
      
      // Hero section
      heroView.topAnchor.constraint(equalTo: contentView.topAnchor),
      heroView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      heroView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      heroView.heightAnchor.constraint(equalToConstant: 250),
      
      heroImageView.topAnchor.constraint(equalTo: heroView.topAnchor),
      heroImageView.leadingAnchor.constraint(equalTo: heroView.leadingAnchor),
      heroImageView.trailingAnchor.constraint(equalTo: heroView.trailingAnchor),
      heroImageView.bottomAnchor.constraint(equalTo: heroView.bottomAnchor),
      
      nameLabel.leadingAnchor.constraint(equalTo: heroView.leadingAnchor, constant: 20),
      nameLabel.trailingAnchor.constraint(equalTo: heroView.trailingAnchor, constant: -20),
      nameLabel.bottomAnchor.constraint(equalTo: heroView.bottomAnchor, constant: -18),
      
      regionChip.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
      regionChip.bottomAnchor.constraint(equalTo: nameLabel.topAnchor, constant: -8),
      regionChip.heightAnchor.constraint(equalToConstant: 24),
      regionChip.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
      
      // Body
      extractSpinner.topAnchor.constraint(equalTo: heroView.bottomAnchor, constant: 24),
      extractSpinner.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
      
      extractLabel.topAnchor.constraint(equalTo: heroView.bottomAnchor, constant: 24),
      extractLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
      extractLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
      
      favouriteButton.topAnchor.constraint(equalTo: extractLabel.bottomAnchor, constant: 28),
      favouriteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
      favouriteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
      favouriteButton.heightAnchor.constraint(equalToConstant: 52),
      favouriteButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -36),
    ])
  }
  
  
  private func populate() {
    nameLabel.text   = destination.name
    regionChip.text  = "  \(destination.region.rawValue)  "
    extractLabel.text = destination.extract
    
    let (c1, c2) = AppStyle.gradientColors(for: destination.slug)
    heroBg.colors     = [c1.cgColor, c2.cgColor]
    heroBg.startPoint = .init(x: 0, y: 0)
    heroBg.endPoint   = .init(x: 1, y: 1)
    
    if let url = destination.imageURL {
      heroImageView.alpha = 0
      ImageLoader.shared.load(url: url) { [weak self] img in
        guard let self = self else { return }
        self.heroImageView.image = img
        UIView.animate(withDuration: 0.4) { self.heroImageView.alpha = img != nil ? 1 : 0 }
      }
    }
    
    updateFavouriteButton()
  }
  
  private func updateFavouriteButton() {
    let isFav = FavoritesStore.shared.isFavourite(destination: destination.slug)
    var cfg = favouriteButton.configuration ?? .filled()
    cfg.title = isFav ? "Favorilerden Çıkar" : "Favorilere Ekle"
    cfg.image = UIImage(systemName: isFav ? "heart.slash.fill" : "heart.fill")
    cfg.imagePadding = 8
    cfg.baseBackgroundColor = isFav ? .systemGray : AppStyle.tintColor
    favouriteButton.configuration = cfg
  }
  
  @objc private func favouriteTapped() {
    FavoritesStore.shared.toggle(destination)
    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    updateFavouriteButton()
  }
  
  @objc private func closeTapped() {
    if isPresentedModally {
      navigationController?.dismiss(animated: true)
    } else {
      navigationController?.popViewController(animated: true)
    }
  }
  
  private var isPresentedModally: Bool {
    if let nav = navigationController, nav.presentingViewController != nil { return true }
    return presentingViewController != nil
  }
}
