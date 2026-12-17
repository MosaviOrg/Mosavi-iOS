//
//  ChatTextPreviewView.swift
//  MOSS
//

import MossClientUI
import UIKit
import SnapKit
import MossKit

// Store the original link URL so a single tap can open it without triggering the system link long-press interaction.
private let textPreviewLinkAttribute = NSAttributedString.Key("TextPreviewView.link")

class ChatTextPreviewView: BaseView {

    let attrText: AttributedString
    var linkTapHandler: ((URL) -> Void)?

    init(attrText: AttributedString) {
        self.attrText = attrText
        super.init(frame: .init(origin: .zero, size: SCREEN_SIZE))
        backgroundColor = .bgColorContainer
   }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateUI() {
        let mutableAttrText = NSMutableAttributedString(attrText)
        let fontSize = SettingsServiceInstance.appTextSize
        let font = UIFont.pingFangRegular(ofSize: fontSize + 2.0)
        let fullRange = NSRange(location: 0, length: mutableAttrText.length)

        mutableAttrText.addAttributes([
            .font: font,
            .foregroundColor: UIColor.textColorPrimary
        ], range: fullRange)

        mutableAttrText.enumerateAttribute(.link, in: fullRange, options: []) { value, range, _ in
            guard let value else {
                return
            }
            // Keep the link style and URL, and remove the system link interaction that takes over long press so URLs can also be selected and copied.
            mutableAttrText.removeAttribute(.link, range: range)
            mutableAttrText.addAttributes(textView.linkTextAttributes, range: range)
            mutableAttrText.addAttribute(textPreviewLinkAttribute, value: value, range: range)
        }

        textView.attributedText = mutableAttrText

        scrollView.width = self.width
        scrollView.top = SAFE_AREA_INSETS.top
        scrollView.height = self.height - SAFE_AREA_INSETS.top - SAFE_AREA_INSETS.bottom

        let textViewLROffset = 28.0
        let width = self.width - textViewLROffset * 2.0
        let size = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        let newSize = textView.sizeThatFits(size)
        scrollView.contentSize = CGSize(width: self.width, height: newSize.height)

        textView.size = CGSize(width: width, height: newSize.height)
        textView.left = textViewLROffset
        textView.centerY = scrollView.height / 2.0

        if newSize.height > scrollView.height {
            scrollView.scrollToTop(animated: false)
            textView.top = 0
        }
    }

    public func showInView(view: UIView) {
        updateUI()
        self.alpha = 0.0
        view.addSubview(self)
        UIView.animate(withDuration: 0.25) {
            self.alpha = 1.0
        }
    }

    private func dismissPreview() {
        // Stop accepting new gestures during the dismiss animation, and end text selection and native menu interaction before leaving the window.
        isUserInteractionEnabled = false
        textView.resignFirstResponder()
        for case let interaction as UIEditMenuInteraction in textView.interactions {
            interaction.dismissMenu()
        }
        UIView.animate(withDuration: 0.25) {
            self.alpha = 0.0
        } completion: { _ in
            self.removeFromSuperview()
        }
    }

    private func openWebView(url: URL) {
        let configuration = WebViewManagerConfiguration(
            fromViewController: Responder.topViewController,
            urlString: url.absoluteString
        )
        let manager = WebViewManager(with: configuration)
        manager.presentWebView()
    }

    private func linkURL(at location: Int) -> URL? {
        // The hit character index may fall at the end of the text, where there is no link attribute to read.
        guard location >= 0, location < textView.attributedText.length else {
            return nil
        }
        let value = textView.attributedText.attribute(textPreviewLinkAttribute, at: location, effectiveRange: nil)
        if let url = value as? URL {
            return url
        }
        if let urlString = value as? String {
            return URL(string: urlString)
        }
        return nil
    }

    private func textViewDidTapped(at location: CGPoint) {
        // A single tap on a link keeps the existing open flow; long press is left to system text selection.
        if let range = textView.characterRange(at: location) {
            let offset = textView.offset(from: textView.beginningOfDocument, to: range.start)
            if let url = linkURL(at: offset) {
                if let linkTapHandler {
                    linkTapHandler(url)
                } else {
                    openWebView(url: url)
                }
                dismissPreview()
                return
            }
        }
        scrollViewDidTapped()
    }

    @objc private func scrollViewDidTapped() {
        if textView.selectedRange.length > 0 {
            textView.selectedRange = .init(location: NSNotFound, length: 0)
        } else {
            dismissPreview()
        }
    }

    // MARK: UI
    override func setupSubviews() {
        addSubview(scrollView)
        scrollView.addSubview(textView)
    }

    lazy var scrollView: UIScrollView = {
        let view = UIScrollView()
        view.backgroundColor = .bgColorContainer
        view.alwaysBounceVertical = true
        // The full-text preview covers the navigation bar, so disable the system top scroll-edge blur effect.
        if #available(iOS 26.0, *) {
            view.topEdgeEffect.isHidden = true
        }
        let tap = UITapGestureRecognizer(target: self, action: #selector(scrollViewDidTapped))
        tap.delegate = self
        view.addGestureRecognizer(tap)
        return view
    }()

    lazy var textView: TapGestureTextView = {
        let textView = TapGestureTextView()
        textView.backgroundColor = .bgColorContainer
        textView.textContainerInset = .zero
        textView.font = .pingFangRegular(ofSize: .titleExtraLarge)
        textView.textColor = .textColorPrimary
        textView.textAlignment = .left
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.kbMoving.enable = false
        textView.tintColor = .friend3
        textView.delegate = self
        textView.singleTapGestureAction = { [weak self] location in
            self?.textViewDidTapped(at: location)
        }
        return textView
    }()
}

extension ChatTextPreviewView: UITextViewDelegate {
    // Add "Select All" to the native edit menu, keeping system actions such as Copy.
    func textView(_ textView: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]) -> UIMenu? {
        let fullRange = NSRange(location: 0, length: textView.attributedText.length)
        // Do not add the "Select All" button when there is no selection or everything is already selected.
        guard range.length > 0, range != fullRange else {
            return nil
        }

        // Keep the menu visible after Select All so the user can continue to copy the full text.
        let selectAllAction = UIAction(title: "chat_message_menu_select_all".localized, attributes: .keepsMenuPresented) { [weak textView] _ in
            guard let textView else {
                return
            }
            textView.selectAll(nil)
            // Rebuild the menu for the updated selection so the "Select All" button hides immediately.
            for case let interaction as UIEditMenuInteraction in textView.interactions {
                interaction.reloadVisibleMenu()
            }
        }
        // Place "Select All" first so it is not hidden by system menu pagination.
        return UIMenu(children: [selectAllAction] + suggestedActions)
    }
}

extension ChatTextPreviewView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Taps inside the text are handled by the textView; the outer view only handles blank areas, to avoid triggering selection clearing or dismissal twice.
        return touch.view?.isDescendant(of: textView) != true
    }
}
