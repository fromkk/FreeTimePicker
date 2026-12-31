//
//  CalendarPermissionViewModel.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import Combine
import EventKit
import Foundation

public protocol CalendarPermissionRepositoryProtocol {
    func request(_ callback: @escaping (Bool) -> Void)
}

public final class CalendarPermissionRepository: CalendarPermissionRepositoryProtocol {
    public init() {}

    public func request(_ callback: @escaping (Bool) -> Void) {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .authorized: // Same value as .fullAccess on iOS 17 or later.
            callback(true)
        case .denied, .restricted:
            callback(false)
        default: // Not determined, or write-only access that can be upgraded to full access.
            requestFullAccess(callback)
        }
    }

    private func requestFullAccess(_ callback: @escaping (Bool) -> Void) {
        let store = EKEventStore()
        let completion: (Bool, Error?) -> Void = { isGranted, _ in
            DispatchQueue.main.async {
                callback(isGranted)
            }
        }
        if #available(iOS 17.0, macCatalyst 17.0, *) {
            store.requestFullAccessToEvents(completion: completion)
        } else {
            store.requestAccess(to: .event, completion: completion)
        }
    }
}

#if DEBUG
    public final class CalendarPermissionRepositoryStub: CalendarPermissionRepositoryProtocol {
        public var stubbedIsGranted: Bool
        public init(stubbedIsGranted: Bool) {
            self.stubbedIsGranted = stubbedIsGranted
        }

        public func request(_ callback: @escaping (Bool) -> Void) {
            callback(stubbedIsGranted)
        }
    }
#endif

public final class CalendarPermissionViewModel: ObservableObject {
    private let repository: CalendarPermissionRepositoryProtocol
    public init(repository: CalendarPermissionRepositoryProtocol) {
        self.repository = repository
    }

    @Published public var isGranted: Bool = false

    public func request() {
        repository.request { [weak self] isGranted in
            self?.isGranted = isGranted
        }
    }
}
