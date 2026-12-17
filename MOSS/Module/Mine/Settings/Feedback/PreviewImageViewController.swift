//
//  PreviewImageViewController.swift
//  MOSS
//

import MossClientUI
import Foundation
import SnapKit
import MossKit

class PreviewImageViewController: BaseViewController {
    var image: UIImage?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        view.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(closeVC))
        view.addGestureRecognizer(tapGesture)
    }
    
    override func setupSubviews() {
        view.addSubview(imageView)
        view.addSubview(closeButton)
    }
    
    override func buildConstaints() {
        closeButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(SAFE_AREA_INSETS.top + 10)
            make.trailing.equalToSuperview().offset(-25)
        }
    }
    
    // MARK: Subview
    lazy var imageView: UIImageView = {
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.frame = view.bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        return imageView
    }()
    
    lazy var closeButton: CustomButton = {
        let button = CustomButton()
        button.image = .close24
        button.addActionBlock { [weak self] _ in
            self?.closeVC()
        }
        return button
    }()
    
    @objc func closeVC() {
        self.dismiss(animated: true, completion: nil)
    }
}
