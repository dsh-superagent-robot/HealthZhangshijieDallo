// Architecture: FunctionalCoreShell
// Layer: Presentation / Application

import Foundation
import AVFoundation
import CoreVideo
import Combine

enum PPGCapturePhaseHZ: Equatable {
    case idleHZPhase
    case calibratingHZPhase
    case detectingHZPhase
    case readingHZPhase
    case preparationFailedHZPhase(String)
    case finishedHZPhase
    case cancelledHZPhase

    var isFailureHZ: Bool {
        if case .preparationFailedHZPhase = self { return true }
        return false
    }

    var titleHZ: String {
        switch self {
        case .idleHZPhase: "准备测量"
        case .calibratingHZPhase: "正在校准"
        case .detectingHZPhase: "正在检测脉搏"
        case .readingHZPhase: "正在读数"
        case .preparationFailedHZPhase: "无法开始测量"
        case .finishedHZPhase: "测量完成"
        case .cancelledHZPhase: "已取消"
        }
    }
}

enum PPGCaptureErrorHZ: Error, LocalizedError, Equatable {
    case cameraUnavailableHZ
    case permissionDeniedHZ
    case configurationFailedHZ(String)
    case noSignalHZ
    case cancelledHZ

    var errorDescription: String? {
        switch self {
        case .cameraUnavailableHZ: "当前设备无法使用相机测量"
        case .permissionDeniedHZ: "相机权限未开启"
        case .configurationFailedHZ(let detail): "相机配置失败：\(detail)"
        case .noSignalHZ: "没有检测到稳定的脉搏信号，请重新测量"
        case .cancelledHZ: "测量已取消"
        }
    }
}

final class PPGCaptureHZService: NSObject, ObservableObject, @unchecked Sendable {
    @Published private(set) var phaseHZ: PPGCapturePhaseHZ = .idleHZPhase
    @Published private(set) var brightnessHZ: Double = 0
    @Published private(set) var pulseHZ: Double = 0
    @Published private(set) var progressHZ: Double = 0
    @Published private(set) var samplingRateHZ: Double = 0
    @Published private(set) var elapsedHZ: Double = 0
    @Published private(set) var signalQualityHZ: Double = 0
    @Published private(set) var diagnosticHZ: String?
    @Published private(set) var isFingerOnLensHZ = false
    @Published private(set) var isDegradedHZ = false
    @Published private(set) var captureErrorHZ: PPGCaptureErrorHZ?

    private let captureSessionHZ = AVCaptureSession()
    private let sessionQueueHZ = DispatchQueue(label: "com.hearts.healthy.spark.ppg.session")
    private let videoOutputHZ = AVCaptureVideoDataOutput()
    private var captureDeviceHZ: AVCaptureDevice?
    private var isConfiguredHZ = false
    private var isRunningHZ = false
    private var modeHZ: MeasureModeHZ = .fastHZMode

    private var sessionStartHZHZ: Date?
    private var lastFrameTimeHZ: Date?
    private var lastFrameIntervalHZ: TimeInterval = 0
    private var abnormalFrameCountHZ = 0
    private var missingFrameCountHZ = 0
    private var frameCountHZ = 0
    private var exposureAdjustHZ: Double = 150
    private var samplesHZ: [(timeHZ: TimeInterval, redHZ: Double, brightnessHZ: Double)] = []
    private var peakTimesHZ: [TimeInterval] = []
    private var rrIntervalsHZ: [Double] = []
    private var recentBPMsHZ: [Double] = []
    private var lastExposureApplyDateHZ = Date.distantPast
    private var syntheticTimerHZ: Timer?
    private var syntheticElapsedHZ: TimeInterval = 0
    private var completionHZ: ((PPGMeasurementHZInput?) -> Void)?
    private var didFinishHZ = false

    private var totalDurationHZ: TimeInterval {
        ProcessInfo.processInfo.arguments.contains("-HZFastSynthetic") ? 5 : 25
    }
    private var calibrationDurationHZ: TimeInterval {
        ProcessInfo.processInfo.arguments.contains("-HZFastSynthetic") ? 1.5 : 10
    }
    private var stabilizationDurationHZ: TimeInterval {
        ProcessInfo.processInfo.arguments.contains("-HZFastSynthetic") ? 2.5 : 15
    }
    private let timeWindowHZ: TimeInterval = 8
    private let minSamplingRateHZ: Double = 13

    var isBrightnessInBandHZ: Bool { brightnessHZ >= 0.4 && brightnessHZ <= 0.6 }

    var previewSessionHZ: AVCaptureSession { captureSessionHZ }

    var shouldUseSyntheticHZ: Bool {
        #if targetEnvironment(simulator)
        return ProcessInfo.processInfo.arguments.contains("-HZSimulateCamera")
        #else
        return ProcessInfo.processInfo.arguments.contains("-HZSimulateCamera")
        #endif
    }

    @MainActor
    func startHZ(modeHZValue: MeasureModeHZ, completionHZValue: @escaping (PPGMeasurementHZInput?) -> Void) {
        modeHZ = modeHZValue
        completionHZ = completionHZValue
        didFinishHZ = false
        sessionStartHZHZ = Date()
        elapsedHZ = 0
        progressHZ = 0
        pulseHZ = 0
        brightnessHZ = 0
        signalQualityHZ = 0
        phaseHZ = .calibratingHZPhase
        diagnosticHZ = nil
        captureErrorHZ = nil
        isDegradedHZ = false

        if shouldUseSyntheticHZ {
            startSyntheticHZ()
            return
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStartHZ()
        case .notDetermined:
            Task {
                let grantedHZValue = await AVCaptureDevice.requestAccess(for: .video)
                if grantedHZValue {
                    self.configureAndStartHZ()
                } else {
                    self.failHZ(.permissionDeniedHZ)
                }
            }
        case .denied, .restricted:
            failHZ(.permissionDeniedHZ)
        @unknown default:
            failHZ(.cameraUnavailableHZ)
        }
    }

    @MainActor
    func cancelHZ() {
        guard !didFinishHZ else { return }
        didFinishHZ = true
        syntheticTimerHZ?.invalidate()
        syntheticTimerHZ = nil
        stopCaptureHZ()
        completionHZ?(nil)
        phaseHZ = .cancelledHZPhase
    }

    @MainActor
    func stopHZ() {
        syntheticTimerHZ?.invalidate()
        syntheticTimerHZ = nil
        stopCaptureHZ()
    }

    @MainActor
    private func failHZ(_ errorHZValue: PPGCaptureErrorHZ) {
        guard !didFinishHZ else { return }
        didFinishHZ = true
        syntheticTimerHZ?.invalidate()
        syntheticTimerHZ = nil
        stopCaptureHZ()
        phaseHZ = .preparationFailedHZPhase(errorHZValue.localizedDescription)
        diagnosticHZ = errorHZValue.localizedDescription
        captureErrorHZ = errorHZValue
        completionHZ?(nil)
    }

    // MARK: synthetic path (simulator / automated verification only)

    @MainActor
    private func startSyntheticHZ() {
        phaseHZ = .detectingHZPhase
        syntheticElapsedHZ = 0
        syntheticTimerHZ?.invalidate()
        syntheticTimerHZ = Timer.scheduledTimer(withTimeInterval: 1.0 / 30.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self else { return }
                self.syntheticTickHZ()
            }
        }
        RunLoop.main.add(syntheticTimerHZ!, forMode: .common)
    }

    @MainActor
    private func syntheticTickHZ() {
        guard !didFinishHZ else { return }
        syntheticElapsedHZ += 1.0 / 30.0
        elapsedHZ = syntheticElapsedHZ
        progressHZ = min(syntheticElapsedHZ / totalDurationHZ, 1)
        brightnessHZ = 0.5 + 0.06 * sin(syntheticElapsedHZ * 3.1)
        isFingerOnLensHZ = true
        samplingRateHZ = 30
        signalQualityHZ = 0.9
        if syntheticElapsedHZ >= calibrationDurationHZ {
            phaseHZ = syntheticElapsedHZ < calibrationDurationHZ + stabilizationDurationHZ ? .detectingHZPhase : .readingHZPhase
            pulseHZ = 72 + 3 * sin(syntheticElapsedHZ / 3)
        } else {
            phaseHZ = .calibratingHZPhase
        }
        if syntheticElapsedHZ >= totalDurationHZ {
            var rrHZValue: [Double] = []
            var tHZValue = 0.0
            while tHZValue < 18 {
                let baseHZValue = 60.0 / 72.0
                let jitterHZValue = (sin(Double(rrHZValue.count) * 1.7) * 0.022)
                rrHZValue.append(baseHZValue + jitterHZValue)
                tHZValue += baseHZValue + jitterHZValue
            }
            let startHZValue = sessionStartHZHZ ?? Date().addingTimeInterval(-totalDurationHZ)
            let inputHZValue = PPGMeasurementHZInput(
                ppgHZPulse: 72.4, ppgHZRRIntervals: rrHZValue, ppgHZQuality: 0.92,
                ppgHZMode: modeHZ, ppgHZSessionStart: startHZValue, ppgHZSessionEnd: Date()
            )
            didFinishHZ = true
            syntheticTimerHZ?.invalidate()
            syntheticTimerHZ = nil
            progressHZ = 1
            phaseHZ = .finishedHZPhase
            completionHZ?(inputHZValue)
        }
    }

    // MARK: camera path

    private func configureAndStartHZ() {
        guard AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil else {
            Task { @MainActor in self.failHZ(.cameraUnavailableHZ) }
            return
        }
        sessionQueueHZ.async { [weak self] in
            guard let self else { return }
            if !self.isConfiguredHZ {
                do {
                    try self.configureSessionHZ()
                    self.isConfiguredHZ = true
                } catch {
                    Task { @MainActor in
                        self.failHZ(.configurationFailedHZ(error.localizedDescription))
                    }
                    return
                }
            }
            self.captureSessionHZ.startRunning()
            let runningHZValue = self.captureSessionHZ.isRunning
            Task { @MainActor in
                self.isRunningHZ = runningHZValue
                if runningHZValue {
                    self.enableTorchWithRetryHZ()
                    self.lockCameraControlsHZ()
                    self.phaseHZ = .calibratingHZPhase
                } else {
                    self.failHZ(.configurationFailedHZ("相机会话未能启动"))
                }
            }
        }
    }

    private func configureSessionHZ() throws {
        guard let deviceHZValue = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            throw PPGCaptureErrorHZ.cameraUnavailableHZ
        }
        captureDeviceHZ = deviceHZValue
        captureSessionHZ.beginConfiguration()
        captureSessionHZ.sessionPreset = .low
        let inputHZValue = try AVCaptureDeviceInput(device: deviceHZValue)
        guard captureSessionHZ.canAddInput(inputHZValue) else { throw PPGCaptureErrorHZ.configurationFailedHZ("无法添加输入") }
        captureSessionHZ.addInput(inputHZValue)
        videoOutputHZ.alwaysDiscardsLateVideoFrames = true
        videoOutputHZ.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        videoOutputHZ.setSampleBufferDelegate(self, queue: DispatchQueue(label: "com.hearts.healthy.spark.ppg.frames"))
        guard captureSessionHZ.canAddOutput(videoOutputHZ) else { throw PPGCaptureErrorHZ.configurationFailedHZ("无法添加输出") }
        captureSessionHZ.addOutput(videoOutputHZ)
        do {
            try deviceHZValue.lockForConfiguration()
            let maxRateHZValue = min(deviceHZValue.activeFormat.videoSupportedFrameRateRanges.map(\.maxFrameRate).max() ?? 30, 30)
            let durationHZValue = CMTime(value: 1, timescale: CMTimeScale(maxRateHZValue.rounded()))
            deviceHZValue.activeVideoMinFrameDuration = durationHZValue
            deviceHZValue.activeVideoMaxFrameDuration = durationHZValue
            if deviceHZValue.isFocusModeSupported(.continuousAutoFocus) { deviceHZValue.focusMode = .continuousAutoFocus }
            if deviceHZValue.isExposureModeSupported(.continuousAutoExposure) { deviceHZValue.exposureMode = .continuousAutoExposure }
            if deviceHZValue.isWhiteBalanceModeSupported(.continuousAutoWhiteBalance) { deviceHZValue.whiteBalanceMode = .continuousAutoWhiteBalance }
            deviceHZValue.unlockForConfiguration()
        } catch {
            Task { @MainActor in self.diagnosticHZ = "无法设置相机帧率：\(error.localizedDescription)" }
        }
        captureSessionHZ.commitConfiguration()
    }

    private func lockCameraControlsHZ() {
        guard let deviceHZValue = captureDeviceHZ else { return }
        sessionQueueHZ.async {
            do {
                try deviceHZValue.lockForConfiguration()
                if deviceHZValue.isFocusModeSupported(.locked) { deviceHZValue.focusMode = .locked }
                if deviceHZValue.isExposureModeSupported(.locked) { deviceHZValue.exposureMode = .locked }
                if deviceHZValue.isWhiteBalanceModeSupported(.locked) { deviceHZValue.whiteBalanceMode = .locked }
                try deviceHZValue.setExposureTargetBias(0, completionHandler: nil)
                deviceHZValue.unlockForConfiguration()
            } catch {
                Task { @MainActor in self.diagnosticHZ = "相机对焦或曝光锁定失败：\(error.localizedDescription)" }
            }
        }
    }

    private func enableTorchWithRetryHZ(attemptHZValue: Int = 0) {
        guard let deviceHZValue = captureDeviceHZ, deviceHZValue.hasTorch else { return }
        sessionQueueHZ.asyncAfter(deadline: .now() + (attemptHZValue == 0 ? 0.12 : 0.18)) {
            guard self.captureSessionHZ.isRunning else { return }
            do {
                try deviceHZValue.lockForConfiguration()
                if deviceHZValue.isTorchModeSupported(.on) {
                    do {
                        try deviceHZValue.setTorchModeOn(level: 1.0)
                    } catch {
                        deviceHZValue.torchMode = .on
                    }
                }
                deviceHZValue.unlockForConfiguration()
            } catch {
                if attemptHZValue < 4 {
                    self.enableTorchWithRetryHZ(attemptHZValue: attemptHZValue + 1)
                } else {
                    Task { @MainActor in self.diagnosticHZ = "无法打开手电筒：\(error.localizedDescription)" }
                }
            }
        }
    }

    private func stopCaptureHZ() {
        guard isConfiguredHZ else { return }
        let deviceHZValue = captureDeviceHZ
        sessionQueueHZ.async {
            if let deviceHZValue, deviceHZValue.hasTorch {
                do {
                    try deviceHZValue.lockForConfiguration()
                    deviceHZValue.torchMode = .off
                    deviceHZValue.unlockForConfiguration()
                } catch {
                    // 停止路径不再抛出；保持会话可安全释放。
                }
            }
            if self.captureSessionHZ.isRunning {
                self.captureSessionHZ.stopRunning()
            }
        }
    }

    private func applyExposureIfNeededHZ() {
        guard modeHZ == .accurateHZMode, let deviceHZValue = captureDeviceHZ else { return }
        let nowHZValue = Date()
        guard nowHZValue.timeIntervalSince(lastExposureApplyDateHZ) > 0.25 else { return }
        lastExposureApplyDateHZ = nowHZValue
        let biasHZValue = Float((exposureAdjustHZ - 150) / 20)
        sessionQueueHZ.async {
            guard self.captureSessionHZ.isRunning else { return }
            do {
                try deviceHZValue.lockForConfiguration()
                try deviceHZValue.setExposureTargetBias(biasHZValue, completionHandler: nil)
                deviceHZValue.unlockForConfiguration()
            } catch {
                // 单帧曝光下发失败不中止测量，下一次继续尝试。
            }
        }
    }

    @MainActor
    private func processFrameHZ(redHZValue: Double, greenHZValue: Double, brightnessHZValue: Double, timestampHZValue: TimeInterval) {
        guard !didFinishHZ, phaseHZ != .cancelledHZPhase else { return }
        let nowHZValue = Date()
        sessionStartHZHZ = sessionStartHZHZ ?? nowHZValue
        let elapsedHZValue = nowHZValue.timeIntervalSince(sessionStartHZHZ ?? nowHZValue)
        elapsedHZ = elapsedHZValue
        frameCountHZ += 1

        if let lastFrameTimeHZ {
            lastFrameIntervalHZ = nowHZValue.timeIntervalSince(lastFrameTimeHZ)
            if lastFrameIntervalHZ > 2.0 {
                resetSignalHZ()
                diagnosticHZ = "帧间隔过长，已重新开始采集"
            } else if lastFrameIntervalHZ > 0.2 {
                samplesHZ.removeAll()
                peakTimesHZ.removeAll()
            }
        }
        lastFrameTimeHZ = nowHZValue

        // 亮度闭环：目标 127.5/255，合格带 0.4–0.6，步长 ±1.0，夹紧 100–230。
        if brightnessHZValue <= 0.6 {
            if brightnessHZValue >= 0.4 {
                // 合格带内不调整
            } else {
                exposureAdjustHZ -= 1.0
            }
        } else {
            exposureAdjustHZ += 1.0
        }
        exposureAdjustHZ = min(max(exposureAdjustHZ, 100), 230)
        applyExposureIfNeededHZ()

        brightnessHZ = brightnessHZValue
        isFingerOnLensHZ = brightnessHZValue >= 0.4 && brightnessHZValue <= 0.6

        guard isFingerOnLensHZ else {
            abnormalFrameCountHZ += 1
            missingFrameCountHZ += 1
            if abnormalFrameCountHZ > 4 {
                resetSignalHZ()
            }
            updatePhaseHZ(elapsedHZValue: elapsedHZValue)
            updateProgressHZ(elapsedHZValue: elapsedHZValue)
            return
        }

        abnormalFrameCountHZ = 0
        missingFrameCountHZ = 0
        samplesHZ.append((timeHZ: timestampHZValue, redHZ: redHZValue, brightnessHZ: brightnessHZValue))
        samplesHZ.removeAll { timestampHZValue - $0.timeHZ > timeWindowHZ }
        if samplesHZ.count > 5 {
            let firstHZValue = samplesHZ.first!.timeHZ
            let spanHZValue = max(timestampHZValue - firstHZValue, 0.001)
            samplingRateHZ = Double(samplesHZ.count - 1) / spanHZValue
            isDegradedHZ = samplingRateHZ < minSamplingRateHZ
        }

        detectPeakHZ()
        updatePhaseHZ(elapsedHZValue: elapsedHZValue)
        updateProgressHZ(elapsedHZValue: elapsedHZValue)

        if elapsedHZValue >= totalDurationHZ {
            finishMeasurementHZ()
        }
    }

    @MainActor
    private func updatePhaseHZ(elapsedHZValue: TimeInterval) {
        if elapsedHZValue < calibrationDurationHZ {
            phaseHZ = isFingerOnLensHZ ? .detectingHZPhase : .calibratingHZPhase
        } else if peakTimesHZ.count >= 6 {
            phaseHZ = .readingHZPhase
        } else {
            phaseHZ = isFingerOnLensHZ ? .detectingHZPhase : .calibratingHZPhase
        }
    }

    @MainActor
    private func updateProgressHZ(elapsedHZValue: TimeInterval) {
        progressHZ = min(max(elapsedHZValue / totalDurationHZ, 0), 1)
    }

    @MainActor
    private func resetSignalHZ() {
        samplesHZ.removeAll()
        peakTimesHZ.removeAll()
        rrIntervalsHZ.removeAll()
        recentBPMsHZ.removeAll()
        pulseHZ = 0
        signalQualityHZ = 0
    }

    @MainActor
    private func detectPeakHZ() {
        guard samplesHZ.count >= 12 else { return }
        let recentHZValue = Array(samplesHZ.suffix(30))
        let valuesHZValue = recentHZValue.map(\.redHZ)
        let meanHZValue = valuesHZValue.reduce(0, +) / Double(valuesHZValue.count)
        let varianceHZValue = valuesHZValue.map { ($0 - meanHZValue) * ($0 - meanHZValue) }.reduce(0, +) / Double(valuesHZValue.count)
        let standardDeviationHZValue = sqrt(varianceHZValue)
        guard standardDeviationHZValue > 0.8 else { return }
        guard recentHZValue.count >= 3 else { return }
        let peakIndexHZValue = recentHZValue.count - 2
        let peakHZValue = recentHZValue[peakIndexHZValue]
        guard peakHZValue.redHZ > recentHZValue[peakIndexHZValue - 1].redHZ,
              peakHZValue.redHZ >= recentHZValue[peakIndexHZValue + 1].redHZ,
              peakHZValue.redHZ > meanHZValue + standardDeviationHZValue * 0.25 else { return }
        let peakTimeHZValue = peakHZValue.timeHZ
        if let lastPeakHZValue = peakTimesHZ.last {
            let intervalHZValue = peakTimeHZValue - lastPeakHZValue
            guard intervalHZValue >= 0.45 else { return }
            guard intervalHZValue <= 2.0 else {
                peakTimesHZ.removeAll()
                rrIntervalsHZ.removeAll()
                return
            }
            // 信号异常判定：间隔对应的瞬时心率必须落在 40–240。
            let instantBPMHZValue = 60.0 / intervalHZValue
            guard instantBPMHZValue >= 40, instantBPMHZValue <= 240 else {
                peakTimesHZ.removeAll()
                rrIntervalsHZ.removeAll()
                return
            }
            let localValuesHZValue = recentHZValue.map(\.redHZ)
            let localMeanHZValue = localValuesHZValue.reduce(0, +) / Double(localValuesHZValue.count)
            let localMinHZValue = localValuesHZValue.min() ?? 0
            let localMaxHZValue = localValuesHZValue.max() ?? 0
            let amplitudeHZValue = localMaxHZValue - localMinHZValue
            if modeHZ == .accurateHZMode {
                let normalizedAmplitudeHZValue = amplitudeHZValue / 190.0
                let peakToValleyHZValue = localMaxHZValue / max(localMinHZValue, 0.001)
                let amplitudeRatioHZValue = (localMaxHZValue - localMeanHZValue) / max(localMeanHZValue - localMinHZValue, 0.001)
                guard peakToValleyHZValue > 2.0,
                      amplitudeRatioHZValue > 2.0,
                      normalizedAmplitudeHZValue >= 0.3,
                      normalizedAmplitudeHZValue <= 0.8 else { return }
            }
            rrIntervalsHZ.append(intervalHZValue)
            if rrIntervalsHZ.count > 60 { rrIntervalsHZ.removeFirst() }
        }
        peakTimesHZ.append(peakTimeHZValue)
        if peakTimesHZ.count > 30 { peakTimesHZ.removeFirst() }

        guard rrIntervalsHZ.count >= 3 else { return }
        let medianRRHZValue = rrIntervalsHZ.sorted()[rrIntervalsHZ.count / 2]
        let toleranceHZValue = modeHZ == .fastHZMode ? 0.15 : 0.5
        let filteredHZValue = rrIntervalsHZ.filter { abs($0 - medianRRHZValue) <= medianRRHZValue * toleranceHZValue }
        guard filteredHZValue.count >= 3 else { return }
        let robustRRHZValue = filteredHZValue.sorted()[filteredHZValue.count / 2]
        let bpmHZValue = 60.0 / robustRRHZValue
        guard bpmHZValue >= 40, bpmHZValue <= 240 else { return }
        recentBPMsHZ.append(bpmHZValue)
        if recentBPMsHZ.count > 6 { recentBPMsHZ.removeFirst() }
        let smoothedBPMHZValue = recentBPMsHZ.sorted()[recentBPMsHZ.count / 2]
        pulseHZ = smoothedBPMHZValue
        signalQualityHZ = min(max(1 - standardDeviationHZValue / 20, 0.1), 1)
    }

    @MainActor
    private func finishMeasurementHZ() {
        guard !didFinishHZ else { return }
        didFinishHZ = true
        progressHZ = 1
        phaseHZ = .finishedHZPhase
        stopCaptureHZ()
        guard pulseHZ >= 40, pulseHZ <= 240, rrIntervalsHZ.count >= 3 else {
            phaseHZ = .preparationFailedHZPhase(PPGCaptureErrorHZ.noSignalHZ.localizedDescription)
            completionHZ?(nil)
            return
        }
        let startHZValue = sessionStartHZHZ ?? Date().addingTimeInterval(-totalDurationHZ)
        let inputHZValue = PPGMeasurementHZInput(
            ppgHZPulse: pulseHZ,
            ppgHZRRIntervals: rrIntervalsHZ,
            ppgHZQuality: signalQualityHZ,
            ppgHZMode: modeHZ,
            ppgHZSessionStart: startHZValue,
            ppgHZSessionEnd: Date()
        )
        completionHZ?(inputHZValue)
    }

    deinit {
        syntheticTimerHZ?.invalidate()
    }
}

extension PPGCaptureHZService: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBufferHZValue = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let timestampHZValue = CMSampleBufferGetPresentationTimeStamp(sampleBuffer).seconds
        CVPixelBufferLockBaseAddress(pixelBufferHZValue, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBufferHZValue, .readOnly) }
        guard let baseAddressHZValue = CVPixelBufferGetBaseAddress(pixelBufferHZValue) else { return }
        let widthHZValue = CVPixelBufferGetWidth(pixelBufferHZValue)
        let heightHZValue = CVPixelBufferGetHeight(pixelBufferHZValue)
        let bytesPerRowHZValue = CVPixelBufferGetBytesPerRow(pixelBufferHZValue)
        let bytePtrHZValue = baseAddressHZValue.assumingMemoryBound(to: UInt8.self)
        let sampleStrideHZValue = 8
        let centerWidthHZValue = max(widthHZValue / 3, 1)
        let centerHeightHZValue = max(heightHZValue / 3, 1)
        let startXHZValue = widthHZValue / 2 - centerWidthHZValue / 2
        let startYHZValue = heightHZValue / 2 - centerHeightHZValue / 2
        var redSumHZValue = 0.0
        var greenSumHZValue = 0.0
        var brightnessSumHZValue = 0.0
        var countHZValue = 0
        var yHZValue = startYHZValue
        while yHZValue < startYHZValue + centerHeightHZValue {
            var xHZValue = startXHZValue
            let rowOffsetHZValue = yHZValue * bytesPerRowHZValue
            while xHZValue < startXHZValue + centerWidthHZValue {
                let offsetHZValue = rowOffsetHZValue + xHZValue * 4
                let blueHZValue = Double(bytePtrHZValue[offsetHZValue])
                let greenHZValue = Double(bytePtrHZValue[offsetHZValue + 1])
                let redHZValue = Double(bytePtrHZValue[offsetHZValue + 2])
                redSumHZValue += redHZValue
                greenSumHZValue += greenHZValue
                brightnessSumHZValue += redHZValue
                countHZValue += 1
                xHZValue += sampleStrideHZValue
            }
            yHZValue += sampleStrideHZValue
        }
        guard countHZValue > 0 else { return }
        let redAverageHZValue = redSumHZValue / Double(countHZValue)
        let greenAverageHZValue = greenSumHZValue / Double(countHZValue)
        let brightnessHZValue = (brightnessSumHZValue * 0.00390625) / Double(countHZValue)
        Task { @MainActor [weak self] in
            self?.processFrameHZ(
                redHZValue: redAverageHZValue,
                greenHZValue: greenAverageHZValue,
                brightnessHZValue: brightnessHZValue,
                timestampHZValue: timestampHZValue
            )
        }
    }
}
