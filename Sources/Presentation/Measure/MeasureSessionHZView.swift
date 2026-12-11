// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import AVFoundation
import UIKit
import Combine

enum MeasureSessionPhaseHZ: Equatable {
    case captureHZPhase
    case analyzingHZPhase
    case summaryHZPhase
    case detailsHZPhase
    case addDataHZPhase

    var titleHZ: String {
        switch self {
        case .captureHZPhase: "测量心率"
        case .analyzingHZPhase: "分析中"
        case .summaryHZPhase: "你的结果"
        case .detailsHZPhase: "你的结果"
        case .addDataHZPhase: "添加数据"
        }
    }
}

struct MeasureSessionHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @EnvironmentObject private var healthKitHZValue: HealthKitHZManager
    @EnvironmentObject private var notificationHZValue: NotificationHZManager
    @Environment(\.dismiss) private var dismissHZValue

    let modeHZValue: MeasureModeHZ

    @StateObject private var detectorHZValue = PPGCaptureHZService()
    @State private var phaseHZValue: MeasureSessionPhaseHZ = .captureHZPhase
    @State private var didStartHZValue = false
    @State private var pendingMeasurementHZValue: MeasurementHZRecord?
    @State private var savedMeasurementHZValue: MeasurementHZRecord?
    @State private var analysisProgressHZValue: Double = 0
    @State private var analysisTaskHZValue: Task<Void, Never>?
    @State private var showCancelConfirmHZValue = false
    @State private var showHelpHZValue = false
    @State private var showManualHZValue = false
    @State private var selectedMetricHZValue: MetricHZ?
    @State private var alertMessageHZValue: String?
    @State private var factIndexHZValue = 0
    @State private var recordingStartHZValue = Date()

    private let factTimerHZ = Timer.publish(every: 10, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            HZTheme.pageHZBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                topBarHZ
                Group {
                    switch phaseHZValue {
                    case .captureHZPhase:
                        capturePhaseHZ
                    case .analyzingHZPhase:
                        analyzingPhaseHZ
                    case .summaryHZPhase:
                        if let summaryMeasurementHZValue = savedMeasurementHZValue {
                            ResultSummaryHZView(
                                measurementHZValue: summaryMeasurementHZValue,
                                onContinueHZValue: { withAnimation(.easeInOut(duration: 0.25)) { phaseHZValue = .detailsHZPhase } },
                                onAddDataHZValue: { showAddDataHZ() },
                                onManualDataHZValue: { showManualHZValue = true },
                                onMetricHZValue: { metricHZValue in selectedMetricHZValue = metricHZValue }
                            )
                        } else {
                            ProgressView()
                        }
                    case .detailsHZPhase:
                        if let detailMeasurementHZValue = savedMeasurementHZValue {
                            ResultDetailHZView(
                                measurementHZValue: detailMeasurementHZValue,
                                onContinueHZValue: { withAnimation(.easeInOut(duration: 0.25)) { phaseHZValue = .addDataHZPhase } },
                                onMetricHZValue: { metricHZValue in selectedMetricHZValue = metricHZValue }
                            )
                        } else {
                            ProgressView()
                        }
                    case .addDataHZPhase:
                        if let addDataMeasurementHZValue = savedMeasurementHZValue {
                            AddDataHZView(
                                measurementHZValue: addDataMeasurementHZValue,
                                onSaveHZValue: { updatedHZValue in
                                    self.savedMeasurementHZValue = updatedHZValue
                                    finishFlowHZ()
                                }
                            )
                        } else {
                            ProgressView()
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            storeHZValue.setMeasureFlowActiveHZ(true)
        }
        .onDisappear {
            detectorHZValue.stopHZ()
            analysisTaskHZValue?.cancel()
            storeHZValue.setMeasureFlowActiveHZ(false)
        }
        .onReceive(factTimerHZ) { _ in
            guard phaseHZValue == .captureHZPhase else { return }
            factIndexHZValue = (factIndexHZValue + 1) % max(ContentHZRepository.heartFactsHZ.count, 1)
        }
        .sheet(isPresented: $showHelpHZValue) {
            MeasureHelpHZView()
        }
        .sheet(isPresented: $showManualHZValue) {
            if let manualMeasurementHZValue = savedMeasurementHZValue {
                NavigationStack {
                    ManualDataHZView(measurementHZValue: manualMeasurementHZValue) { updatedHZValue in
                        self.savedMeasurementHZValue = updatedHZValue
                    }
                }
            }
        }
        .sheet(item: $selectedMetricHZValue) { metricHZValue in
            NavigationStack {
                MetricDetailHZView(
                    metricHZValue: metricHZValue,
                    measurementIDHZValue: savedMeasurementHZValue?.measurementHZID
                )
            }
        }
        .alert("提示", isPresented: Binding(
            get: { alertMessageHZValue != nil },
            set: { if !$0 { alertMessageHZValue = nil } }
        )) {
            Button("好", role: .cancel) { alertMessageHZValue = nil }
        } message: {
            Text(alertMessageHZValue ?? "")
        }
        .confirmationDialog("结束本次测量？", isPresented: $showCancelConfirmHZValue, titleVisibility: .visible) {
            Button("放弃测量", role: .destructive) { abandonMeasurementHZ() }
            Button("继续测量", role: .cancel) {}
        } message: {
            Text("放弃后不会保存本次数据。")
        }
        .accessibilityIdentifier("measureSessionScreen")
    }

    private var topBarHZ: some View {
        HStack(spacing: 12) {
            Button {
                closeTappedHZ()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(phaseHZValue == .captureHZPhase ? .white : HZTheme.primaryHZText)
                    .frame(width: 36, height: 36)
                    .background(phaseHZValue == .captureHZPhase ? Color.white.opacity(0.16) : HZTheme.placeholderHZSurface)
                    .clipShape(Circle())
            }
            .accessibilityIdentifier("closeMeasureSession")
            Spacer()
            Text(phaseHZValue.titleHZ)
                .font(.hzHeadline)
                .foregroundStyle(phaseHZValue == .captureHZPhase ? .white : HZTheme.primaryHZText)
            Spacer()
            if phaseHZValue == .captureHZPhase {
                Button {
                    showHelpHZValue = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.white.opacity(0.16))
                        .clipShape(Circle())
                }
                .accessibilityIdentifier("measureHelpButton")
            } else {
                Color.clear.frame(width: 36, height: 36)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(phaseHZValue == .captureHZPhase ? Color.black : HZTheme.pageHZBackground)
    }

    // MARK: capture

    @ViewBuilder
    private var capturePhaseHZ: some View {
        if let errorHZValue = detectorHZValue.captureErrorHZ {
            switch errorHZValue {
            case .permissionDeniedHZ:
                CameraPermissionHZView(
                    onOpenSettingsHZValue: openSettingsHZ,
                    onBackHZValue: { dismissHZValue() }
                )
            case .cameraUnavailableHZ, .configurationFailedHZ:
                CameraUnavailableHZView(
                    onRetryHZValue: { retryDetectionHZ() },
                    onBackHZValue: { dismissHZValue() }
                )
            case .noSignalHZ:
                noSignalHZView
            case .cancelledHZ:
                noSignalHZView
            }
        } else {
            captureCameraHZView
        }
    }

    private var captureCameraHZView: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if !detectorHZValue.shouldUseSyntheticHZ {
                CameraPreviewViewHZ(sessionHZ: detectorHZValue.previewSessionHZ)
                    .ignoresSafeArea()
                    .opacity(0.9)
            } else {
                LinearGradient(colors: [Color(red: 0.08, green: 0.09, blue: 0.14), Color(red: 0.25, green: 0.10, blue: 0.16)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            }
            Color.black.opacity(0.35).ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 10)
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.16), lineWidth: 9)
                        .frame(width: 220, height: 220)
                    Circle()
                        .trim(from: 0, to: min(max(detectorHZValue.progressHZ, 0), 1))
                        .stroke(
                            LinearGradient(colors: [HZTheme.heartHZRed, HZTheme.accentHZOrange], startPoint: .top, endPoint: .bottom),
                            style: StrokeStyle(lineWidth: 9, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                        .frame(width: 220, height: 220)
                        .animation(.easeInOut(duration: 0.3), value: detectorHZValue.progressHZ)
                    HZHeartHZ(activeHZValue: detectorHZValue.isBrightnessInBandHZ, sizeHZValue: 96)
                    if detectorHZValue.pulseHZ > 0 {
                        VStack {
                            Spacer()
                            Text("\(Int(detectorHZValue.pulseHZ))")
                                .font(.system(size: 30, weight: .bold, design: .rounded).monospacedDigit())
                                .foregroundStyle(.white)
                            Text("bpm")
                                .font(.hzCaption)
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .frame(width: 220, height: 220)
                        .offset(y: 54)
                    }
                }
                .padding(.top, 6)

                VStack(spacing: 5) {
                    Text(statusTitleHZ)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(statusSubtitleHZ)
                        .font(.hzFootnote)
                        .foregroundStyle(.white.opacity(0.72))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 34)
                }

                if didStartHZValue {
                    HStack(spacing: 14) {
                        progressMetricHZ(titleHZValue: "进度", valueHZValue: "\(Int(detectorHZValue.progressHZ * 100))%")
                        progressMetricHZ(titleHZValue: "采样率", valueHZValue: String(format: "%.0f Hz", detectorHZValue.samplingRateHZ))
                        progressMetricHZ(titleHZValue: "信号", valueHZValue: detectorHZValue.isBrightnessInBandHZ ? "已到位" : "调整中")
                    }
                    .padding(.horizontal, 28)
                }

                Spacer(minLength: 4)

                if !didStartHZValue {
                    Button {
                        startDetectionHZ()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "hand.tap.fill")
                            Text("轻触开始测量")
                        }
                    }
                    .buttonStyle(HZPrimaryButtonStyle())
                    .padding(.horizontal, 30)
                    .accessibilityIdentifier("startPulseMeasurement")
                } else if detectorHZValue.phaseHZ.isFailureHZ {
                    Button("重新测量") { retryDetectionHZ() }
                        .buttonStyle(HZPrimaryButtonStyle())
                        .padding(.horizontal, 30)
                }

                VStack(spacing: 5) {
                    if !ContentHZRepository.heartFactsHZ.isEmpty {
                        Text("你知道吗？")
                            .font(.hzCaption2.weight(.semibold))
                            .foregroundStyle(HZTheme.accentHZOrange)
                        Text(ContentHZRepository.heartFactsHZ[factIndexHZValue % ContentHZRepository.heartFactsHZ.count])
                            .font(.hzFootnote)
                            .foregroundStyle(.white.opacity(0.82))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 26)
                            .animation(.easeInOut(duration: 0.35), value: factIndexHZValue)
                    }
                }
                .frame(minHeight: 76)
                .padding(.bottom, 16)
            }
            .padding(.top, 4)
        }
    }

    private var statusTitleHZ: String {
        if !didStartHZValue { return "把食指放在后置摄像头上" }
        if detectorHZValue.phaseHZ.isFailureHZ {
            return detectorHZValue.captureErrorHZ == .noSignalHZ ? "没有检测到稳定脉搏" : "测量遇到问题"
        }
        if !detectorHZValue.isBrightnessInBandHZ {
            return "请调整手指位置"
        }
        switch detectorHZValue.phaseHZ {
        case .calibratingHZPhase: return "正在准备"
        case .detectingHZPhase: return "正在检测脉搏"
        case .readingHZPhase: return "正在读数"
        case .finishedHZPhase: return "测量完成"
        default: return "正在测量心率"
        }
    }

    private var statusSubtitleHZ: String {
        if !didStartHZValue {
            return "让屏幕上的心形变为红色，并保持手指不动，直到测量完成。"
        }
        if detectorHZValue.phaseHZ.isFailureHZ {
            return detectorHZValue.captureErrorHZ?.localizedDescription ?? "请重新测量。"
        }
        return "保持手指不动，直到测量完成。请勿用力按压摄像头。"
    }

    private func progressMetricHZ(titleHZValue: String, valueHZValue: String) -> some View {
        VStack(spacing: 2) {
            Text(titleHZValue)
                .font(.hzCaption2)
                .foregroundStyle(.white.opacity(0.6))
            Text(valueHZValue)
                .font(.hzCaption.weight(.semibold))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
    }

    private var noSignalHZView: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "waveform.slash")
                .font(.system(size: 56))
                .foregroundStyle(HZTheme.accentHZOrange)
            Text("没有检测到稳定的脉搏")
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
            Text(detectorHZValue.diagnosticHZ ?? "请确认食指完全覆盖后置摄像头与闪光灯，并保持不动后重试。")
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Button("重新测量") { retryDetectionHZ() }
                .buttonStyle(HZPrimaryButtonStyle())
                .padding(.horizontal, 30)
            Button("返回") { dismissHZValue() }
                .buttonStyle(HZSecondaryButtonStyle())
                .padding(.horizontal, 30)
            Spacer()
        }
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
    }

    // MARK: analyzing

    private var analyzingPhaseHZ: some View {
        VStack(spacing: 22) {
            Spacer()
            ZStack {
                Circle()
                    .stroke(HZTheme.ringHZTrack, lineWidth: 12)
                    .frame(width: 176, height: 176)
                Circle()
                    .trim(from: 0, to: analysisProgressHZValue)
                    .stroke(
                        LinearGradient(colors: [HZTheme.heartHZRed, HZTheme.accentHZBlue], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .frame(width: 176, height: 176)
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundStyle(HZTheme.heartHZRed)
            }
            Text("正在分析你的测量")
                .font(.hzTitle2)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("正在计算心率、HRV、压力、能量与呼吸率等指标。")
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Text("请稍候…")
                .font(.hzFootnote)
                .foregroundStyle(HZTheme.tertiaryHZText)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
    }

    // MARK: actions

    private func startDetectionHZ() {
        guard !didStartHZValue else { return }
        didStartHZValue = true
        recordingStartHZValue = Date()
        detectorHZValue.startHZ(modeHZValue: modeHZValue) { inputHZValue in
            Task { @MainActor in
                guard let inputHZValue else { return }
                let measurementHZValue = HealthMetricsHZEngine.makeMeasurementHZ(
                    inputHZValue: inputHZValue,
                    profileHZValue: storeHZValue.profileHZValue,
                    healthKitHZValue: storeHZValue.snapshotHZValue.healthKitHZValue
                )
                self.pendingMeasurementHZValue = measurementHZValue
                self.beginAnalysisHZ()
            }
        }
    }

    private func retryDetectionHZ() {
        detectorHZValue.stopHZ()
        detectorHZValue.captureErrorHZ
        didStartHZValue = false
        startDetectionHZ()
    }

    private func beginAnalysisHZ() {
        guard let pendingMeasurementHZValue else { return }
        phaseHZValue = .analyzingHZPhase
        analysisProgressHZValue = 0.05
        analysisTaskHZValue?.cancel()
        analysisTaskHZValue = Task { @MainActor in
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            analysisProgressHZValue = 0.75
            await saveMeasurementHZ(pendingMeasurementHZValue)
        }
    }

    private func saveMeasurementHZ(_ measurementHZValue: MeasurementHZRecord) async {
        do {
            let savedHZValue = try await storeHZValue.applyHZ(.addMeasurementHZRecord(measurementHZValue))
            self.savedMeasurementHZValue = savedHZValue.measurementHZRecords.first(where: { $0.measurementHZID == measurementHZValue.measurementHZID }) ?? measurementHZValue
            analysisProgressHZValue = 1
            phaseHZValue = .summaryHZPhase
            if let savedMeasureHZValue = self.savedMeasurementHZValue {
                Task {
                    await healthKitHZValue.writeHeartRateHZ(savedMeasureHZValue)
                    await healthKitHZValue.fetchHealthDataHZ()
                }
            }
        } catch {
            alertMessageHZValue = error.localizedDescription
            phaseHZValue = .captureHZPhase
            didStartHZValue = false
        }
    }

    private func showAddDataHZ() {
        analysisTaskHZValue?.cancel()
        withAnimation(.easeInOut(duration: 0.25)) { phaseHZValue = .addDataHZPhase }
    }

    private func closeTappedHZ() {
        switch phaseHZValue {
        case .captureHZPhase:
            if didStartHZValue {
                showCancelConfirmHZValue = true
            } else {
                dismissHZValue()
            }
        case .analyzingHZPhase:
            showCancelConfirmHZValue = true
        case .summaryHZPhase, .detailsHZPhase, .addDataHZPhase:
            finishFlowHZ()
        }
    }

    private func abandonMeasurementHZ() {
        detectorHZValue.cancelHZ()
        detectorHZValue.stopHZ()
        analysisTaskHZValue?.cancel()
        dismissHZValue()
    }

    private func finishFlowHZ() {
        NotificationCenter.default.post(name: .measureFlowHZFinished, object: nil)
        dismissHZValue()
    }

    private func openSettingsHZ() {
        guard let urlHZValue = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(urlHZValue)
    }
}

extension Notification.Name {
    static let measureFlowHZFinished = Notification.Name("measureFlowHZFinished")
}

struct CameraPreviewViewHZ: UIViewRepresentable {
    let sessionHZ: AVCaptureSession

    func makeUIView(context: Context) -> CameraPreviewUIViewHZ {
        let viewHZValue = CameraPreviewUIViewHZ()
        viewHZValue.previewLayerHZ.session = sessionHZ
        viewHZValue.previewLayerHZ.videoGravity = .resizeAspectFill
        return viewHZValue
    }

    func updateUIView(_ uiViewHZValue: CameraPreviewUIViewHZ, context: Context) {
        uiViewHZValue.previewLayerHZ.frame = uiViewHZValue.bounds
    }
}

final class CameraPreviewUIViewHZ: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayerHZ: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayerHZ.frame = bounds
    }
}

struct CameraPermissionHZView: View {
    let onOpenSettingsHZValue: () -> Void
    let onBackHZValue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "camera.fill")
                .font(.system(size: 56))
                .foregroundStyle(HZTheme.accentHZRed)
            Text("无法访问相机")
                .font(.hzTitle2)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("脉迹使用相机测量你的心率。要允许访问：打开“设置” > “脉迹” > 允许“相机”。")
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("前往设置") { onOpenSettingsHZValue() }
                .buttonStyle(HZPrimaryButtonStyle())
                .padding(.horizontal, 32)
            Button("返回") { onBackHZValue() }
                .buttonStyle(HZSecondaryButtonStyle())
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("cameraPermissionScreen")
    }
}

struct CameraUnavailableHZView: View {
    let onRetryHZValue: () -> Void
    let onBackHZValue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "camera.badge.ellipsis")
                .font(.system(size: 56))
                .foregroundStyle(HZTheme.accentHZOrange)
            Text("相机不可用")
                .font(.hzTitle2)
                .foregroundStyle(HZTheme.primaryHZText)
            Text("请检查设备设置后重试。")
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
            Button("重试") { onRetryHZValue() }
                .buttonStyle(HZPrimaryButtonStyle())
                .padding(.horizontal, 32)
            Button("返回") { onBackHZValue() }
                .buttonStyle(HZSecondaryButtonStyle())
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(HZTheme.pageHZBackground.ignoresSafeArea())
        .accessibilityIdentifier("cameraUnavailableScreen")
    }
}

struct MeasureHelpHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    @State private var expandedIndexHZValue: Int?

    private let itemsHZ: [(String, String)] = [
        ("如何测量？", "把食指轻轻覆盖后置摄像头和闪光灯，保持不动。屏幕上的心形变为红色后，继续保持 25 秒。"),
        ("为什么需要闪光灯？", "闪光灯照亮指尖，摄像头通过血液对光吸收的细微变化检测脉搏。"),
        ("测不到数据怎么办？", "确认手指覆盖摄像头与闪光灯，不要用力按压；手部保持温暖，必要时重新开始测量。"),
        ("结果准确吗？", "本应用使用接触式光电容积脉搏波（PPG）估算指标，仅供日常健康参考，不构成医疗诊断。"),
        ("测量时能说话或移动吗？", "不能。移动、说话或改变按压力度都会影响信号质量，请保持静止直到测量完成。")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text("如何测量你的心率")
                        .font(.hzTitle2)
                        .foregroundStyle(HZTheme.primaryHZText)
                    Text("脉迹使用接触式 PPG：后置摄像头记录指尖血液容积变化，闪光灯提供稳定光源。")
                        .font(.hzSubheadline)
                        .foregroundStyle(HZTheme.secondaryHZText)
                        .padding(.bottom, 6)
                    ForEach(Array(itemsHZ.enumerated()), id: \.offset) { pairHZValue in
                        VStack(alignment: .leading, spacing: 6) {
                            Button {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    expandedIndexHZValue = expandedIndexHZValue == pairHZValue.offset ? nil : pairHZValue.offset
                                }
                            } label: {
                                HStack {
                                    Text(pairHZValue.element.0)
                                        .font(.hzHeadline)
                                        .foregroundStyle(HZTheme.primaryHZText)
                                    Spacer()
                                    Image(systemName: expandedIndexHZValue == pairHZValue.offset ? "chevron.up" : "chevron.down")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(HZTheme.tertiaryHZText)
                                }
                            }
                            .buttonStyle(.plain)
                            if expandedIndexHZValue == pairHZValue.offset {
                                Text(pairHZValue.element.1)
                                    .font(.hzSubheadline)
                                    .foregroundStyle(HZTheme.secondaryHZText)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(14)
                        .background(HZTheme.cardHZBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                }
                .padding(18)
            }
            .background(HZTheme.pageHZBackground.ignoresSafeArea())
            .navigationTitle("帮助")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismissHZValue() }
                }
            }
        }
    }
}
