import UIKit

public final class SupplementaryContainer: UIStackView {
    
    private(set) var element: (UIView & SupplementaryElement)? = nil
    
    public func setElement<Element>(_ element: Element) where Element: UIView, Element: SupplementaryElement {
        guard self.element !== element else { return }
        
        removeElement()
        
        self.element = element
        addArrangedSubview(element)
        isHidden = false
    }
    
    public func removeElement(){
        guard let element else { return }
        
        removeArrangedSubview(element)
        element.removeFromSuperview()
        
        self.element = nil
        isHidden = true
    }
}

