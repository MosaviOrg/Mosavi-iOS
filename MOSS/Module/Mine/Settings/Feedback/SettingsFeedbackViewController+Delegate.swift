//
//  SettingsFeedbackViewController+Delegate.swift
//  MOSS
//

import MossClientUI
import Foundation

extension SettingsFeedbackViewController: PhotoSelectSheetViewControllerDelegate {
    func didSelectedImage(_ image: UIImage) {
        processImage(image)
    }
    
    func didSelectedVideo(_ videoURL: URL) {
        processVideo(videoURL)
    }
}

extension SettingsFeedbackViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        inputText = textView.text
    }
}
