//
//  CalendarPermissionViewModel.swift
//  TimePicker
//
//  Created by Kazuya Ueoka on 2020/02/06.
//  Copyright © 2020 fromKK. All rights reserved.
//

import EventKit
import Foundation
import Observation

public enum CalendarAccess {
    case granted
    /// The user can still be asked.
    case notRequested
    case denied
}

public protocol CalendarPermissionRepositoryProtocol {
    var access: CalendarAccess { get }
    func request(_ callback: @escaping (Bool) -> Void)
}

public final class CalendarPermissionRepository: CalendarPermissionRepositoryProtocol {
    public init() {}

    public var access: CalendarAccess {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return .granted
        case .denied, .restricted:
            return .denied
        default: // Not determined, or write-only access that can be upgraded to full access.
            return .notRequested
        }
    }

    public func request(_ callback: @escaping (Bool) -> Void) {
        switch access {
        case .granted:
            callback(true)
        case .denied:
            callback(false)
        case .notRequested:
            EKEventStore().requestFullAccessToEvents { isGranted, _ in
                DispatchQueue.main.async {
                    callback(isGranted)
                }
            }
        }
    }
}

#if DEBUG
    public final class CalendarPermissionRepositoryStub: CalendarPermissionRepositoryProtocol {
        public var stubbedIsGranted: Bool
        public init(stubbedIsGranted: Bool) {
            self.stubbedIsGranted = stubbedIsGranted
        }

        public var access: CalendarAccess {
            stubbedIsGranted ? .granted : .denied
        }

        public func request(_ callback: @escaping (Bool) -> Void) {
            callback(stubbedIsGranted)
        }
    }
#endif

@MainActor
@Observable
public final class CalendarPermissionViewModel {
    @ObservationIgnored private let repository: CalendarPermissionRepositoryProtocol
    public init(repository: CalendarPermissionRepositoryProtocol) {
        self.repository = repository
        access = repository.access
    }

    public private(set) var access: CalendarAccess
    public private(set) var isGranted = false

    public func request() {
        repository.request { [weak self] isGranted in
            MainActor.assumeIsolated {
                self?.isGranted = isGranted
                self?.access = isGranted ? .granted : .denied
            }
        }
    }

    /// Reads the current access without asking the user.
    public func refresh() {
        // Right after the user allows access, the system can still report the old status for a moment.
        // Access never goes away while the app runs, because the system quits the app when the user turns it off.
        guard access != .granted else { return }
        access = repository.access
    }
}
