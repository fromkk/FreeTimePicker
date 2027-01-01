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

    let bannerUnitID: String?

    #if targetEnvironment(macCatalyst)
        init(calendarPermissionViewModel: CalendarPermissionViewModel, searchDateTypeTouchBar: SearchDateTypeTouchBar? = nil, bannerUnitID: String?) {
            self.calendarPermissionViewModel = calendarPermissionViewModel
            self.searchDateTypeTouchBar = searchDateTypeTouchBar
            self.bannerUnitID = bannerUnitID
        }
    #else
        init(calendarPermissionViewModel: CalendarPermissionViewModel, bannerUnitID: String?) {
            self.calendarPermissionViewModel = calendarPermissionViewModel
            self.bannerUnitID = bannerUnitID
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
                AdBannerView(adUnitID: bannerUnitID)
                    .frame(height: 50, alignment: .center)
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
                    calendarPermissionViewModel: .init(repository: CalendarPermissionRepositoryStub(stubbedIsGranted: false)),
                    bannerUnitID: "ca-app-pub-3940256099942544/2934735716"
                )
                ContentView(
                    calendarPermissionViewModel: .init(repository: CalendarPermissionRepositoryStub(stubbedIsGranted: true)),
                    bannerUnitID: "ca-app-pub-3940256099942544/2934735716"
                )
            }
            .environment(SearchDateTypeHandler())
        }
    }
#endif
