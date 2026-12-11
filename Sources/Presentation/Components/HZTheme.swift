// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI
import UIKit

enum HZTheme {
    static func colorHZ(
        _ nameHZValue: String,
        lightHZValue: (Double, Double, Double),
        darkHZValue: (Double, Double, Double)
    ) -> Color {
        if let uiColorHZValue = UIColor(named: nameHZValue, in: .main, compatibleWith: nil) {
            return Color(uiColorHZValue)
        }
        let dynamicHZValue = UIColor { traitsHZValue in
            let componentsHZValue = traitsHZValue.userInterfaceStyle == .dark ? darkHZValue : lightHZValue
            return UIColor(red: componentsHZValue.0, green: componentsHZValue.1, blue: componentsHZValue.2, alpha: 1)
        }
        return Color(dynamicHZValue)
    }

    static let pageHZBackground = colorHZ("PageBackground", lightHZValue: (0.969, 0.973, 0.988), darkHZValue: (0.098, 0.098, 0.098))
    static let cardHZBackground = colorHZ("CardBackground", lightHZValue: (1, 1, 1), darkHZValue: (0.165, 0.165, 0.165))
    static let secondaryHZSurface = colorHZ("SecondarySurface", lightHZValue: (0.875, 0.890, 0.925), darkHZValue: (0.345, 0.345, 0.345))
    static let placeholderHZSurface = colorHZ("PlaceholderSurface", lightHZValue: (0.941, 0.953, 0.976), darkHZValue: (0.224, 0.224, 0.224))
    static let primaryHZText = colorHZ("PrimaryText", lightHZValue: (0.149, 0.173, 0.322), darkHZValue: (1, 1, 1))
    static let secondaryHZText = colorHZ("SecondaryText", lightHZValue: (0.400, 0.494, 0.663), darkHZValue: (0.616, 0.616, 0.616))
    static let tertiaryHZText = colorHZ("TertiaryText", lightHZValue: (0.608, 0.686, 0.827), darkHZValue: (0.439, 0.439, 0.439))
    static let accentHZBlue = colorHZ("AccentBlue", lightHZValue: (0.451, 0.706, 0.976), darkHZValue: (0.451, 0.706, 0.976))
    static let accentHZRed = colorHZ("AccentRed", lightHZValue: (0.996, 0.471, 0.502), darkHZValue: (0.996, 0.471, 0.502))
    static let accentHZGreen = colorHZ("AccentGreen", lightHZValue: (0.631, 0.773, 0.486), darkHZValue: (0.631, 0.773, 0.486))
    static let accentHZOrange = colorHZ("AccentOrange", lightHZValue: (0.961, 0.678, 0.322), darkHZValue: (0.961, 0.678, 0.322))
    static let heartHZRed = colorHZ("HeartRed", lightHZValue: (0.965, 0.243, 0.349), darkHZValue: (0.929, 0.188, 0.318))
    static let bodyHZText = colorHZ("BodyText", lightHZValue: (0.227, 0.204, 0.204), darkHZValue: (1, 1, 1))
    static let disabledHZButton = colorHZ("DisabledButton", lightHZValue: (0.804, 0.796, 0.796), darkHZValue: (0.5, 0.5, 0.5))
    static let ringHZFill = colorHZ("RingFill", lightHZValue: (0.667, 0.827, 0.498), darkHZValue: (0.667, 0.827, 0.498))
    static let ringHZTrack = colorHZ("RingTrack", lightHZValue: (0.910, 0.910, 0.910), darkHZValue: (0.32, 0.32, 0.32))
    static let localSecondaryHZText = colorHZ("LocalSecondaryText", lightHZValue: (0.541, 0.541, 0.553), darkHZValue: (0.7, 0.7, 0.7))
    static let inputHZLabel = colorHZ("InputLabel", lightHZValue: (0.329, 0.324, 0.478), darkHZValue: (0.7, 0.7, 0.8))
    static let popupHZBackground = colorHZ("PopupBackground", lightHZValue: (0.949, 0.949, 0.949), darkHZValue: (0.165, 0.165, 0.165))
    static let popupHZCell = colorHZ("PopupCell", lightHZValue: (1, 1, 1), darkHZValue: (0.243, 0.239, 0.239))
    static let tabBarHZBackground = colorHZ("TabBarBackground", lightHZValue: (1, 1, 1), darkHZValue: (0.165, 0.165, 0.165))
    static let habitHZSelected = colorHZ("HabitSelected", lightHZValue: (0.973, 0.890, 0.902), darkHZValue: (0.35, 0.25, 0.28))
    static let habitHZUnselected = colorHZ("HabitUnselected", lightHZValue: (0.976, 0.976, 0.976), darkHZValue: (0.24, 0.24, 0.24))
    static let backgroundHZBlue = colorHZ("BackgroundBlue", lightHZValue: (0.537, 0.741, 0.961), darkHZValue: (0.537, 0.741, 0.961))
    static let backgroundHZCyan = colorHZ("BackgroundCyan", lightHZValue: (0.408, 0.831, 0.882), darkHZValue: (0.408, 0.831, 0.882))
    static let widgetHZBackground = colorHZ("WidgetBackground", lightHZValue: (0.949, 0.945, 0.965), darkHZValue: (0.098, 0.098, 0.098))
    static let dashedHZLine = colorHZ("DashedLine", lightHZValue: (0.8, 0.82, 0.87), darkHZValue: (0.35, 0.35, 0.35))

    static let cardCornerHZ: CGFloat = 16
    static let smallCornerHZ: CGFloat = 12
    static let controlCornerHZ: CGFloat = 14
    static let controlHeightHZ: CGFloat = 54

    static func habitColorHZ(_ colorHZValue: HabitColorHZ) -> Color {
        switch colorHZValue {
        case .blueHZColor: Color(red: 0.451, green: 0.706, blue: 0.976)
        case .orangeHZColor: Color(red: 0.961, green: 0.678, blue: 0.322)
        case .greenHZColor: Color(red: 0.631, green: 0.773, blue: 0.486)
        case .redHZColor: Color(red: 0.996, green: 0.471, blue: 0.502)
        case .pinkHZColor: Color(red: 0.973, green: 0.549, blue: 0.749)
        }
    }
}

extension Font {
    static let hzLargeTitle = Font.system(.largeTitle, design: .rounded).weight(.bold)
    static let hzTitle = Font.system(.title, design: .rounded).weight(.bold)
    static let hzTitle2 = Font.system(.title2, design: .rounded).weight(.semibold)
    static let hzTitle3 = Font.system(.title3, design: .rounded).weight(.semibold)
    static let hzHeadline = Font.system(.headline, design: .rounded)
    static let hzBody = Font.system(.body, design: .rounded)
    static let hzCallout = Font.system(.callout, design: .rounded)
    static let hzSubheadline = Font.system(.subheadline, design: .rounded)
    static let hzFootnote = Font.system(.footnote, design: .rounded)
    static let hzCaption = Font.system(.caption, design: .rounded)
    static let hzCaption2 = Font.system(.caption2, design: .rounded)
    static let hzNumber = Font.system(.title, design: .rounded).weight(.bold).monospacedDigit()
}

extension View {
    func hzCardStyleHZ(paddingHZValue: CGFloat = 16) -> some View {
        self
            .padding(paddingHZValue)
            .background(HZTheme.cardHZBackground)
            .clipShape(RoundedRectangle(cornerRadius: HZTheme.cardCornerHZ, style: .continuous))
    }

    func hzPageBackgroundHZ() -> some View {
        self.background(HZTheme.pageHZBackground.ignoresSafeArea())
    }

    func hzHideSystemNavigationHZ() -> some View {
        self.toolbar(.hidden, for: .navigationBar)
    }
}
