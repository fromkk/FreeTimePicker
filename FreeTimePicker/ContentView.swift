//
//  ContentView.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Core
import EventKit
import SwiftUI

struct ContentView: View {
    let calendarPermissionViewModel: CalendarPermissionViewModel
    @Environment(SearchDateTypeHandler.self) private var searchDateTypeHandler
    #if targetEnvironment(macCatalyst)
        var searchDateTypeTouchBar: SearchDateTypeTouchBar?
    #endif

    @State private var searchViewModel = SearchViewModel(eventRepository: EventRepository())

    #if targetEnvironment(macCatalyst)
        init(calendarPermissionViewModel: CalendarPermissionViewModel, searchDateTypeTouchBar: SearchDateTypeTouchBar? = nil) {
            self.calendarPermissionViewModel = calendarPermissionViewModel
            self.searchDateTypeTouchBar = searchDateTypeTouchBar
        }
    #else
        init(calendarPermissionViewModel: CalendarPermissionViewModel) {
            self.calendarPermissionViewModel = calendarPermissionViewModel
        }
    #endif

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                if self.calendarPermissionViewModel.isGranted {
                    SearchView(viewModel: self.searchViewModel)
                        .navigationBarTitle("Search free time")
                } else {
                    NoPermissionView()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            self.calendarPermissionViewModel.request()
            self.searchDateTypeHandler.searchViewModel = self.searchViewModel
            #if targetEnvironment(macCatalyst)
                self.searchDateTypeTouchBar?.searchViewModel = self.searchViewModel
            #endif
        }
    }
}

#if DEBUG
    struct ContentView_Previews: PreviewProvider {
        static var previews: some View {
            Group {
                ContentView(
                    calendarPermissionViewModel: .init(repository: CalendarPermissionRepositoryStub(stubbedIsGranted: false))
                )
                ContentView(
                    calendarPermissionViewModel: .init(repository: CalendarPermissionRepositoryStub(stubbedIsGranted: true))
                )
            }
            .environment(SearchDateTypeHandler())
        }
    }
#endif
