//
//  SceneDelegate.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Core
import SwiftUI
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private let searchDateTypeHandler = SearchDateTypeHandler()
    /// A period to open as soon as a scene becomes active.
    private static var pendingSearchDateType: SearchDateType?
    #if targetEnvironment(macCatalyst)
        private let searchViewModelTouchBar = SearchDateTypeTouchBar()
    #endif

    func scene(_ scene: UIScene, willConnectTo _: UISceneSession, options: UIScene.ConnectionOptions) {
        // Use a UIHostingController as window root view controller.
        if let windowScene = scene as? UIWindowScene {
            #if targetEnvironment(macCatalyst)
                let bannerUnitID = Bundle.main.infoDictionary?["GADBannerUnitIdentifier"] as? String
                let contentView = ContentView(
                    calendarPermissionViewModel: .init(repository: CalendarPermissionRepository()),
                    searchDateTypeTouchBar: searchViewModelTouchBar,
                    bannerUnitID: bannerUnitID
                )
                .environment(searchDateTypeHandler)
                windowScene.touchBar = searchViewModelTouchBar.makeTouchBar()
            #else
                let contentView = RootView(calendarPermissionViewModel: .init(repository: CalendarPermissionRepository()))
                    .environment(searchDateTypeHandler)
            #endif

            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = UIHostingController(rootView: contentView)
            self.window = window
            window.makeKeyAndVisible()
        }

        if let urlContext = options.urlContexts.first {
            handle(urlContext.url)
        }
    }

    func sceneDidDisconnect(_: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not neccessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_: UIScene) {
        guard let searchDateType = Self.pendingSearchDateType else { return }
        Self.pendingSearchDateType = nil
        searchDateTypeHandler.open(searchDateType)
    }

    /// Opens the period in the window that the user is looking at. While the app is launching there is none yet.
    static func open(_ searchDateType: SearchDateType) {
        let activeScene = UIApplication.shared.connectedScenes.first { $0.activationState == .foregroundActive }
        if let sceneDelegate = activeScene?.delegate as? SceneDelegate {
            sceneDelegate.searchDateTypeHandler.open(searchDateType)
        } else {
            pendingSearchDateType = searchDateType
        }
    }

    func sceneWillResignActive(_: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }

    func scene(_: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let urlContext = URLContexts.first else { return }
        let url = urlContext.url
        handle(url)
    }

    private func handle(_ url: URL) {
        guard let urlType = URLHandler.handle(url) else { return }
        switch urlType {
        case let .searchDateType(searchDateType):
            searchDateTypeHandler.open(searchDateType)
        }
    }
}
