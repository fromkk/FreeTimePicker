//
//  MessageView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import SwiftUI
import UI

/// The text to send, below the list on narrow screens.
struct MessageBar: View {
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if message.isEmpty {
                Text("Tap the times to send")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text(message)
                    .monospacedDigit()
                    .lineLimit(4)
                    .accessibilityIdentifier("message")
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
