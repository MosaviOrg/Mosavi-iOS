//
//  MessageTextView.swift
//  MOSS
//

import Foundation

class MessageTextView: UITextView, UIGestureRecognizerDelegate {

    var doubleTapGestureAction: (() -> Void)?

    var tapGestureAction: ((UITextRange?) -> Void)?

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        setupTapGesture()
        setupDoubleTapGesture()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupTapGesture()
        setupDoubleTapGesture()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        alignTextVerticallyInContainer()
    }

    private var tapGesture: UITapGestureRecognizer!
    private func setupTapGesture() {
        tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        tapGesture.numberOfTapsRequired = 1
        tapGesture.delegate = self
        self.addGestureRecognizer(tapGesture)
    }

    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        guard gesture.state == .recognized else { return }

        let location = gesture.location(in: self)
        let tappedTextRange = self.characterRange(at: location)

        tapGestureAction?(tappedTextRange)
    }

    private var doubleTapGesture: UITapGestureRecognizer!
    private func setupDoubleTapGesture() {
        doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap(_:)))
        doubleTapGesture.numberOfTapsRequired = 2
        doubleTapGesture.delegate = self
        self.addGestureRecognizer(doubleTapGesture)
    }

    @objc private func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        guard gesture.state == .recognized else { return }

        let location = gesture.location(in: self)
        guard self.characterRange(at: location) != nil else { return }

        doubleTapGestureAction?()
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer == tapGesture {
            // make attrText link url could action
            return true
        }
        return false
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                           shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        // Make tapGesture wait for the system long-press gesture to fail.
        if gestureRecognizer == tapGesture && otherGestureRecognizer is UILongPressGestureRecognizer {
            return true
        }
        return false
    }

    /// Try to adjust textView vertically align text
    func alignTextVerticallyInContainer() {
        let contentHeight = ceil(intrinsicContentSize.height)
        var topCorrect = (bounds.size.height - contentHeight * self.zoomScale) / 2
        topCorrect = max(0, floor(topCorrect))
        // Adjust container text Y coordinate down, offset is negative
        self.setContentOffset(.init(x: 0, y: -topCorrect), animated: false)
    }
}
