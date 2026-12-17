//
//  CallWaitingCameraView.swift
//  MOSS
//

import UIKit
import AVFoundation

class CallWaitingCameraView: UIView {

    private var captureSession: AVCaptureSession?
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private var currentCameraPosition: AVCaptureDevice.Position = .front

    init(cameraPosition: AVCaptureDevice.Position) {
        self.currentCameraPosition = cameraPosition
        super.init(frame: .zero)
        setupCamera()
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCamera()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCamera() {
        let session = AVCaptureSession()
        captureSession = session
        session.sessionPreset = .high

        guard let captureDevice = getCamera(with: currentCameraPosition),
              let input = try? AVCaptureDeviceInput(device: captureDevice),
              session.canAddInput(input) else {
            CallELog("Error setting up camera input")
            return
        }

        session.addInput(input)

        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        videoPreviewLayer = previewLayer
        if UIDevice.isMac {
            previewLayer.videoGravity = .resizeAspect
        } else {
            previewLayer.videoGravity = .resizeAspectFill
        }
        previewLayer.frame = self.bounds
        layer.addSublayer(previewLayer)

        DispatchQueue.global(qos: .userInitiated).async {
            self.captureSession?.startRunning()
        }

        updateMirroring()
    }

    private func getCamera(with position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        // Discover all supported video cameras before selecting the requested position.
        let discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [
                .builtInWideAngleCamera,
                .builtInUltraWideCamera,
                .builtInTelephotoCamera,
                .builtInDualCamera,
                .builtInDualWideCamera,
                .builtInTripleCamera,
                .builtInTrueDepthCamera
            ],
            mediaType: .video,
            position: position
        )

        return discoverySession.devices.first(where: { $0.position == position })
    }

    /// Updates the current capture device to the specified orientation; when the target has not changed, the session is not reconfigured.
    func updateCameraPosition(_ targetCameraPosition: AVCaptureDevice.Position) {
        guard targetCameraPosition != currentCameraPosition, let session = captureSession else {
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            session.beginConfiguration()

            guard let currentInput = session.inputs.first as? AVCaptureDeviceInput else {
                CallELog("Error switching camera, missing current camera input")
                session.commitConfiguration()
                return
            }
            session.removeInput(currentInput)

            guard let newCamera = self.getCamera(with: targetCameraPosition),
                  let newInput = try? AVCaptureDeviceInput(device: newCamera),
                  session.canAddInput(newInput) else {
                CallELog("Error switching camera")
                if session.canAddInput(currentInput) {
                    session.addInput(currentInput)
                }
                session.commitConfiguration()
                return
            }

            session.addInput(newInput)
            self.currentCameraPosition = targetCameraPosition
            session.commitConfiguration()

            self.updateMirroring()
        }
    }

    private func updateMirroring() {
        DispatchQueue.main.async {
            if let connection = self.videoPreviewLayer?.connection {
                if connection.isVideoMirroringSupported {
//                    connection.automaticallyAdjustsVideoMirroring = false
//                    connection.isVideoMirrored = false
                }
            }
        }
    }

    func stopCamera() {
        self.captureSession?.stopRunning()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        videoPreviewLayer?.frame = self.bounds
        CATransaction.commit()
    }

    deinit {
        CallDLog("CallWaitingCameraView deinit")
        stopCamera()
    }
}
