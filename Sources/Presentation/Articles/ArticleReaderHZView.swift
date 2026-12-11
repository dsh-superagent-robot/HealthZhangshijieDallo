// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct ArticleReaderHZView: View {
    @Environment(\.dismiss) private var dismissHZValue
    let articleIDHZValue: String

    @State private var pageIndexHZValue = 0
    @State private var segmentProgressHZValue: Double = 0
    @State private var isPausedHZValue = false
    @State private var showSafariHZValue = false
    @State private var didAppearHZValue = false

    private let timerHZ = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private var articleHZValue: ArticleHZContent? {
        ContentHZRepository.articlesHZ.first { $0.articleHZID == articleIDHZValue }
    }

    var body: some View {
        GeometryReader { proxyHZValue in
            ZStack {
                backgroundHZ
                VStack(spacing: 0) {
                    topBarHZ
                    ScrollView(showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 18) {
                            if pageIndexHZValue == 0, let articleHZValue {
                                Text(articleHZValue.articleHZTitle)
                                    .font(.system(size: 30, weight: .bold, design: .rounded))
                                    .foregroundStyle(.white)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.top, 6)
                            }
                            illustrationHZ
                            if let pageHZValue = currentPageHZ {
                                Text(pageHZValue.articlePageHZText)
                                    .font(.system(size: 20, weight: .medium, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.94))
                                    .lineSpacing(6)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if let articleHZValue {
                                Button {
                                    isPausedHZValue = true
                                    showSafariHZValue = true
                                } label: {
                                    Text("前往来源")
                                        .font(.hzFootnote.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 9)
                                        .background(.white.opacity(0.2))
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("articleSourceButton")
                            }
                            Spacer(minLength: 22)
                        }
                        .padding(.horizontal, 22)
                        .padding(.top, 12)
                        .padding(.bottom, 20)
                    }
                    progressSegmentsHZ
                        .padding(.horizontal, 22)
                        .padding(.bottom, 12)
                    Text("点按左/右半屏翻页 · 长按暂停")
                        .font(.hzCaption2)
                        .foregroundStyle(.white.opacity(0.52))
                        .padding(.bottom, 14)
                }
            }
            .contentShape(Rectangle())
            .simultaneousGesture(
                SpatialTapGesture()
                    .onEnded { valueHZValue in
                        if valueHZValue.location.x <= proxyHZValue.size.width * 0.5 {
                            turnPageHZ(-1)
                        } else {
                            turnPageHZ(1)
                        }
                    }
            )
            .onLongPressGesture(minimumDuration: 0.2, pressing: { pressingHZValue in
                isPausedHZValue = pressingHZValue
            }, perform: {})
        }
        .background(Color.black.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onReceive(timerHZ) { _ in
            guard !isPausedHZValue, let articleHZValue else { return }
            segmentProgressHZValue += 0.05 / 6.0
            if segmentProgressHZValue >= 1 {
                if pageIndexHZValue < articleHZValue.articleHZPages.count - 1 {
                    pageIndexHZValue += 1
                    segmentProgressHZValue = 0
                } else {
                    segmentProgressHZValue = 1
                    dismissHZValue()
                }
            }
        }
        .onAppear {
            guard !didAppearHZValue else { return }
            didAppearHZValue = true
            isPausedHZValue = false
        }
        .sheet(isPresented: $showSafariHZValue, onDismiss: {
            isPausedHZValue = false
        }) {
            if let articleHZValue, let urlHZValue = URL(string: articleHZValue.articleHZLink) {
                SafariViewHZ(urlHZValue: urlHZValue).ignoresSafeArea()
            }
        }
        .accessibilityIdentifier("articleReaderScreen")
    }

    private var currentPageHZ: ArticlePageHZContent? {
        guard let articleHZValue, articleHZValue.articleHZPages.indices.contains(pageIndexHZValue) else { return nil }
        return articleHZValue.articleHZPages[pageIndexHZValue]
    }

    private var topBarHZ: some View {
        HStack {
            Button {
                dismissHZValue()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(.white.opacity(0.16))
                    .clipShape(Circle())
            }
            .accessibilityIdentifier("closeArticle")
            Spacer()
            Text(pageIndexHZValue == 0 ? "健康文章" : "\(pageIndexHZValue + 1) / \(articleHZValue?.articleHZPages.count ?? 4)")
                .font(.hzCaption.weight(.semibold))
                .foregroundStyle(.white.opacity(0.72))
            Spacer()
            Color.clear.frame(width: 36, height: 36)
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var backgroundHZ: some View {
        let indexHZValue = ContentHZRepository.articlesHZ.firstIndex { $0.articleHZID == articleIDHZValue } ?? 0
        let palettesHZ: [(Color, Color)] = [
            (Color(red: 0.09, green: 0.23, blue: 0.34), Color(red: 0.25, green: 0.13, blue: 0.20)),
            (Color(red: 0.20, green: 0.12, blue: 0.32), Color(red: 0.34, green: 0.15, blue: 0.22)),
            (Color(red: 0.10, green: 0.26, blue: 0.24), Color(red: 0.13, green: 0.16, blue: 0.32)),
            (Color(red: 0.24, green: 0.16, blue: 0.10), Color(red: 0.12, green: 0.18, blue: 0.30))
        ]
        let paletteHZValue = palettesHZ[min(indexHZValue, palettesHZ.count - 1)]
        return LinearGradient(
            colors: [paletteHZValue.0, paletteHZValue.1, .black],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }

    @ViewBuilder
    private var illustrationHZ: some View {
        if let articleHZValue {
            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.17), .white.opacity(0.05)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 220)
                Image(systemName: articleHZValue.articleHZSymbol)
                    .font(.system(size: 82, weight: .light))
                    .foregroundStyle(.white.opacity(0.9))
                    .symbolRenderingMode(.hierarchical)
            }
            .overlay(alignment: .bottomLeading) {
                Text("\(pageIndexHZValue + 1) / \(articleHZValue.articleHZPages.count) 页")
                    .font(.hzCaption2)
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(12)
            }
        }
    }

    private var progressSegmentsHZ: some View {
        HStack(spacing: 5) {
            ForEach(0..<(articleHZValue?.articleHZPages.count ?? 4), id: \.self) { indexHZValue in
                GeometryReader { geometryHZValue in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.22))
                        Capsule()
                            .fill(.white)
                            .frame(width: geometryHZValue.size.width * segmentFractionHZ(indexHZValue))
                    }
                }
                .frame(height: 3)
            }
        }
    }

    private func segmentFractionHZ(_ indexHZValue: Int) -> Double {
        if indexHZValue < pageIndexHZValue { return 1 }
        if indexHZValue > pageIndexHZValue { return 0 }
        return min(max(segmentProgressHZValue, 0), 1)
    }

    private func turnPageHZ(_ offsetHZValue: Int) {
        guard let articleHZValue else { return }
        if offsetHZValue > 0, pageIndexHZValue >= articleHZValue.articleHZPages.count - 1 {
            dismissHZValue()
            return
        }
        let nextIndexHZValue = min(max(pageIndexHZValue + offsetHZValue, 0), articleHZValue.articleHZPages.count - 1)
        guard nextIndexHZValue != pageIndexHZValue else { return }
        withAnimation(.easeInOut(duration: 0.3)) {
            pageIndexHZValue = nextIndexHZValue
            segmentProgressHZValue = 0
        }
    }
}
