//
//  ChatMessageTableView.swift
//  MOSS
//

import UIKit
import MossKit

class ChatMessageTableView: UITableView {

    override init(frame: CGRect, style: UITableView.Style) {
        super.init(frame: frame, style: style)
        self.scrollsToTop = false
        self.backgroundColor = .clear
        self.separatorStyle = .none
        self.sectionHeaderHeight = 0.0
        self.estimatedRowHeight = 0.0
        self.estimatedSectionHeaderHeight = 0.0
        self.estimatedSectionFooterHeight = 0.0
        self.contentInsetAdjustmentBehavior = .never
        self.transform = CGAffineTransform(scaleX: 1, y: -1)
        if #available(iOS 26.0, *) {
            topEdgeEffect.isHidden = true
            bottomEdgeEffect.isHidden = true
            leftEdgeEffect.isHidden = true
            rightEdgeEffect.isHidden = true
        }
//        observeFrameChanges()
//        observeContentInsetChanges()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutIfNeeded() {
        super.layoutIfNeeded()
        adjustContentInsetIfNeeded()
    }

    func adjustContentInsetIfNeededAsync() {
        DispatchQueue.main.async { [weak self] in
            self?.adjustContentInsetIfNeeded()
        }
    }

    func reloadDataAndAdjustContentInset() {
        UIView.performWithoutAnimation {
            self.reloadData()
            self.layoutIfNeeded()
            self.adjustContentInsetIfNeeded()
        }
    }

    func adjustContentInsetIfNeeded() {
        let contentHeight = self.contentSize.height
        let tableHeight = self.bounds.height

        if contentHeight > 0, contentHeight < tableHeight {
            let padding = tableHeight - contentHeight
            if self.contentInset.top != padding {
                self.contentInset.top = padding
            }
        } else {
            if self.contentInset.top != 0 {
                self.contentInset.top = 0
            }
        }
    }

    private var boundsObservation: NSKeyValueObservation?
    private func observeFrameChanges() {
        boundsObservation = observe(\.bounds, options: [.new, .old]) { [weak self] _, _ in
            ChatILog("Bounds changed: \(self?.bounds ?? .zero)")
        }
    }

    private var contentInsetObservation: NSKeyValueObservation?
    private func observeContentInsetChanges() {
        contentInsetObservation = observe(\.contentInset, options: [.new, .old]) { [weak self] _, _ in
            ChatILog("Content inset changed: \(self?.contentInset ?? .zero)")
        }
    }
}
