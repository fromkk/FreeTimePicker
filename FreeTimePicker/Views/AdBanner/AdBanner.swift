//
//  AdBanner.swift
//  FreeTimePicker
//
//  Created by Kazuya Ueoka on 2020/02/16.
//  Copyright © 2020 fromKK. All rights reserved.
//

#if !targetEnvironment(macCatalyst)
    import GoogleMobileAds
    import Observation
    import OSLog
    import SwiftUI
    import UIKit

    /// Keeps one banner while the rows of a list come and go, so that scrolling does not request more ads.
    @MainActor
    @Observable
    final class AdBanner: NSObject {
        static let size = AdSizeBanner.size
        private(set) var isLoaded = false
        @ObservationIgnored fileprivate private(set) lazy var bannerView = BannerView(adSize: AdSizeBanner)
        @ObservationIgnored private var hasRequested = false
        @ObservationIgnored private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "", category: "AdBanner")

        /// Does nothing when the app is built without an ad unit, or for UI tests.
        func loadIfNeeded() {
            guard !hasRequested, ProcessInfo.processInfo.environment["UITest"] != "1",
                  let adUnitID = Bundle.main.object(forInfoDictionaryKey: "GADBannerUnitIdentifier") as? String, !adUnitID.isEmpty else { return }
            hasRequested = true
            bannerView.adUnitID = adUnitID
            bannerView.delegate = self
            bannerView.load(Request())
        }
    }

    extension AdBanner: BannerViewDelegate {
        func bannerViewDidReceiveAd(_: BannerView) {
            isLoaded = true
        }

        func bannerView(_: BannerView, didFailToReceiveAdWithError error: any Error) {
            logger.error("Failed to receive an ad: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// A section of its own at the end of a list. The ad policies do not allow ads over the content, or next to buttons such as Copy and Share.
    struct AdSection: View {
        let banner: AdBanner

        var body: some View {
            if banner.isLoaded {
                Section {
                    AdBannerView(bannerView: banner.bannerView)
                        .frame(width: AdBanner.size.width, height: AdBanner.size.height)
                        .frame(maxWidth: .infinity)
                        // Keeps the ad away from the last free time, which can be tapped.
                        .padding(.top, 16)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
        }
    }

    private struct AdBannerView: UIViewRepresentable {
        let bannerView: BannerView

        func makeUIView(context _: Context) -> UIView {
            UIView()
        }

        func updateUIView(_ view: UIView, context _: Context) {
            guard bannerView.superview !== view else { return }
            bannerView.frame.origin = .zero
            view.addSubview(bannerView)
        }
    }
#endif
