// Architecture: FunctionalCoreShell
// Layer: Presentation / Application

import Foundation
import HealthKit

@MainActor
final class HealthKitHZManager: ObservableObject {
    @Published var statusHZMessage: String = "尚未授权"
    @Published var isRequestingHZ = false
    @Published var showGuideHZ = false
    @Published var lastErrorHZ: String?

    private let storeHZ: AppHZStore
    private let healthStoreHZ = HKHealthStore()

    init(storeHZ: AppHZStore) {
        self.storeHZ = storeHZ
    }

    var isAvailableHZ: Bool { HKHealthStore.isHealthDataAvailable() }

    private var readTypesHZ: Set<HKObjectType> {
        var typesHZValue: Set<HKObjectType> = []
        if let heartRateHZ = HKObjectType.quantityType(forIdentifier: .heartRate) { typesHZValue.insert(heartRateHZ) }
        if let sleepHZ = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { typesHZValue.insert(sleepHZ) }
        if let stepsHZ = HKObjectType.quantityType(forIdentifier: .stepCount) { typesHZValue.insert(stepsHZ) }
        if let activeHZ = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) { typesHZValue.insert(activeHZ) }
        if let basalHZ = HKObjectType.quantityType(forIdentifier: .basalEnergyBurned) { typesHZValue.insert(basalHZ) }
        if let weightHZ = HKObjectType.quantityType(forIdentifier: .bodyMass) { typesHZValue.insert(weightHZ) }
        if let heightHZ = HKObjectType.quantityType(forIdentifier: .height) { typesHZValue.insert(heightHZ) }
        if let sexHZ = HKObjectType.characteristicType(forIdentifier: .biologicalSex) { typesHZValue.insert(sexHZ) }
        if let birthHZ = HKObjectType.characteristicType(forIdentifier: .dateOfBirth) { typesHZValue.insert(birthHZ) }
        return typesHZValue
    }

    private var writeTypesHZ: Set<HKSampleType> {
        var typesHZValue: Set<HKSampleType> = []
        if let heartRateHZ = HKObjectType.quantityType(forIdentifier: .heartRate) { typesHZValue.insert(heartRateHZ) }
        if let weightHZ = HKObjectType.quantityType(forIdentifier: .bodyMass) { typesHZValue.insert(weightHZ) }
        return typesHZValue
    }

    func requestAuthorizationHZ() async {
        guard isAvailableHZ else {
            statusHZMessage = "健康数据不可用"
            lastErrorHZ = "此设备不支持 HealthKit"
            return
        }
        if storeHZ.profileHZValue.profileHZHealthKitRequested {
            showGuideHZ = true
            return
        }
        var profileHZValue = storeHZ.profileHZValue
        profileHZValue.profileHZHealthKitRequested = true
        await storeHZ.applyQuietlyHZ(.updateProfileHZValue(profileHZValue))
        isRequestingHZ = true
        defer { isRequestingHZ = false }
        do {
            try await healthStoreHZ.requestAuthorization(toShare: writeTypesHZ, read: readTypesHZ)
            await refreshStatusHZ()
            await fetchHealthDataHZ()
        } catch {
            lastErrorHZ = error.localizedDescription
            statusHZMessage = "授权失败"
            var healthKitHZValue = storeHZ.snapshotHZValue.healthKitHZValue
            healthKitHZValue.healthKitHZAuthorizationStatus = "error"
            await storeHZ.applyQuietlyHZ(.updateHealthKitHZState(healthKitHZValue))
        }
    }

    func refreshStatusHZ() async {
        guard isAvailableHZ else {
            statusHZMessage = "健康数据不可用"
            return
        }
        let heartStatusHZValue = healthStoreHZ.authorizationStatus(for: HKObjectType.quantityType(forIdentifier: .heartRate)!)
        let statusKeyHZValue: String
        switch heartStatusHZValue {
        case .notDetermined: statusKeyHZValue = "notDetermined"; statusHZMessage = "尚未授权"
        case .sharingDenied: statusKeyHZValue = "denied"; statusHZMessage = "未授权或仅部分授权"
        case .sharingAuthorized: statusKeyHZValue = "authorized"; statusHZMessage = "已授权"
        @unknown default: statusKeyHZValue = "unknown"; statusHZMessage = "状态未知"
        }
        var healthKitHZValue = storeHZ.snapshotHZValue.healthKitHZValue
        healthKitHZValue.healthKitHZAuthorizationStatus = statusKeyHZValue
        await storeHZ.applyQuietlyHZ(.updateHealthKitHZState(healthKitHZValue))
    }

    func fetchHealthDataHZ() async {
        guard isAvailableHZ else { return }
        let endHZValue = Date()
        let startHZValue = endHZValue.addingTimeInterval(-36 * 3600)
        async let stepsHZValue = sumQuantityHZ(identifierHZValue: .stepCount, startHZValue: startHZValue, endHZValue: endHZValue, unitHZValue: .count())
        async let activeHZValue = sumQuantityHZ(identifierHZValue: .activeEnergyBurned, startHZValue: startHZValue, endHZValue: endHZValue, unitHZValue: .kilocalorie())
        async let basalHZValue = sumQuantityHZ(identifierHZValue: .basalEnergyBurned, startHZValue: startHZValue, endHZValue: endHZValue, unitHZValue: .kilocalorie())
        async let sleepHZValue = sleepHoursHZ(startHZValue: startHZValue, endHZValue: endHZValue)
        async let weightHZValue = latestQuantityHZ(identifierHZValue: .bodyMass, unitHZValue: .gramUnit(with: .kilo))
        async let heightHZValue = latestQuantityHZ(identifierHZValue: .height, unitHZValue: HKUnit(from: "cm"))

        let stepsResultHZValue = await stepsHZValue
        let activeResultHZValue = await activeHZValue
        let basalResultHZValue = await basalHZValue
        let sleepResultHZValue = await sleepHZValue
        let weightResultHZValue = await weightHZValue
        let heightResultHZValue = await heightHZValue

        var healthKitHZValue = storeHZ.snapshotHZValue.healthKitHZValue
        healthKitHZValue.healthKitHZLastSyncDate = endHZValue
        healthKitHZValue.healthKitHZSteps = stepsResultHZValue
        healthKitHZValue.healthKitHZActiveEnergy = activeResultHZValue
        healthKitHZValue.healthKitHZBasalEnergy = basalResultHZValue
        healthKitHZValue.healthKitHZSleepHours = sleepResultHZValue
        healthKitHZValue.healthKitHZDidUpdate = true
        await storeHZ.applyQuietlyHZ(.updateHealthKitHZState(healthKitHZValue))

        var profileHZValue = storeHZ.profileHZValue
        if let weightResultHZValue, profileHZValue.profileHZWeightKg == nil { profileHZValue.profileHZWeightKg = weightResultHZValue }
        if let heightResultHZValue, profileHZValue.profileHZHeightCm == nil { profileHZValue.profileHZHeightCm = heightResultHZValue }
        if profileHZValue.profileHZSex == .unsetHZValue, let biologicalSexHZValue = try? healthStoreHZ.biologicalSex() {
            switch biologicalSexHZValue.biologicalSex {
            case .female: profileHZValue.profileHZSex = .femaleHZValue
            case .male: profileHZValue.profileHZSex = .maleHZValue
            case .other: profileHZValue.profileHZSex = .otherHZValue
            default: break
            }
        }
        if profileHZValue.profileHZBirthDate == nil, let birthComponentsHZValue = try? healthStoreHZ.dateOfBirthComponents(),
           let birthDateHZValue = Calendar.current.date(from: birthComponentsHZValue) {
            profileHZValue.profileHZBirthDate = birthDateHZValue
        }
        await storeHZ.applyQuietlyHZ(.updateProfileHZValue(profileHZValue))
    }

    func writeHeartRateHZ(_ measurementHZValue: MeasurementHZRecord) async {
        guard isAvailableHZ else { return }
        guard let heartTypeHZValue = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }
        guard healthStoreHZ.authorizationStatus(for: heartTypeHZValue) == .sharingAuthorized else { return }
        let startHZValue = measurementHZValue.measurementHZDate.addingTimeInterval(-25)
        let endHZValue = measurementHZValue.measurementHZDate
        let quantityHZValue = HKQuantity(unit: HKUnit.count().unitDivided(by: .minute()), doubleValue: measurementHZValue.measurementHZPulse)
        let sampleHZValue = HKQuantitySample(
            type: heartTypeHZValue, quantity: quantityHZValue, start: startHZValue, end: endHZValue,
            metadata: [HKMetadataKeyHeartRateMotionContext: 1]
        )
        do {
            try await healthStoreHZ.save(sampleHZValue)
            var updatedHZValue = measurementHZValue
            updatedHZValue.measurementHZHealthKitSynced = true
            await storeHZ.applyQuietlyHZ(.updateMeasurementHZRecord(updatedHZValue))
        } catch {
            lastErrorHZ = error.localizedDescription
        }
    }

    func writeBodyMassHZ(kilogramsHZValue: Double) async {
        guard isAvailableHZ, let weightTypeHZValue = HKObjectType.quantityType(forIdentifier: .bodyMass) else { return }
        guard healthStoreHZ.authorizationStatus(for: weightTypeHZValue) == .sharingAuthorized else { return }
        let quantityHZValue = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kilogramsHZValue)
        let sampleHZValue = HKQuantitySample(type: weightTypeHZValue, quantity: quantityHZValue, start: Date(), end: Date())
        do {
            try await healthStoreHZ.save(sampleHZValue)
        } catch {
            lastErrorHZ = error.localizedDescription
        }
    }

    private func sumQuantityHZ(identifierHZValue: HKQuantityTypeIdentifier, startHZValue: Date, endHZValue: Date, unitHZValue: HKUnit) async -> Double? {
        guard let typeHZValue = HKObjectType.quantityType(forIdentifier: identifierHZValue) else { return nil }
        let predicateHZValue = HKQuery.predicateForSamples(withStart: startHZValue, end: endHZValue, options: .strictStartDate)
        return await withCheckedContinuation { continuationHZValue in
            let queryHZValue = HKStatisticsQuery(quantityType: typeHZValue, quantitySamplePredicate: predicateHZValue, options: .cumulativeSum) { _, resultHZValue, _ in
                let sumHZValue = resultHZValue?.sumQuantity()?.doubleValue(for: unitHZValue)
                continuationHZValue.resume(returning: sumHZValue)
            }
            healthStoreHZ.execute(queryHZValue)
        }
    }

    private func latestQuantityHZ(identifierHZValue: HKQuantityTypeIdentifier, unitHZValue: HKUnit) async -> Double? {
        guard let typeHZValue = HKObjectType.quantityType(forIdentifier: identifierHZValue) else { return nil }
        return await withCheckedContinuation { continuationHZValue in
            let sortHZValue = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
            let queryHZValue = HKSampleQuery(sampleType: typeHZValue, predicate: nil, limit: 1, sortDescriptors: [sortHZValue]) { _, samplesHZValue, _ in
                let valueHZValue = (samplesHZValue?.first as? HKQuantitySample)?.quantity.doubleValue(for: unitHZValue)
                continuationHZValue.resume(returning: valueHZValue)
            }
            healthStoreHZ.execute(queryHZValue)
        }
    }

    private func sleepHoursHZ(startHZValue: Date, endHZValue: Date) async -> Double? {
        guard let sleepTypeHZValue = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return nil }
        let predicateHZValue = HKQuery.predicateForSamples(withStart: startHZValue, end: endHZValue, options: .strictStartDate)
        return await withCheckedContinuation { continuationHZValue in
            let queryHZValue = HKSampleQuery(sampleType: sleepTypeHZValue, predicate: predicateHZValue, limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samplesHZValue, _ in
                let asleepValuesHZValue: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue,
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue
                ]
                let totalHZValue = (samplesHZValue as? [HKCategorySample])?
                    .filter { asleepValuesHZValue.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) } ?? 0
                continuationHZValue.resume(returning: totalHZValue > 0 ? totalHZValue / 3600 : nil)
            }
            healthStoreHZ.execute(queryHZValue)
        }
    }
}
