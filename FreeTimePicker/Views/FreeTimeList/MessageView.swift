//
//  MessageView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI

/// The text to send, below the list on narrow screens.
struct MessageBar: View {
    /// Everything that is copied and shared.
    let message: String
    let preview: FreeTimeMessagePreview

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if message.isEmpty {
                Text("Tap the times to send")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                MessagePreview(preview: preview)
                MessageActions(message: message)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.bar)
        // The bar stays on screen, so larger text would leave too little room for the list.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }
}

/// At most four lines. The number of the other free times has a line of its own, so that long text above cannot push it out.
private struct MessagePreview: View {
    let preview: FreeTimeMessagePreview

    var body: some View {
        if preview.moreCount > 0 {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    // Lines can be equal, because the user's date format can leave out the day.
                    ForEach(Array(preview.text.components(separatedBy: "\n").enumerated()), id: \.offset) { _, line in
                        // A free time never takes two lines, or fewer than three would be visible.
                        Text(line)
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(preview.text)
                .accessibilityAddTraits(.isStaticText)
                .accessibilityIdentifier("message")
                Text("and \(preview.moreCount) more")
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .accessibilityIdentifier("moreMessage")
            }
        } else {
            Text(preview.text)
                .monospacedDigit()
                .lineLimit(4)
                .accessibilityIdentifier("message")
        }
    }
}

/// The text to send, beside the list on wide screens.
struct MessagePane: View {
    let message: String

    var body: some View {
        NavigationStack {
            Group {
                if message.isEmpty {
                    ContentUnavailableView("No times selected", systemImage: "calendar.badge.clock", description: Text("Tap the times to send"))
                } else {
                    ScrollView {
                        Text(message)
                            .font(.title3)
                            .monospacedDigit()
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .accessibilityIdentifier("message")
                    }
                    .safeAreaInset(edge: .bottom) {
                        MessageActions(message: message)
                            .padding()
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(uiColor: Colors.ground))
            .navigationTitle("Text to send")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct MessageActions: View {
    let message: String
    @State private var copiedMessage: String?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var isCopied: Bool { copiedMessage == message }

    var body: some View {
        // Two buttons in a row are too narrow for the largest text sizes.
        let layout = dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
        layout {
            Button {
                UIPasteboard.general.string = message
                copiedMessage = message
            } label: {
                Label(isCopied ? "Copied" : "Copy", systemImage: isCopied ? "checkmark" : "doc.on.doc")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("copyButton")

            ShareLink(item: message) {
                Label("Share", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("shareButton")
        }
        .controlSize(.large)
        .sensoryFeedback(.success, trigger: copiedMessage) { _, new in new != nil }
    }
}
