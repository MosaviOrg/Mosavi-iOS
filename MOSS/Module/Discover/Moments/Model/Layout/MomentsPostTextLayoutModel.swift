//
//  MomentsPostTextLayoutModel.swift
//  MOSS
//

import MossKit
import YYText

class MomentsPostTextLayoutModel {
    enum OverflowState: Int {
        /// No overflow
        case none = 0
        /// Collapsed
        case collapsed = 1
        /// Expanded
        case expanded = 2
        /// Ignore the line limit and show everything
        case ignore = 3
    }
    /// Overflow state of the current text view
    var overflowState: OverflowState = .none

    /// Height of the expand/collapse button
    private let overflowButtonHeight: CGFloat = MomentsPostBaseUI.Content.font.lineHeight

    /// Size of the text view
    private var textViewSize: CGSize = .zero

    /// Maximum number of lines of the text view
    var maxNumberOfLines: Int = 0
    var textLineHeight: CGFloat = 0
    var maxWidth: CGFloat = SCREEN_WIDTH

    // MARK: - Computed Properties

    /// Maximum text view height, computed from the maximum number of lines
    var maxTextViewHeight: CGFloat {
        return CGFloat(maxNumberOfLines) * textLineHeight
    }

    /// Height the text view is currently actually rendered at
    var textViewRenderHeight: CGFloat {
        switch overflowState {
        case .none, .expanded, .ignore:
            // Show the full text
            return textViewSize.height
        case .collapsed:
            // Show partial content
            return maxTextViewHeight
        }
    }

    var height: CGFloat {
        var h = textViewRenderHeight  // Current render height of the text view

        switch overflowState {
        case .none, .ignore:
            break
        case .collapsed, .expanded:
            // Text overflows; show the more button
            h += MomentsPostBaseUI.commonPadding  // Add common padding
            h += overflowButtonHeight  // Add the overflow button height
        }
        return h
    }

    init(maxNumberOfLines: Int, textLineHeight: CGFloat) {
        self.maxNumberOfLines = maxNumberOfLines
        self.textLineHeight = textLineHeight
    }

    // MARK: - Methods

    func calculateTextViewHeight(_ attributedString: NSAttributedString) {
        let maxWidth = maxWidth
        let container = YYTextContainer(size: CGSize(width: maxWidth, height: CGFloat.greatestFiniteMagnitude))
        if let layout = YYTextLayout(container: container, text: attributedString) {
            textViewSize = .init(width: maxWidth, height: layout.textBoundingSize.height)
            checkOverflow()
        }
    }

    func toggleOverflowState() {
        switch overflowState {
        case .collapsed:
            overflowState = .expanded
        case .expanded:
            overflowState = .collapsed
        case .none, .ignore:
            // With no overflow state, or when the overflow state is ignored, expand/collapse need not be handled
            return
        }
    }

    /// Sets the collapsed state
    private func checkOverflow() {
        if overflowState == .ignore {
            return
        }
        if textViewSize.height > maxTextViewHeight {
            overflowState = .collapsed
        } else {
            overflowState = .none
        }
    }
}
