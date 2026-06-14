import UIKit

// MARK: - ImageLoader
// Lightweight NSCache-backed async image loader.

final class ImageLoader {
    static let shared = ImageLoader()
    private init() {}

    private let cache = NSCache<NSString, UIImage>()
    private var inFlight: [String: [(UIImage?) -> Void]] = [:]
    private let lock = NSLock()

    @discardableResult
    func load(url urlString: String, completion: @escaping (UIImage?) -> Void) -> URLSessionDataTask? {
        let key = urlString as NSString

        // Cache hit
        if let cached = cache.object(forKey: key) {
            completion(cached)
            return nil
        }

        lock.lock()
        // Piggyback on in-flight request
        if inFlight[urlString] != nil {
            inFlight[urlString]?.append(completion)
            lock.unlock()
            return nil
        }
        inFlight[urlString] = [completion]
        lock.unlock()

        guard let url = URL(string: urlString) else {
            deliver(nil, for: urlString)
            return nil
        }

        let task = URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            let image = data.flatMap(UIImage.init)
            if let image = image {
                self?.cache.setObject(image, forKey: key)
            }
            self?.deliver(image, for: urlString)
        }
        task.resume()
        return task
    }

    func cancel(url urlString: String) {
        lock.lock()
        inFlight.removeValue(forKey: urlString)
        lock.unlock()
    }

    private func deliver(_ image: UIImage?, for urlString: String) {
        lock.lock()
        let callbacks = inFlight.removeValue(forKey: urlString) ?? []
        lock.unlock()
        DispatchQueue.main.async { callbacks.forEach { $0(image) } }
    }
}

// MARK: - UIImageView convenience

extension UIImageView {
    private static var taskKey = "ImageLoader.task"

    func setRemoteImage(url: String?, placeholder: UIImage? = nil) {
        image = placeholder
        guard let url = url else { return }
        ImageLoader.shared.load(url: url) { [weak self] img in
            guard let self = self else { return }
            UIView.transition(with: self, duration: 0.25, options: .transitionCrossDissolve) {
                self.image = img ?? placeholder
            }
        }
    }
}
