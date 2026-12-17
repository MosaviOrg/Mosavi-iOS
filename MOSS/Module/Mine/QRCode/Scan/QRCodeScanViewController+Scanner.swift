//
//  QRCodeScanViewController+Delegate.swift
//  MOSS
//

import AVFoundation
import MossClientCore

extension QRCodeScanViewController {

    func setupQRScanner() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupQRScannerView()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async { [weak self] in
                        self?.setupQRScannerView()
                    }
                }
            }
        default:
            showNoAuthView()
        }
    }

    private func setupQRScannerView() {
#if !targetEnvironment(simulator)
        qrScannerView.frame = view.bounds
        qrScannerView.configure(delegate: self, input: .init(isBlurEffectEnabled: true))
        qrScannerView.startRunning()
#endif
    }

    func startRunning() {
#if !targetEnvironment(simulator)
        qrScannerView.startRunning()
#endif
    }

    func stopRunning() {
#if !targetEnvironment(simulator)
        qrScannerView.stopRunning()
#endif
    }

    private func showNoAuthView() {
        noAuthView.isHidden = false
    }
}

extension QRCodeScanViewController: QRScannerViewDelegate {
    
    func qrScannerView(_ qrScannerView: QRScannerView, didFailure error: QRScannerError) {
        MSLogger.error("QRScannerError: \(error)")
    }

    func qrScannerView(_ qrScannerView: QRScannerView, didSuccess code: String) {
        handleQRCodeResult(with: code)
    }

    func qrScannerView(_ qrScannerView: QRScannerView, didChangeTorchActive isOn: Bool) {

    }
}

// MARK: - App Status

extension QRCodeScanViewController: AppStatusListenerDelegate {
    func addAppStatusObserver() {
        appStatusListener.addDelegate(self)
    }

    func removeAppStatusObserver() {
        appStatusListener.removeDelegate(self)
    }

    func appDidBecomeActive() {
        startRunning()
    }
}
