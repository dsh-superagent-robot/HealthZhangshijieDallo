// Architecture: FunctionalCoreShell
// Layer: EffectPlans

import Foundation

enum FunctionalHZCore {
    static func planHZValue(_ commandHZValue: RecordsHZChange, fromHZSource viewHZState: RecordsHZSnapshot) throws -> SaveHZEffect {
        .commitHZChange(
            candidateHZValue: try EditHZRules.applyHZChange(commandHZValue, to: viewHZState),
            expectedHZRevision: viewHZState.recordHZRevision
        )
    }
}
