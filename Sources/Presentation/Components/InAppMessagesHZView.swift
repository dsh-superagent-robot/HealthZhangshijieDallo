// Architecture: FunctionalCoreShell
// Layer: Presentation

import SwiftUI

struct InAppMessagesHZView: View {
    @EnvironmentObject private var storeHZValue: AppHZStore
    @Environment(\.dismiss) private var dismissHZValue

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if storeHZValue.snapshotHZValue.inAppMessageHZRecords.isEmpty {
                        HZCardHZ {
                            HZEmptyStateHZ(
                                symbolHZValue: "envelope.open",
                                titleHZValue: "没有新消息",
                                messageHZValue: "健康提醒、成就与更新会显示在这里。"
                            )
                        }
                    } else {
                        ForEach(storeHZValue.snapshotHZValue.inAppMessageHZRecords.sorted { $0.messageHZDate > $1.messageHZDate }) { messageHZValue in
                            HZCardHZ {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(messageHZValue.messageHZTitle)
                                            .font(.hzHeadline)
                                            .foregroundStyle(HZTheme.primaryHZText)
                                        Spacer()
                                        if !messageHZValue.messageHZIsRead {
                                            Circle().fill(HZTheme.heartHZRed).frame(width: 8, height: 8)
                                        }
                                    }
                                    Text(messageHZValue.messageHZBody)
                                        .font(.hzSubheadline)
                                        .foregroundStyle(HZTheme.secondaryHZText)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(HZFormatHZ.dateTimeHZ(messageHZValue.messageHZDate))
                                        .font(.hzCaption2)
                                        .foregroundStyle(HZTheme.tertiaryHZText)
                                }
                            }
                            .onTapGesture {
                                var updatedHZValue = messageHZValue
                                updatedHZValue.messageHZIsRead = true
                                Task { await storeHZValue.applyQuietlyHZ(.saveInAppMessageHZRecord(updatedHZValue)) }
                            }
                        }
                    }
                }
                .padding(18)
            }
            .background(HZTheme.pageHZBackground.ignoresSafeArea())
            .navigationTitle("消息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismissHZValue() }
                }
            }
        }
    }
}

struct InAppBannerHZ: View {
    let messageHZValue: InAppMessageHZRecord
    let onCloseHZValue: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 17))
                .foregroundStyle(HZTheme.accentHZRed)
            VStack(alignment: .leading, spacing: 2) {
                Text(messageHZValue.messageHZTitle)
                    .font(.hzSubheadline.weight(.semibold))
                    .foregroundStyle(HZTheme.primaryHZText)
                Text(messageHZValue.messageHZBody)
                    .font(.hzFootnote)
                    .foregroundStyle(HZTheme.secondaryHZText)
                    .lineLimit(2)
            }
            Spacer()
            Button {
                onCloseHZValue()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(HZTheme.secondaryHZText)
            }
        }
        .padding(13)
        .background(HZTheme.cardHZBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 10, y: 4)
        .padding(.horizontal, 16)
    }
}
