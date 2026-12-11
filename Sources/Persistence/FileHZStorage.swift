// Architecture: FunctionalCoreShell
// Layer: Data

import Foundation

struct DiskHZEnvelope: Codable, Sendable {
    let schemaHZVersion: Int
    let currentHZSnapshot: RecordsHZSnapshot

    enum CodingKeys: String, CodingKey {
        case schemaHZVersion = "schemaVersion"
        case currentHZSnapshot = "snapshot"
    }
}

actor FileHZStorage: RecordsHZRepository {
    private let fileHZURL: URL
    private let decoderHZValue: JSONDecoder
    private let encoderHZValue: JSONEncoder
    private var cachedHZValue: RecordsHZSnapshot?
    private var cachedHZModificationDate: Date?

    init(fileHZURL: URL) {
        self.fileHZURL = fileHZURL
        let decoderHZValue = JSONDecoder()
        decoderHZValue.dateDecodingStrategy = .iso8601
        self.decoderHZValue = decoderHZValue
        let encoderHZValue = JSONEncoder()
        encoderHZValue.dateEncodingStrategy = .iso8601
        encoderHZValue.outputFormatting = [.sortedKeys]
        self.encoderHZValue = encoderHZValue
    }

    func loadHZSnapshot() throws -> RecordsHZSnapshot {
        if let cachedHZValue, let cachedHZModificationDate,
           let diskDateHZValue = modificationDateHZ(),
           diskDateHZValue == cachedHZModificationDate {
            return cachedHZValue
        }
        guard FileManager.default.fileExists(atPath: fileHZURL.path) else {
            let emptyHZValue = RecordsHZSnapshot.emptyHZValue()
            cachedHZValue = emptyHZValue
            cachedHZModificationDate = nil
            return emptyHZValue
        }
        do {
            let dataHZValue = try Data(contentsOf: fileHZURL)
            let envelopeHZValue = try decoderHZValue.decode(DiskHZEnvelope.self, from: dataHZValue)
            guard envelopeHZValue.schemaHZVersion == 1 else { throw AppHZError.corruptHZData }
            try EditHZRules.validateHZSnapshot(envelopeHZValue.currentHZSnapshot)
            cachedHZValue = envelopeHZValue.currentHZSnapshot
            cachedHZModificationDate = modificationDateHZ()
            return envelopeHZValue.currentHZSnapshot
        } catch let errorHZValue as AppHZError {
            throw errorHZValue
        } catch {
            throw AppHZError.corruptHZData
        }
    }

    func commitHZChange(_ candidateHZValue: RecordsHZSnapshot, expectedHZRevision: Int) throws -> RecordsHZSnapshot {
        let savedHZValue = try loadHZSnapshot()
        guard savedHZValue.recordHZRevision == expectedHZRevision,
              candidateHZValue.recordHZRevision == expectedHZRevision,
              expectedHZRevision < Int.max else {
            throw AppHZError.conflictHZValue
        }
        try EditHZRules.validateHZSnapshot(candidateHZValue)
        var nextHZValue = candidateHZValue
        nextHZValue.recordHZRevision += 1
        let payloadHZValue = try encoderHZValue.encode(DiskHZEnvelope(schemaHZVersion: 1, currentHZSnapshot: nextHZValue))
        do {
            try FileManager.default.createDirectory(at: fileHZURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try payloadHZValue.write(to: fileHZURL, options: .atomic)
        } catch {
            throw AppHZError.storageHZFailure(error.localizedDescription)
        }
        cachedHZValue = nextHZValue
        cachedHZModificationDate = modificationDateHZ()
        NotificationCenter.default.post(name: .recordsHZDidChange, object: nil)
        return nextHZValue
    }

    private func modificationDateHZ() -> Date? {
        guard let attributesHZValue = try? FileManager.default.attributesOfItem(atPath: fileHZURL.path) else { return nil }
        return attributesHZValue[.modificationDate] as? Date
    }
}

extension Notification.Name {
    static let recordsHZDidChange = Notification.Name("recordsHZDidChange")
}
