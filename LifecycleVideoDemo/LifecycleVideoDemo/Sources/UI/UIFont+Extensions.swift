import UIKit

extension UIFont {
	func bold() -> UIFont {
		let descriptor = fontDescriptor.withSymbolicTraits(.traitBold) ?? fontDescriptor
		return UIFont(descriptor: descriptor, size: pointSize)
	}
}

