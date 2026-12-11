// Architecture: FunctionalCoreShell
// Layer: Domain

import Foundation

protocol RecordsHZRepository: Sendable {
    func loadHZSnapshot() async throws -> RecordsHZSnapshot
    func commitHZChange(_ candidateHZValue: RecordsHZSnapshot, expectedHZRevision: Int) async throws -> RecordsHZSnapshot
}
