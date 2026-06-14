import UIKit

final class DiscoverViewController: UIViewController {
  
  private var cities: [Destination] = Destination.popular
  private var featuredCities: [Destination] = []
  private var featuredIndex: Int = 0
  
  private var heroTimer: Timer?
  
  private let headerContainer = UIView()
  private let titleLabel = UILabel()
  private let subtitleLabel = UILabel()
  private let featuredCardView = UIView()
  private let featuredImageView = UIImageView()
  private let featuredNameLabel = UILabel()
  private let featuredRegionLabel = UILabel()
  private let collectionView: UICollectionView
  
  init() {
    let layout = UICollectionViewFlowLayout()
    layout.scrollDirection = .vertical
    layout.minimumLineSpacing = 12
    layout.minimumInteritemSpacing = 12
    self.collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
    
    super.init(nibName: nil, bundle: nil)
    print("🟣 VC -> init | DiscoverViewController oluşturuldu")
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  override func loadView() {
    super.loadView()
    print("⚪️ VC -> loadView | View hiyerarşisi oluşturuluyor")
    
    view = UIView()
    view.backgroundColor = .systemGroupedBackground
  }
  
  override func viewDidLoad() {
    super.viewDidLoad()
    print("🔵 VC -> viewDidLoad | Ekran ilk kez yüklendi, UI ve veri kuruluyor")
    
    title = "Keşfet"
    
    setupData()
    setupUI()
    setupConstraints()
    setupCollectionView()
    updateFeaturedCard()
    prefetchImages()
  }
  
  override func viewWillAppear(_ animated: Bool) {
    super.viewWillAppear(animated)
    print("🟡 VC -> viewWillAppear | Ekran görünmek üzere, son veriler hazırlanıyor")
    
    navigationController?.navigationBar.prefersLargeTitles = true
    
    refreshData()
  }
  
  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    print("🟢 VC -> viewDidAppear | Ekran tamamen göründü, timer başlatılıyor")
    
    startHeroTimer()
  }
  
  override func viewWillDisappear(_ animated: Bool) {
    super.viewWillDisappear(animated)
    print("🟠 VC -> viewWillDisappear | Ekran kaybolmak üzere, çalışan işler durduruluyor")
    
    stopHeroTimer()
  }
  
  override func viewDidDisappear(_ animated: Bool) {
    super.viewDidDisappear(animated)
    print("🔴 VC -> viewDidDisappear | Ekran tamamen kayboldu")
    
    print("📊 VC -> Bu ekranda toplam \(cities.count) şehir gösteriliyordu")
  }
  
  override func viewWillLayoutSubviews() {
    super.viewWillLayoutSubviews()
    
    if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
      let horizontalPadding: CGFloat = 16
      let spacing: CGFloat = 12
      let totalSpacing = spacing + (horizontalPadding * 2)
      let width = (view.bounds.width - totalSpacing) / 2
      layout.itemSize = CGSize(width: width, height: 110)
    }
  }
  
  deinit {
    stopHeroTimer()
    print("⚫️ VC -> deinit | DiscoverViewController memory'den temizlendi")
  }
}

private extension DiscoverViewController {
  
  func setupData() {
    featuredCities = Array(cities.prefix(5))
    print("📦 VC -> setupData | \(cities.count) şehir yüklendi, \(featuredCities.count) tanesi öne çıkarıldı")
  }
  
  func refreshData() {
    collectionView.reloadData()
  }
  
  func setupUI() {
    headerContainer.translatesAutoresizingMaskIntoConstraints = false
    
    titleLabel.text = "Şehirleri Keşfet"
    titleLabel.font = .systemFont(ofSize: 28, weight: .bold)
    titleLabel.textColor = .label
    titleLabel.translatesAutoresizingMaskIntoConstraints = false
    
    subtitleLabel.text = "Popüler destinasyonları incele ve detayları görüntüle"
    subtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
    subtitleLabel.textColor = .secondaryLabel
    subtitleLabel.numberOfLines = 0
    subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
    
    featuredCardView.backgroundColor = .systemBlue
    featuredCardView.layer.cornerRadius = 20
    featuredCardView.clipsToBounds = true
    featuredCardView.translatesAutoresizingMaskIntoConstraints = false
    
    featuredImageView.contentMode = .scaleAspectFill
    featuredImageView.clipsToBounds = true
    featuredImageView.alpha = 0
    featuredImageView.translatesAutoresizingMaskIntoConstraints = false
    
    featuredNameLabel.font = .systemFont(ofSize: 24, weight: .bold)
    featuredNameLabel.textColor = .white
    featuredNameLabel.translatesAutoresizingMaskIntoConstraints = false
    
    featuredRegionLabel.font = .systemFont(ofSize: 15, weight: .medium)
    featuredRegionLabel.textColor = UIColor.white.withAlphaComponent(0.85)
    featuredRegionLabel.translatesAutoresizingMaskIntoConstraints = false
    
    collectionView.backgroundColor = .clear
    collectionView.translatesAutoresizingMaskIntoConstraints = false
    
    view.addSubview(headerContainer)
    view.addSubview(featuredCardView)
    view.addSubview(collectionView)
    
    headerContainer.addSubview(titleLabel)
    headerContainer.addSubview(subtitleLabel)
    
    featuredCardView.addSubview(featuredImageView)
    featuredCardView.addSubview(featuredNameLabel)
    featuredCardView.addSubview(featuredRegionLabel)
    
    let tap = UITapGestureRecognizer(target: self, action: #selector(featuredCardTapped))
    featuredCardView.addGestureRecognizer(tap)
    
    print("🎨 VC -> setupUI | Arayüz bileşenleri oluşturuldu")
  }
  
  func setupConstraints() {
    NSLayoutConstraint.activate([
      headerContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
      headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
      headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
      
      titleLabel.topAnchor.constraint(equalTo: headerContainer.topAnchor),
      titleLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
      titleLabel.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
      
      subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
      subtitleLabel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor),
      subtitleLabel.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor),
      subtitleLabel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor),
      
      featuredCardView.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 20),
      featuredCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
      featuredCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
      featuredCardView.heightAnchor.constraint(equalToConstant: 180),
      
      featuredImageView.topAnchor.constraint(equalTo: featuredCardView.topAnchor),
      featuredImageView.leadingAnchor.constraint(equalTo: featuredCardView.leadingAnchor),
      featuredImageView.trailingAnchor.constraint(equalTo: featuredCardView.trailingAnchor),
      featuredImageView.bottomAnchor.constraint(equalTo: featuredCardView.bottomAnchor),
      
      featuredNameLabel.leadingAnchor.constraint(equalTo: featuredCardView.leadingAnchor, constant: 20),
      featuredNameLabel.trailingAnchor.constraint(equalTo: featuredCardView.trailingAnchor, constant: -20),
      featuredNameLabel.bottomAnchor.constraint(equalTo: featuredRegionLabel.topAnchor, constant: -6),
      
      featuredRegionLabel.leadingAnchor.constraint(equalTo: featuredCardView.leadingAnchor, constant: 20),
      featuredRegionLabel.trailingAnchor.constraint(equalTo: featuredCardView.trailingAnchor, constant: -20),
      featuredRegionLabel.bottomAnchor.constraint(equalTo: featuredCardView.bottomAnchor, constant: -20),
      
      collectionView.topAnchor.constraint(equalTo: featuredCardView.bottomAnchor, constant: 20),
      collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
      collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
      collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
    ])
    
    print("📐 VC -> setupConstraints | Constraint'ler kuruldu")
  }
  
  func setupCollectionView() {
    collectionView.register(CityCell.self, forCellWithReuseIdentifier: CityCell.reuseID)
    collectionView.dataSource = self
    collectionView.delegate = self
    
    print("🧩 VC -> setupCollectionView | CollectionView register/dataSource/delegate tamamlandı")
  }
}

private extension DiscoverViewController {
  
  func startHeroTimer() {
    guard heroTimer == nil else {
      print("⏱ VC -> startHeroTimer | Timer zaten çalışıyor")
      return
    }
    
    let timer = Timer(timeInterval: 3.5, repeats: true) { [weak self] _ in
      self?.showNextFeaturedCity()
    }
    timer.tolerance = 0.5
    RunLoop.main.add(timer, forMode: .common)
    heroTimer = timer
    
    print("⏱ VC -> startHeroTimer | Hero timer başlatıldı")
  }
  
  func stopHeroTimer() {
    guard heroTimer != nil else {
      print("⏱ VC -> stopHeroTimer | Aktif timer yok")
      return
    }
    
    heroTimer?.invalidate()
    heroTimer = nil
    
    print("⏱ VC -> stopHeroTimer | Hero timer durduruldu")
  }
  
  func showNextFeaturedCity() {
    guard !featuredCities.isEmpty else { return }
    
    featuredIndex = (featuredIndex + 1) % featuredCities.count
    updateFeaturedCard()
    
    let city = featuredCities[featuredIndex]
    print("🌆 VC -> showNextFeaturedCity | Öne çıkan şehir değişti: \(city.name)")
  }
  
  func updateFeaturedCard() {
    guard !featuredCities.isEmpty else { return }
    
    let city = featuredCities[featuredIndex]
    featuredNameLabel.text = city.name
    featuredRegionLabel.text = city.region.rawValue
    
    let colors = gradientColors(for: city.slug)
    let gradient = CAGradientLayer()
    gradient.frame = featuredCardView.bounds
    gradient.cornerRadius = 20
    gradient.colors = colors.map(\.cgColor)
    gradient.startPoint = CGPoint(x: 0, y: 0)
    gradient.endPoint = CGPoint(x: 1, y: 1)
    
    featuredCardView.layer.sublayers?.removeAll(where: { $0 is CAGradientLayer })
    featuredCardView.layer.insertSublayer(gradient, at: 0)
    
    // Resim varsa yükle, yoksa sadece gradient göster
    if let imageURL = city.imageURL {
      featuredImageView.alpha = 0
      ImageLoader.shared.load(url: imageURL) { [weak self] img in
        guard let self = self else { return }
        self.featuredImageView.image = img
        UIView.animate(withDuration: 0.4) { self.featuredImageView.alpha = img != nil ? 0.75 : 0 }
      }
    } else {
      featuredImageView.alpha = 0
      featuredImageView.image = nil
    }
  }
  
  func prefetchImages() {
    // İlk 20 şehir için Wikipedia'dan resim + açıklama çek
    for index in cities.indices.prefix(20) {
      guard cities[index].imageURL == nil else { continue }
      let wikiTitle = cities[index].wikiTitle
      WikipediaService.shared.fetchSummary(wikiTitle: wikiTitle) { [weak self] summary in
        guard let self = self, let summary = summary else { return }
        self.cities[index].imageURL = summary.thumbnail?.source
        self.cities[index].extract  = summary.extract
        // Featured card güncellensin
        if self.featuredCities.indices.contains(self.featuredIndex),
           self.featuredCities[self.featuredIndex].slug == self.cities[index].slug {
          self.updateFeaturedCard()
        }
        // İlgili collection view hücresini yenile
        if let ip = self.indexPath(for: index) {
          self.collectionView.reloadItems(at: [ip])
        }
      }
    }
    print("🌐 VC -> prefetchImages | İlk 20 şehir için resim isteği başlatıldı")
  }
  
  private func indexPath(for cityIndex: Int) -> IndexPath? {
    guard cityIndex < cities.count else { return nil }
    return IndexPath(item: cityIndex, section: 0)
  }
  
  func gradientColors(for slug: String) -> [UIColor] {
    switch slug {
    case "istanbul":
      return [.systemBlue, .systemIndigo]
    case "paris":
      return [.systemPink, .systemPurple]
    case "rome":
      return [.systemOrange, .systemRed]
    case "tokyo":
      return [.systemTeal, .systemBlue]
    default:
      return [.systemGray, .systemGray2]
    }
  }
}

// MARK: - Actions

private extension DiscoverViewController {
  
  @objc func featuredCardTapped() {
    guard !featuredCities.isEmpty else { return }
    
    let city = featuredCities[featuredIndex]
    UserDefaults.standard.set(city.name, forKey: "lastViewedCity")
    
    print("👆 VC -> featuredCardTapped | Öne çıkan şehir seçildi: \(city.name)")
    
    let detailVC = DestinationDetailViewController(destination: city)
    navigationController?.pushViewController(detailVC, animated: true)
  }
}

// MARK: - UICollectionViewDataSource

extension DiscoverViewController: UICollectionViewDataSource {
  
  func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
    cities.count
  }
  
  func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
    let city = cities[indexPath.item]
    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CityCell.reuseID, for: indexPath) as! CityCell
    cell.configure(with: city)
    return cell
  }
}

// MARK: - UICollectionViewDelegate

extension DiscoverViewController: UICollectionViewDelegate {
  
  func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
    let city = cities[indexPath.item]
    UserDefaults.standard.set(city.name, forKey: "lastViewedCity")
    
    print("👆 VC -> didSelectItemAt | Seçilen şehir: \(city.name)")
    
    let detailVC = DestinationDetailViewController(destination: city)
    navigationController?.pushViewController(detailVC, animated: true)
  }
}

// MARK: - CityCell

private final class CityCell: UICollectionViewCell {
  
  static let reuseID = "CityCell"
  
  private let cardView    = UIView()
  private let imageView   = UIImageView()
  private let fadeLayer   = CAGradientLayer()
  private let nameLabel   = UILabel()
  private let regionLabel = UILabel()
  
  override init(frame: CGRect) {
    super.init(frame: frame)
    
    contentView.backgroundColor = .clear
    
    cardView.backgroundColor = .systemBlue
    cardView.layer.cornerRadius = 16
    cardView.clipsToBounds = true
    cardView.translatesAutoresizingMaskIntoConstraints = false
    
    imageView.contentMode = .scaleAspectFill
    imageView.clipsToBounds = true
    imageView.alpha = 0
    imageView.translatesAutoresizingMaskIntoConstraints = false
    
    // Resmin üstüne karartma katmanı — metin okunabilirliği için
    fadeLayer.colors = [UIColor.clear.cgColor,
                        UIColor.black.withAlphaComponent(0.65).cgColor]
    fadeLayer.locations = [0.3, 1.0]
    
    nameLabel.font = .systemFont(ofSize: 15, weight: .bold)
    nameLabel.textColor = .white
    nameLabel.numberOfLines = 2
    nameLabel.translatesAutoresizingMaskIntoConstraints = false
    
    regionLabel.font = .systemFont(ofSize: 12, weight: .regular)
    regionLabel.textColor = UIColor.white.withAlphaComponent(0.85)
    regionLabel.translatesAutoresizingMaskIntoConstraints = false
    
    contentView.addSubview(cardView)
    cardView.addSubview(imageView)
    cardView.addSubview(nameLabel)
    cardView.addSubview(regionLabel)
    
    NSLayoutConstraint.activate([
      cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
      cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
      cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
      cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
      
      imageView.topAnchor.constraint(equalTo: cardView.topAnchor),
      imageView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor),
      imageView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor),
      imageView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor),
      
      nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
      nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
      nameLabel.bottomAnchor.constraint(equalTo: regionLabel.topAnchor, constant: -3),
      
      regionLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
      regionLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -12),
      regionLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12),
    ])
  }
  
  override func layoutSubviews() {
    super.layoutSubviews()
    fadeLayer.frame = cardView.bounds
    if fadeLayer.superlayer == nil {
      cardView.layer.addSublayer(fadeLayer)
    }
  }
  
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }
  
  func configure(with destination: Destination) {
    nameLabel.text   = destination.name
    regionLabel.text = destination.region.rawValue
    
    // Gradient arka plan rengi (resim yokken de güzel görünsün)
    cardView.backgroundColor = gradientColor(for: destination.slug)
    
    if let url = destination.imageURL {
      imageView.alpha = 0
      ImageLoader.shared.load(url: url) { [weak self] img in
        guard let self = self else { return }
        self.imageView.image = img
        UIView.animate(withDuration: 0.3) { self.imageView.alpha = img != nil ? 1 : 0 }
      }
    } else {
      imageView.alpha = 0
      imageView.image = nil
    }
  }
  
  private func gradientColor(for slug: String) -> UIColor {
    switch slug {
    case "istanbul":  return .systemIndigo
    case "paris":     return .systemPink
    case "rome":      return .systemOrange
    case "tokyo":     return .systemTeal
    case "london":    return .systemBlue
    case "barcelona": return .systemPurple
    case "new-york":  return .systemGray
    case "dubai":     return UIColor(red: 0.8, green: 0.6, blue: 0.2, alpha: 1)
    default:          return .systemBlue
    }
  }
}
