//
//  MomentsFeedViewController+Scroll.swift
//  MOSS
//

extension MomentsFeedViewController {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        adjustNavigationBar(offsetY: offsetY)
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        adjustNavigationBar(offsetY: offsetY)
        refreshView.update(with: offsetY)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let offsetY = scrollView.contentOffset.y
        refreshView.end(with: offsetY)
    }

    @objc func adjustNavigationBar(offsetY: CGFloat) {
        let dismissAlpha = MomentsFeedHeaderCell.dismissAlpha(offset: offsetY)
        topGradientLayer.opacity = Float(dismissAlpha)
        if dismissAlpha <= 1 {
            navigationItem.title = nil
            barTintColor = .white100.withAlphaComponent(dismissAlpha)
            cameraItem.alpha = dismissAlpha
            cameraItem.image = .momentsNavCamera
        }

        let showAlpha = MomentsFeedHeaderCell.showAlpha(offset: offsetY)
        if showAlpha > 0 {
            navigationItem.title = momentsTitle
            barTintColor = .textColorSecondary.withAlphaComponent(showAlpha)
            cameraItem.alpha = showAlpha
            cameraItem.image = .momentsNavCameraDark
        }
        navigationAlpha = showAlpha
        navigationItem.leftBarButtonItem?.tintColor = barTintColor
        nx_setNeedsNavigationBarAppearanceUpdate()
    }
}
