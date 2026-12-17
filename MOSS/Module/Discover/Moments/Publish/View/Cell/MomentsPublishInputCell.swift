//
//  MomentsPublishInputCell.swift
//  MOSS
//

import MossClientUI
import MossKit
import SnapKit

class MomentsPublishInputCell: BaseCollectionViewCell {

    static var defaultHeight: CGFloat {
        return inputDefaultHeight + inputTopInset + inputBottomOffset
    }
    static var maxHeight: CGFloat {
        return inputMaxHeight + inputTopInset + inputBottomOffset
    }
    static var inputDefaultHeight: CGFloat {
        return 48.0
    }
    static var inputMaxHeight: CGFloat {
        return 200.0
    }
    static let inputTopInset: CGFloat = 20
    static let inputBottomOffset: CGFloat = 20

    static let inputTextFont = UIFont.pingFangRegular(ofSize: .bodyLarge)
    static func calculateCellHeight(
        cellWidth: CGFloat,
        text: String?
    ) -> CGFloat {
        // calculate height based on the text view content
        let text = text ?? ""
        let width = cellWidth
        let size = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        let estimatedSize = text.boundingRect(ofAttributes: [.font: inputTextFont], size: size)
        let newHeight = min(max(estimatedSize.height, Self.inputDefaultHeight), Self.inputMaxHeight)
        return ceil(newHeight) + inputTopInset + inputBottomOffset
    }

    var inputTextDidChange: ((String) -> Void)?

    // MARK: - UI

    override func setupSubviews() {
        contentView.backgroundColor = .clear
        contentView.addSubview(inputTextView)
    }

    override func buildConstraints() {
        inputTextView.snp.makeConstraints { make in
            make.left.right.top.equalToSuperview()
            make.bottom.equalToSuperview().inset(Self.inputBottomOffset)
        }
    }

    lazy var inputTextView: UITextView = {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.textContainerInset = .init(top: Self.inputTopInset, left: 0, bottom: 0, right: 0)
        textView.font = Self.inputTextFont
        textView.textColor = .textColorSecondary
        textView.attributedPlaceholder = NSAttributedString(
            string: "moments_compose_text_input_hint".localized,
            attributes: [
                .foregroundColor: UIColor.textColorPlaceholder,
                .font: UIFont.pingFangSemibold(ofSize: .bodyLarge)
            ])
        textView.delegate = self
        textView.kbMoving.enable = false
        textView.scrollsToTop = false
        textView.enablesReturnKeyAutomatically = true
        return textView
    }()
}

extension MomentsPublishInputCell: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        inputTextDidChange?(textView.text)
    }
}
