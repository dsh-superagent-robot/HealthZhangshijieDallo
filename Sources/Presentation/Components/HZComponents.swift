// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import UIKit

struct HZBackgroundHZ: View {
    var body: some View {
        HZTheme.pageHZBackground.ignoresSafeArea()
    }
}

struct HZCardHZ<ContentHZ: View>: View {
    var paddingHZValue: CGFloat = 16
    @ViewBuilder var contentHZ: () -> ContentHZ

    var body: some View {
        contentHZ()
            .padding(paddingHZValue)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
    }
}

struct HZPrimaryButtonStyle: ButtonStyle {
    var enabledHZValue: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hzHeadline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: HZTheme.controlHeightHZ)
            .background(enabledHZValue ? HZTheme.heartHZRed : HZTheme.disabledHZButton)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.controlCornerHZ, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct HZSecondaryButtonStyle: ButtonStyle {
    var tintHZValue: Color = HZTheme.primaryHZText

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hzHeadline)
            .foregroundStyle(tintHZValue)
            .frame(maxWidth: .infinity)
            .frame(height: HZTheme.controlHeightHZ)
            .background(HZTheme.placeholderHZSurface)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.controlCornerHZ, style: .continuous))
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct HZCompactButtonStyle: ButtonStyle {
    var tintHZValue: Color = .white
    var backgroundHZValue: Color = HZTheme.heartHZRed

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.hzSubheadline.weight(.semibold))
            .foregroundStyle(tintHZValue)
            .padding(.horizontal, 16)
            .frame(height: 38)
            .background(backgroundHZValue)
            .clipShape(Capsule())
            .opacity(configuration.isPressed ? 0.82 : 1)
    }
}

struct HZSectionHeaderHZ: View {
    let titleHZValue: String
    var subtitleHZValue: String?
    var actionTitleHZValue: String?
    var actionHZValue: (() -> Void)?

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 3) {
                Text(titleHZValue)
                    .font(.hzTitle3)
                    .foregroundStyle(HZTheme.primaryHZText)
                if let subtitleHZValue {
                    Text(subtitleHZValue)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            Spacer()
            if let actionTitleHZValue, let actionHZValue {
                Button(actionTitleHZValue, action: actionHZValue)
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.accentHZRed)
            }
        }
    }
}

struct HZBadgeHZ: View {
    let textHZValue: String
    var colorHZValue: Color = HZTheme.accentHZRed
    var filledHZValue: Bool = false

    var body: some View {
        Text(textHZValue)
            .font(.hzCaption.weight(.semibold))
            .foregroundStyle(filledHZValue ? Color.white : colorHZValue)
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(filledHZValue ? colorHZValue : colorHZValue.opacity(0.12))
            .clipShape(Capsule())
    }
}

struct HZProgressRingHZ: View {
    let progressHZValue: Double
    var lineWidthHZValue: CGFloat = 10
    var tintHZValue: Color = HZTheme.ringHZFill
    var trackHZValue: Color = HZTheme.ringHZTrack

    var body: some View {
        ZStack {
            Circle()
                .stroke(trackHZValue, lineWidth: lineWidthHZValue)
            Circle()
                .trim(from: 0, to: min(max(progressHZValue, 0), 1))
                .stroke(tintHZValue, style: StrokeStyle(lineWidth: lineWidthHZValue, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.35), value: progressHZValue)
        }
    }
}

struct HZEmptyStateHZ: View {
    let symbolHZValue: String
    let titleHZValue: String
    let messageHZValue: String
    var actionTitleHZValue: String?
    var actionHZValue: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: symbolHZValue)
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(HZTheme.accentHZRed.opacity(0.8))
            Text(titleHZValue)
                .font(.hzTitle3)
                .foregroundStyle(HZTheme.primaryHZText)
                .multilineTextAlignment(.center)
            Text(messageHZValue)
                .font(.hzSubheadline)
                .foregroundStyle(HZTheme.secondaryHZText)
                .multilineTextAlignment(.center)
            if let actionTitleHZValue, let actionHZValue {
                Button(actionTitleHZValue, action: actionHZValue)
                    .buttonStyle(HZCompactButtonStyle())
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 20)
    }
}

struct HZLockedOverlayHZ: View {
    var messageHZValue: String = "高级版专属"
    var actionHZValue: () -> Void

    var body: some View {
        Button(action: actionHZValue) {
            VStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20, weight: .semibold))
                Text(messageHZValue)
                    .font(.hzCaption.weight(.semibold))
            }
            .foregroundStyle(HZTheme.primaryHZText)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("解锁高级版")
    }
}

struct HZRowHZ<ContentHZ: View>: View {
    var symbolHZValue: String?
    var titleHZValue: String
    var subtitleHZValue: String?
    var showsChevronHZValue: Bool = true
    @ViewBuilder var trailingHZ: () -> ContentHZ

    init(
        symbolHZValue: String? = nil,
        titleHZValue: String,
        subtitleHZValue: String? = nil,
        showsChevronHZValue: Bool = true,
        @ViewBuilder trailingHZ: @escaping () -> ContentHZ
    ) {
        self.symbolHZValue = symbolHZValue
        self.titleHZValue = titleHZValue
        self.subtitleHZValue = subtitleHZValue
        self.showsChevronHZValue = showsChevronHZValue
        self.trailingHZ = trailingHZ
    }

    var body: some View {
        HStack(spacing: 12) {
            if let symbolHZValue {
                Image(systemName: symbolHZValue)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(HZTheme.accentHZRed)
                    .frame(width: 28)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(titleHZValue)
                    .font(.hzBody)
                    .foregroundStyle(HZTheme.primaryHZText)
                if let subtitleHZValue {
                    Text(subtitleHZValue)
                        .font(.hzFootnote)
                        .foregroundStyle(HZTheme.secondaryHZText)
                }
            }
            Spacer(minLength: 8)
            trailingHZ()
            if showsChevronHZValue {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(HZTheme.tertiaryHZText)
            }
        }
        .padding(.vertical, 13)
        .contentShape(Rectangle())
    }
}

struct HZHeartHZ: View {
    var activeHZValue: Bool
    var sizeHZValue: CGFloat = 110

    var body: some View {
        Image(systemName: activeHZValue ? "heart.fill" : "heart")
            .font(.system(size: sizeHZValue, weight: .regular))
            .foregroundStyle(activeHZValue ? HZTheme.heartHZRed : HZTheme.secondaryHZText.opacity(0.5))
            .scaleEffect(activeHZValue ? 1.06 : 1)
            .animation(activeHZValue ? .easeInOut(duration: 0.55).repeatForever(autoreverses: true) : .default, value: activeHZValue)
    }
}

struct HZToggleRowHZ: View {
    let titleHZValue: String
    @Binding var isOnHZValue: Bool
    var symbolHZValue: String?

    var body: some View {
        HStack(spacing: 12) {
            if let symbolHZValue {
                Image(systemName: symbolHZValue)
                    .font(.system(size: 18))
                    .foregroundStyle(HZTheme.accentHZRed)
                    .frame(width: 26)
            }
            Text(titleHZValue)
                .font(.hzBody)
                .foregroundStyle(HZTheme.primaryHZText)
            Spacer()
            Toggle("", isOn: $isOnHZValue)
                .labelsHidden()
                .tint(HZTheme.accentHZRed)
        }
        .padding(.vertical, 8)
    }
}

struct HZMetricValueHZ: View {
    let valueHZValue: String
    let unitHZValue: String
    var sizeHZValue: CGFloat = 28

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(valueHZValue)
                .font(.system(size: sizeHZValue, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(HZTheme.primaryHZText)
            if !unitHZValue.isEmpty {
                Text(unitHZValue)
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
    }
}

struct HZShareSheetHZ: UIViewControllerRepresentable {
    typealias UIViewControllerType = UIActivityViewController

    let itemsHZValue: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: itemsHZValue, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct HZCardDividerHZ: View {
    var body: some View {
        Rectangle()
            .fill(HZTheme.secondaryHZSurface.opacity(0.5))
            .frame(height: 1)
    }
}

enum HZFormatHZ {
    static func shortDateHZ(_ dateHZValue: Date) -> String {
        let formatterHZValue = DateFormatter()
        formatterHZValue.locale = Locale(identifier: "zh_CN")
        formatterHZValue.dateFormat = "M月d日"
        return formatterHZValue.string(from: dateHZValue)
    }

    static func dateTimeHZ(_ dateHZValue: Date) -> String {
        let formatterHZValue = DateFormatter()
        formatterHZValue.locale = Locale(identifier: "zh_CN")
        formatterHZValue.dateFormat = "M月d日 HH:mm"
        return formatterHZValue.string(from: dateHZValue)
    }

    static func timeHZ(_ dateHZValue: Date) -> String {
        let formatterHZValue = DateFormatter()
        formatterHZValue.locale = Locale(identifier: "zh_CN")
        formatterHZValue.dateFormat = "HH:mm"
        return formatterHZValue.string(from: dateHZValue)
    }

    static func weekdayHZ(_ dateHZValue: Date) -> String {
        let formatterHZValue = DateFormatter()
        formatterHZValue.locale = Locale(identifier: "zh_CN")
        formatterHZValue.dateFormat = "EEEE"
        return formatterHZValue.string(from: dateHZValue)
    }

    static func fullDateHZ(_ dateHZValue: Date) -> String {
        let formatterHZValue = DateFormatter()
        formatterHZValue.locale = Locale(identifier: "zh_CN")
        formatterHZValue.dateFormat = "yyyy年M月d日"
        return formatterHZValue.string(from: dateHZValue)
    }

    static func priceHZ(centsHZValue: Int?, currencyHZValue: String?) -> String {
        guard let centsHZValue else { return "——" }
        let amountHZValue = Double(centsHZValue) / 100
        if let currencyHZValue, !currencyHZValue.isEmpty {
            let formatterHZValue = NumberFormatter()
            formatterHZValue.numberStyle = .currency
            formatterHZValue.currencyCode = currencyHZValue
            return formatterHZValue.string(from: NSNumber(value: amountHZValue)) ?? String(format: "%.2f", amountHZValue)
        }
        return String(format: "¥%.2f", amountHZValue)
    }
}
