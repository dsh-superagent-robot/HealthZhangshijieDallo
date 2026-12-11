// Architecture: FunctionalCoreShell
// Layer: Presentation

import Foundation
import SwiftUI

enum PaywallPositionHZ: String, CaseIterable, Identifiable, Sendable {
    case heartRateHZPosition = "heart_rate"
    case stressTestHZPosition = "stress_test"
    case bloodPressureHZPosition = "blood_pressure"
    case dietHZPosition = "diet"
    case mentalTestsHZPosition = "mental_tests"
    case habitTrackerHZPosition = "habit_tracker"
    case selfLoveHZPosition = "self_love"
    case winbackHZPosition = "winback"
    case oximeterHZPosition = "oximeter"
    case measurePulseHZPosition = "measurePulse"

    var id: String { rawValue }

    var quotaIndexHZ: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }

    var titleHZ: String {
        switch self {
        case .heartRateHZPosition: "心率测量"
        case .stressTestHZPosition: "压力测试"
        case .bloodPressureHZPosition: "血压记录"
        case .dietHZPosition: "饮食计划"
        case .mentalTestsHZPosition: "心理测试"
        case .habitTrackerHZPosition: "习惯追踪"
        case .selfLoveHZPosition: "自爱计划"
        case .winbackHZPosition: "专属优惠"
        case .oximeterHZPosition: "血氧记录"
        case .measurePulseHZPosition: "测量脉搏"
        }
    }

    var benefitHZ: String {
        switch self {
        case .heartRateHZPosition: "无限次测量与完整健康趋势"
        case .stressTestHZPosition: "完整压力测试与解读"
        case .bloodPressureHZPosition: "血压日志的完整访问"
        case .dietHZPosition: "全部饮食计划与购物清单"
        case .mentalTestsHZPosition: "23 份心理测评完整结果"
        case .habitTrackerHZPosition: "无限习惯与提醒"
        case .selfLoveHZPosition: "14 天自爱计划全部内容"
        case .winbackHZPosition: "限时专属优惠"
        case .oximeterHZPosition: "血氧记录与趋势"
        case .measurePulseHZPosition: "测量脉搏完整功能"
        }
    }
}

@MainActor
final class PaywallHZCoordinator: ObservableObject {
    @Published var activeHZPosition: PaywallPositionHZ?

    func presentHZ(_ positionHZValue: PaywallPositionHZ) {
        activeHZPosition = positionHZValue
    }

    func dismissHZ() {
        activeHZPosition = nil
    }
}
