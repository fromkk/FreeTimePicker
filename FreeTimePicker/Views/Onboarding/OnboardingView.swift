//
//  OnboardingView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import SwiftUI
import UI

/// Explains why the app reads the calendar before the system asks for access.
struct OnboardingView: View {
    let isDenied: Bool
    let request: () -> Void
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        content
            .background(Color(uiColor: Colors.ground), ignoresSafeAreaEdges: .all)
    }

    @ViewBuilder
    private var content: some View {
        if #available(iOS 27.1, *), horizontalSizeClass == .regular {
            // Keeps the text and the button away from the fold.
            ArrangementView {
                OnboardingDescription()
            } secondary: {
                OnboardingAction(isDenied: isDenied, request: request)
                    .frame(maxHeight: .infinity)
            }
            .arrangementViewStyle(.split)
        } else {
            OnboardingDescription()
                .safeAreaInset(edge: .bottom) {
                    OnboardingAction(isDenied: isDenied, request: request)
                }
        }
    }
}

private struct OnboardingDescription: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Image("launch_icon")
                    .accessibilityHidden(true)
                Text("Onboarding title")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                Text("Onboarding description")
            }
            .frame(maxWidth: 480, alignment: .leading)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
    }
}

private struct OnboardingAction: View {
    let isDenied: Bool
    let request: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 12) {
            Button {
                if isDenied {
                    openURL(URL(string: UIApplication.openSettingsURLString)!)
                } else {
                    request()
                }
            } label: {
                Text(isDenied ? "Go to Settings" : "Use calendar")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .accessibilityIdentifier("permissionButton")
            Text(isDenied ? "No permissions" : "Permission hint")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: 480)
        .padding(24)
    }
}
