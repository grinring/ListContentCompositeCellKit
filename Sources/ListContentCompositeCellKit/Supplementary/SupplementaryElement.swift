import UIKit

public protocol SupplementaryElement {}

public extension SupplementaryElement where Self: UIView {
    func show(animated: Bool = true){
        
        layer.removeAllAnimations()
        isHidden = false
        
        guard animated else {
            alpha = 1
            return
        }
        
        let duration = TimeInterval(floatLiteral: 0.25)
        UIView.animate(
            withDuration: duration, delay: .zero, options: [.beginFromCurrentState,.curveEaseInOut]) {
                self.alpha = 1
        }
    }
    
    func hide(animated: Bool = true){
        
        layer.removeAllAnimations()
        
        guard animated else {
            alpha = 0
            isHidden = true
            return
        }
        
        let duration = TimeInterval(floatLiteral: 0.25)
        UIView.animate(
            withDuration: duration,
            delay: .zero,
            options: [.beginFromCurrentState,.curveEaseInOut],
            animations: {
                self.alpha = 0
            },
            completion: { finished in
                guard finished, self.alpha == 0 else { return }
                self.isHidden = true
            }
        )
    }
}
