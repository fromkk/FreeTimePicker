//
//  RootView.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2026/12/31.
//  Copyright © 2026 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UI
import WidgetKit

struct RootView: View {
    let calendarPermissionViewModel: CalendarPermissionViewModel
    @Environment(SearchDateTypeHandler.self) private var searchDateTypeHandler
    @State private var model = FreeTimeListModel()

    var body: some View {
        content
            .tint(Color(uiColor: Colors.accent))
            .onChange(of: searchDateTypeHandler.searchDateType, initial: true) {
                guard let searchDateType = searchDateTypeHandler.take() else { return }
                model.open(searchDateType)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                calendarPermissionViewModel.refresh()
                model.reload()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
                // The conditions, the access or the calendar can have changed while the app was open.
                WidgetCenter.shared.reloadAllTimelines()
            }
            .onChange(of: calendarPermissionViewModel.access) {
                model.reload()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch calendarPermissionViewModel.access {
        case .granted:
            FreeTimeHomeView(model: model)
        case .notRequested, .denied:
            OnboardingView(isDenied: calendarPermissionViewModel.access == .denied) {
                calendarPermissionViewModel.request()
            }
        }
    }
}

/// One column on narrow screens. On wide screens the text to send stays beside the list,
/// and the system places the two on either side of the fold when a foldable iPhone is partly open.
struct FreeTimeHomeView: View {
    let model: FreeTimeListModel
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        if horizontalSizeClass == .regular {
            if #available(iOS 27.1, *) {
                ArrangementView {
                    FreeTimeListView(model: model)
                } secondary: {
                    MessagePane(message: model.message)
                }
                .arrangementViewStyle(.split)
                .background(Color(uiColor: Colors.ground), ignoresSafeAreaEdges: .all)
            } else {
                HStack(spacing: 0) {
                    FreeTimeListView(model: model)
                    Divider()
                    MessagePane(message: model.message)
                }
            }
        } else {
            FreeTimeListView(model: model, showsMessageBar: true)
        }
    }
}
