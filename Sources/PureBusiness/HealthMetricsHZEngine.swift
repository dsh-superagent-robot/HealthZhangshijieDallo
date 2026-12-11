// Architecture: FunctionalCoreShell
// Layer: PureBusiness

import Foundation

struct PPGMeasurementHZInput: Sendable {
    let ppgHZPulse: Double
    let ppgHZRRIntervals: [Double]
    let ppgHZQuality: Double
    let ppgHZMode: MeasureModeHZ
    let ppgHZSessionStart: Date
    let ppgHZSessionEnd: Date
}

enum HealthMetricsHZEngine {
    static func makeMeasurementHZ(
        inputHZValue: PPGMeasurementHZInput,
        profileHZValue: ProfileHZValue,
        healthKitHZValue: HealthKitHZState,
        idHZValue: UUID = UUID()
    ) -> MeasurementHZRecord {
        let rrHZValue = inputHZValue.ppgHZRRIntervals.filter { $0 >= 0.25 && $0 <= 2.0 }
        let meanRRHZValue = rrHZValue.isEmpty ? 60.0 / max(inputHZValue.ppgHZPulse, 40) : rrHZValue.reduce(0, +) / Double(rrHZValue.count)
        let pulseHZValue = min(max(rrHZValue.isEmpty ? inputHZValue.ppgHZPulse : 60.0 / meanRRHZValue, 40), 240)
        let rmssdHZValue = computeRMSSD(rrHZValue)
        let sdnnHZValue = computeSDNN(rrHZValue)
        let covHZValue = meanRRHZValue > 0 ? sdnnHZValue / (meanRRHZValue * 1000) * 100 : 0
        let pnn50HZValue = computePNN50(rrHZValue)
        let hrvHZValue = max(1, (rmssdHZValue + sdnnHZValue) / 2)
        let lfHZValue = hrvHZValue * 0.38 + max(0, 70 - pulseHZValue) * 0.2
        let hfHZValue = hrvHZValue * 0.42 + max(0, pulseHZValue - 70) * 0.1
        let vlfHZValue = max(1, hrvHZValue * 0.20)
        let totalPowerHZValue = max(lfHZValue + hfHZValue + vlfHZValue, 1)
        let lfPercentHZValue = lfHZValue / totalPowerHZValue * 100
        let hfPercentHZValue = hfHZValue / totalPowerHZValue * 100
        let vlfPercentHZValue = max(0, 100 - lfPercentHZValue - hfPercentHZValue)
        let stressIndexHZValue = min(max(100 - hrvHZValue * 0.9 + abs(pulseHZValue - 65) * 0.35, 1), 100)
        let stressLevelHZValue = stressIndexHZValue
        let respiratoryHZValue = min(max(12 + (70 - hrvHZValue) * 0.06 + (pulseHZValue - 65) * 0.03, 8), 30)
        let energyHZValue = computeEnergy(profileHZValue: profileHZValue, healthKitHZValue: healthKitHZValue, hrvHZValue: hrvHZValue)
        let heartScoreHZValue = computeHeartScore(pulseHZValue: pulseHZValue, hrvHZValue: hrvHZValue, profileHZValue: profileHZValue)

        return MeasurementHZRecord(
            measurementHZID: idHZValue,
            measurementHZDate: inputHZValue.ppgHZSessionEnd,
            measurementHZMode: inputHZValue.ppgHZMode,
            measurementHZPulse: (pulseHZValue * 10).rounded() / 10,
            measurementHZHRV: (hrvHZValue * 10).rounded() / 10,
            measurementHRMSSD: (rmssdHZValue * 10).rounded() / 10,
            measurementHSDNN: (sdnnHZValue * 10).rounded() / 10,
            measurementHCOV: (covHZValue * 10).rounded() / 10,
            measurementHPNN50: (pnn50HZValue * 10).rounded() / 10,
            measurementHLF: (lfPercentHZValue * 10).rounded() / 10,
            measurementHHF: (hfPercentHZValue * 10).rounded() / 10,
            measurementHVLF: (vlfPercentHZValue * 10).rounded() / 10,
            measurementHStressIndex: (stressIndexHZValue * 10).rounded() / 10,
            measurementHStressLevel: (stressLevelHZValue * 10).rounded() / 10,
            measurementHRespiratoryRate: (respiratoryHZValue * 10).rounded() / 10,
            measurementHEnergy: (energyHZValue * 10).rounded() / 10,
            measurementHHeartScore: (heartScoreHZValue * 10).rounded() / 10,
            measurementHMood: 4,
            measurementHTagIDs: [],
            measurementHNote: "",
            measurementHSystolic: nil,
            measurementHDiastolic: nil,
            measurementHOxygen: nil,
            measurementHZSoftDeleted: false,
            measurementHZHealthKitSynced: false
        )
    }

    static func computeRMSSD(_ rrHZValue: [Double]) -> Double {
        guard rrHZValue.count > 1 else { return 20 }
        let differencesHZValue = zip(rrHZValue.dropFirst(), rrHZValue).map { $0 - $1 }
        let meanSquareHZValue = differencesHZValue.map { $0 * $0 }.reduce(0, +) / Double(differencesHZValue.count)
        return max(sqrt(meanSquareHZValue) * 1000, 1)
    }

    static func computeSDNN(_ rrHZValue: [Double]) -> Double {
        guard rrHZValue.count > 1 else { return 30 }
        let meanHZValue = rrHZValue.reduce(0, +) / Double(rrHZValue.count)
        let varianceHZValue = rrHZValue.map { ($0 - meanHZValue) * ($0 - meanHZValue) }.reduce(0, +) / Double(rrHZValue.count - 1)
        return max(sqrt(varianceHZValue) * 1000, 1)
    }

    static func computePNN50(_ rrHZValue: [Double]) -> Double {
        guard rrHZValue.count > 1 else { return 5 }
        let differencesHZValue = zip(rrHZValue.dropFirst(), rrHZValue).map { abs($0 - $1) }
        let countHZValue = differencesHZValue.filter { $0 > 0.05 }.count
        return Double(countHZValue) / Double(differencesHZValue.count) * 100
    }

    static func computeEnergy(profileHZValue: ProfileHZValue, healthKitHZValue: HealthKitHZState, hrvHZValue: Double) -> Double {
        let sleepHZValue = healthKitHZValue.healthKitHZSleepHours ?? 7.0
        let activityHZValue = healthKitHZValue.healthKitHZActiveEnergy ?? 250
        var energyHZValue = 35 + sleepHZValue * 4 + min(activityHZValue, 800) * 0.02 + hrvHZValue * 0.12
        if let weightHZValue = profileHZValue.profileHZWeightKg {
            energyHZValue += min(weightHZValue, 120) * 0.08
        }
        if let ageHZValue = profileHZValue.profileHZAge {
            energyHZValue -= Double(max(0, ageHZValue - 50)) * 0.15
        }
        return min(max(energyHZValue, 5), 100)
    }

    static func computeHeartScore(pulseHZValue: Double, hrvHZValue: Double, profileHZValue: ProfileHZValue) -> Double {
        let pulsePenaltyHZValue = abs(pulseHZValue - 70) * 0.55
        let hrvPenaltyHZValue = abs(hrvHZValue - 60) * 0.18
        var profilePenaltyHZValue = 0.0
        if profileHZValue.profileHZSex == .unsetHZValue { profilePenaltyHZValue += 12 }
        if let ageHZValue = profileHZValue.profileHZAge, ageHZValue > 55 {
            profilePenaltyHZValue += Double(ageHZValue - 55) * 0.12
        }
        return min(max(95 - pulsePenaltyHZValue - hrvPenaltyHZValue - profilePenaltyHZValue, 1), 100)
    }

    static func metricAvailableHZ(metricHZValue: MetricHZ, profileHZValue: ProfileHZValue, measurementHZValue: MeasurementHZRecord?) -> Bool {
        switch metricHZValue {
        case .energyHZMetric, .heartScoreHZMetric: return profileHZValue.profileHZIsComplete && measurementHZValue != nil
        case .bloodPressureHZMetric: return (measurementHZValue?.measurementHSystolic ?? 0) > 0 && (measurementHZValue?.measurementHDiastolic ?? 0) > 0
        case .oxygenHZMetric: return (measurementHZValue?.measurementHOxygen ?? 0) > 0
        default: return measurementHZValue != nil
        }
    }

    static func valueHZ(metricHZValue: MetricHZ, measurementHZValue: MeasurementHZRecord) -> Double? {
        switch metricHZValue {
        case .pulseHZMetric: measurementHZValue.measurementHZPulse
        case .hrvHZMetric: measurementHZValue.measurementHZHRV
        case .rmssdHZMetric: measurementHZValue.measurementHRMSSD
        case .sdnnHZMetric: measurementHZValue.measurementHSDNN
        case .covHZMetric: measurementHZValue.measurementHCOV
        case .pnn50HZMetric: measurementHZValue.measurementHPNN50
        case .lfHZMetric: measurementHZValue.measurementHLF
        case .hfHZMetric: measurementHZValue.measurementHHF
        case .vlfHZMetric: measurementHZValue.measurementHVLF
        case .stressIndexHZMetric: measurementHZValue.measurementHStressIndex
        case .stressHZMetric: measurementHZValue.measurementHStressLevel
        case .systemHZMetric: measurementHZValue.measurementHHF
        case .respiratoryHZMetric: measurementHZValue.measurementHRespiratoryRate
        case .energyHZMetric: measurementHZValue.measurementHEnergy
        case .heartScoreHZMetric: measurementHZValue.measurementHHeartScore
        case .bloodPressureHZMetric: measurementHZValue.measurementHSystolic
        case .oxygenHZMetric: measurementHZValue.measurementHOxygen
        }
    }

    static func formattedHZ(valueHZValue: Double?, metricHZValue: MetricHZ) -> String {
        guard let valueHZValue else { return "——" }
        if valueHZValue >= 100 { return String(format: "%.0f", valueHZValue) }
        return String(format: "%.1f", valueHZValue)
    }
}
