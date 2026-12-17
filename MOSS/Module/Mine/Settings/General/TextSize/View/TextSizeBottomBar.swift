//
//  TextSizeBottomBar.swift
//  MOSS
//

import MossClientUI
import UIKit
import YYText

class TextSizeBottomBar: UIView {
    
    typealias TextSizeChangedBlock = ((TextSizeToken) -> Void)
    
    public static let BarHeight = 135.0
    public var sizeToken: TextSizeToken = .defaultToken {
        didSet {
            if let a = TextSizeToken.allCases.firstIndex(of: sizeToken) {
                slider.index = UInt(a)
            }
        }
    }
    public var sizeChangedBlock: TextSizeChangedBlock?
    
    private static let TopPadding = 16.0
    private static let BottomPadding = 48.0
    private static let LRPadding = 24.0
    
    // MARK: Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .bgColorContainer
        setupSubviews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupSubviews() {
        addSubview(slider)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        slider.width = width - Self.LRPadding * 2.0
        slider.height = 50
        slider.top = Self.TopPadding
        slider.left = Self.LRPadding
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        refreshSlider()
    }

    private func refreshSlider() {
        var labels = [Any]()
        for token in TextSizeToken.allCases {
            switch token {
            case .xs:
                labels.append(xsAttributeStr())
            case .s:
                labels.append(defaultAttributeStr())
            case .xxxl:
                labels.append(xxxlAttributeStr())
            default:
                labels.append("")
            }
        }
        slider.labels = labels
    }

    // MARK: Action
    @objc private func sliderValueChanged(sender: StepSlider) {
        sizeToken = TextSizeToken.allCases[Int(sender.index)]
        sizeChangedBlock?(sizeToken)
    }
    
    // MARK: Subviews
    private func xsAttributeStr() -> NSAttributedString {
        let attrStr = NSMutableAttributedString(string: "A")
        attrStr.yy_font = .pingFangRegular(ofSize: CGFloat(TextSizeToken.xs.rawValue))
        attrStr.yy_color = .textColorSecondary.resolvedAppearanceColor
        attrStr.yy_baselineOffset = -12
        return attrStr
    }
    
    private func defaultAttributeStr() -> NSAttributedString {
        let attrStr = NSMutableAttributedString(string: "Default")
        attrStr.yy_font = .pingFangRegular(ofSize: CGFloat(TextSizeToken.xs.rawValue))
        attrStr.yy_color = .gray6
        attrStr.yy_baselineOffset = -12
        return attrStr
    }
    
    private func xxxlAttributeStr() -> NSAttributedString {
        let attrStr = NSMutableAttributedString(string: "A")
        attrStr.yy_font = .pingFangRegular(ofSize: CGFloat(TextSizeToken.xxxl.rawValue))
        attrStr.yy_color = .textColorSecondary.resolvedAppearanceColor
        attrStr.yy_baselineOffset = -4
        return attrStr
    }
    
    lazy var slider: StepSlider = {
        let slider = StepSlider(frame: .zero)
        slider.maxCount = UInt(TextSizeToken.allCases.count)
        slider.trackHeight = 0.5
        slider.trackColor = .gray6
        slider.tintColor = .gray6
        slider.labelOrientation = .up
        slider.sliderCircleImage = .fontTrackCircle
        slider.sliderCircleColor = .clear
        slider.trackCircleRadius = 2.0
        var labels = [Any]()
        for token in TextSizeToken.allCases {
            switch token {
            case .xs:
                labels.append(xsAttributeStr())
            case .s:
                labels.append(defaultAttributeStr())
            case .xxxl:
                labels.append(xxxlAttributeStr())
            default:
                labels.append("")
            }
        }
        slider.labels = labels
        slider.labelOffset = -4
        slider.addTarget(self, action: #selector(sliderValueChanged(sender:)), for: .valueChanged)
        return slider
    }()
}
