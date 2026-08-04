import UIKit

///
/// `UICollectionListCell` を参考に、任意のビューを表現することができるセル。
///
/// `UIListContentView` とカスタムビューを組み合わせ、`UIListContentView`の左側・下方にカスタムビューを配置できます。
///
/// ## Cellの作成
/// 次の例では、文字サイズを説明するコンテンツの下にスライダーを配置します。
/// ```swift
/// let cell = ListContentCompositeCell(frame: .zero)
///
/// var configuration = UIListContentConfiguration.cell()
/// configuration.text = "文字サイズ"
/// configuration.secondaryText = "表示する文字の大きさを調整します。"
///
/// let slider = UISlider()
/// slider.value = 17
///
/// cell.configure(
///     content: configuration,
///     accessoryPlacement: .below,
///     accessoryView: slider
/// )
/// ```
///
/// - Important: セルを構成する `mainContentView` の構成や、カスタムビューの位置をそれぞれ個別に変更することはできません。
/// 例えば、カスタムビューの位置や余白は`mainContentView`を構成する`UIListContentConfiguration`に依存しており、単体で変更すると、予期せぬレイアウトになる可能性があるからです。
/// セルの特定の要素を再構成したい時は、``configure(content:accessoryPlacement:accessoryView:)`` を呼び出してください。
///
/// ## 補助ビューの追加
/// このセルは、補助ビューを任意で表示することができます。
/// 次の例では、現在のスライダー値を表すラベルをリストコンテンツの横に表示します。
/// ```swift
/// let valueLabel = UpdatableTextSupplementaryLabel(
///     initialText: "17 pt",
///     appearance: .subdued
/// )
///
/// cell.setSupplementaryElement(valueLabel)
/// ```
/// 設定した補助要素は、``supplementaryElement`` から取得できます。
/// ```swift
/// if let valueLabel = cell.supplementaryElement
///     as? UpdatableTextSupplementaryLabel {
///     valueLabel.updateText("18 pt")
/// }
/// ```
/// 補助要素が不要になった場合は、次のように削除します。
/// ```swift
/// cell.removeSupplementaryElement()
/// ```
///
open class ListContentCompositeCell: UICollectionViewCell {
    // MARK: - Types
    
    ///
    /// カスタムビューを配置する位置。
    ///
    public enum CustomContentPlacement {
        /// テキストやサブテキストを含むヘッダコンテナの右側にカスタムビューを配置する場合に指定されるPlacement。
        case trailing
        /// テキストやサブテキストを含むヘッダコンテナの下方にカスタムビューを配置する場合に指定されるPlacement。
        case below
    }
    
    // MARK: - Containers
    
    ///
    /// セルの説明を担うコンテンツを包括するコンテナ。
    /// セルの上部に位置し、テキストやサブテキスト等で構成された `UIListContentView` と補助要素が水平方向に並ぶ。
    ///
    private lazy var descriptiveContentContainer: UIStackView = {
        let view = UIStackView(arrangedSubviews: [mainContentView,supplementaryContainer])
        view.axis = .horizontal
        view.distribution = .fill
        view.alignment = .fill
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isLayoutMarginsRelativeArrangement = true
        return view
    }()
    
    ///
    /// セルを構成するすべてのコンテナをまとめるセル全体のルートコンテナ。
    ///
    /// - Note: デフォルトでは、各コンテナは垂直方向に並びます。
    /// 並びを変更する場合は、``configure(listContentConfiguration:accessoryPlacement:accessoryView:)`` を用いてセルを再構成してください。
    ///
    private lazy var rootStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [descriptiveContentContainer,customContentViewContainer])
        stackView.axis = .vertical
        stackView.distribution = .fill
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.isLayoutMarginsRelativeArrangement = true
        return stackView
    }()
    
    ///
    /// 指定したビューを、スタックビューとセルから削除する。
    ///
    /// - Important: このメソッドは、`removeFromSuperview()` を呼び出すため、指定したビューをスタックビューだけでなくセルからも削除します。
    ///
    /// - Parameter subview: 削除したいビュー。
    /// - Parameter stackView: `subview` を保持しているスタックビュー。
    ///
    private func removeArrangedSubviewCompletely(_ subview: UIView, from stackView: UIStackView) {
        stackView.removeArrangedSubview(subview)
        subview.removeFromSuperview()
    }
    
    // MARK: -  init

    ///
    /// 指定されたFrameを持つCellを作成する。
    ///
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayout()
    }
    
    ///
    /// セルの背景と基本レイアウトを構築する
    ///
    private func setupLayout(){
        backgroundConfiguration = UIBackgroundConfiguration.listCell()
        
        contentView.addSubview(rootStackView)
        NSLayoutConstraint.activate([
            rootStackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            rootStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            rootStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            rootStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
    
    ///
    /// StoryboardまたはXIBからセルを復元します.
    ///
    /// - Important: このセルはInterface Builderからの生成をサポートしていません。このイニシャライザを呼び出すと実行時エラーになります。
    ///
    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    ///
    /// セルが再利用される前に、再利用すべきでない表示状態を初期化し、現在設定されている補助要素を削除します.
    ///
    open override func prepareForReuse() {
        super.prepareForReuse()
        removeSupplementaryElement()
    }
    
    // MARK: -  Cell Configuration
    
    ///
    /// `mainContentView` の構成と  `accessoryView` を設定します。
    ///
    /// - Parameters:
    ///   - configuration: リストコンテンツの構成。
    ///   - accessoryPlacement: `mainContentView` に対するカスタムビューの位置。デフォルトは `.below` です。
    ///   - accessoryView: セルに表示するカスタムビュー。
    ///
    /// - Note: `mainContentView`  が表示する標準的な画像・主テキスト・副テキスト領域の構成は `UIListContentConfiguration` を使用します。
    /// `mainContentView` の実態は  `UIListContentView`  です。
    ///
    open func configure(
        content configuration: UIListContentConfiguration,
        customContentPlacement: CustomContentPlacement = .below,
        customContent customContentView: UIView
    ) {
        self.mainContentConfiguration = configuration
        updateContainerArrangement(for: customContentPlacement)
        setCustomContentView(customContentView)
    }
    
    ///
    /// カスタムビューの位置と、その位置に応じた各コンテナの並びと余白を更新する。
    ///
    /// - Parameter placement: `mainContentView` に対する 更新したいカスタムビューの位置。
    ///
    private func updateContainerArrangement(for placement: CustomContentPlacement){
        switch placement {
        case .trailing:
            rootStackView.axis = .horizontal
            customContentViewContainer.axis = .horizontal
            applyInset(to: customContentViewContainer, applyDirections: [.top,.leading,.trailing,.bottom])
            applyInset(to: supplementaryContainer, applyDirections: [.top,.bottom])
        case .below:
            rootStackView.axis = .vertical
            customContentViewContainer.axis = .vertical
            applyInset(to: customContentViewContainer, applyDirections: [.leading,.trailing,.bottom])
            applyInset(to: supplementaryContainer, applyDirections: [.top,.trailing,.bottom])
        }
    }
    
    // MARK: -  mainContent
    
    ///
    /// `mainContentView` の構成。
    ///
    private(set) var mainContentConfiguration: UIListContentConfiguration = .cell() {
        // 値を更新すると、自動的に `mainContentView` を更新します。
        didSet{ mainContentView.configuration = mainContentConfiguration }
    }
    
    ///
    /// テキスト・セカンダリテキスト・画像など、セルの見出しとなるコンテンツを表示するビュー。
    ///
    /// - Note: mainContent は、UIKitの固有概念である UIListContentView が表示する標準的な画像・主テキスト・副テキスト領域を指します。
    ///
    private lazy var mainContentView: UIListContentView = {
        var configuration = mainContentConfiguration
        configuration.text = "mainContentViewText"
        let view = UIListContentView(configuration: configuration)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.setContentHuggingPriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return view
    }()
    
    // MARK: -  Custom View
    
    ///
    /// セルに表示するカスタムビュー。
    ///
    private var customContentView: UIView?
    
    ///
    /// カスタムビューを保持し、配置するコンテナ。
    ///
    private lazy var customContentViewContainer: UIStackView = {
        let view = UIStackView()
        view.axis = .vertical
        view.distribution = .fill
        view.alignment = .fill
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isLayoutMarginsRelativeArrangement = true
        return view
    }()
    
    ///
    /// 現在表示されているカスタムビューを、指定する新たなカスタムビューに置き換える。
    ///
    /// 引数に`nil`を指定することで、カスタムビューをコンテナ・セルから完全削除できます。
    ///
    /// - Parameter newAccessoryView: 置き換えようとするカスタムビュー。
    ///
    private func setCustomContentView(_ newCustomContentView: UIView?){
        if customContentView === newCustomContentView { return }
        // 古いカスタムビューの削除
        if let oldView = customContentView {
            removeArrangedSubviewCompletely(oldView, from: customContentViewContainer)
        }
        // 新しいカスタムビューの適用
        customContentView = newCustomContentView
        if let newCustomContentView {
            customContentViewContainer.addArrangedSubview(newCustomContentView)
        }
    }
    
    
    // MARK: -  Supplementary View
    
    ///
    /// セルに表示する補助ビューを保持するコンテナ。
    ///
    private let supplementaryContainer: SupplementaryContainer = {
        let stackView = SupplementaryContainer()
        stackView.axis = .horizontal
        stackView.distribution = .fill
        stackView.alignment = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.isHidden = true
        return stackView
    }()
    
    ///
    /// セルに現在設定されている補助要素。
    ///
    public var supplementaryElement: (UIView & SupplementaryElement)? {
        return supplementaryContainer.element
    }
    
    ///
    /// セルに表示する補助要素を設定する。
    ///
    /// すでに別の補助要素が設定されている場合は、既存の要素を削除してから新しい要素に置き換えます。
    ///
    /// - Parameter element: セルに表示する補助要素。
    ///
    public func setSupplementaryElement<Element>(_ element: Element) where Element: UIView, Element: SupplementaryElement{
        supplementaryContainer.setElement(element)
    }
    
    /// 現在セルに設定されている補助要素を削除する。
    ///
    /// 補助要素が設定されていない場合、このメソッドは何も行いません。
    ///
    public func removeSupplementaryElement(){
        supplementaryContainer.removeElement()
    }
}

// MARK: -  Insets
private extension ListContentCompositeCell{
    
    enum InsetDirection{
        case top,leading,trailing,bottom
    }
    
    private func applyInset(
        to view: UIView,
        applyDirections direction: Set<InsetDirection>,
        isSymmetricalMargin: Bool = true
    ){
        let directionalMargins: NSDirectionalEdgeInsets =  mainContentConfiguration.directionalLayoutMargins
        
        view.directionalLayoutMargins = .zero
        
        if direction.contains(.top){
            view.directionalLayoutMargins.top = directionalMargins.top
        }
        if direction.contains(.leading){
            view.directionalLayoutMargins.leading = directionalMargins.leading
        }
        if direction.contains(.trailing) && isSymmetricalMargin == true {
            view.directionalLayoutMargins.trailing = directionalMargins.leading
        }
        if direction.contains(.trailing) && isSymmetricalMargin == false {
            view.directionalLayoutMargins.trailing = directionalMargins.trailing
        }
        if direction.contains(.bottom){
            view.directionalLayoutMargins.bottom = directionalMargins.bottom
        }
    }

}

/// ┌────────────────────┬─────────────┐
/// │                         mainContentView　                       │   SupplementaryContainer  │
/// ├────────────────────┴─────────────┤
/// │              　　                                AccessoryContainer　　　　　                                  │
/// └──────────────────────────────────┘
/// ┌─────────┬─────────────┬──────────┐
/// │ mainContentView  │   SupplementaryContainer  │  AccessoryContainer  │
/// └─────────┴─────────────┴──────────┘


