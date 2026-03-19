//
//  SamplePOSAppApp.swift
//  SamplePOSApp
//

import SwiftUI
import AdyenPOS

@main
struct SamplePOSAppApp: App {
    @StateObject private var cartStore = CartStore()
    @StateObject private var paymentService = POSPaymentService()

    var body: some Scene {
        WindowGroup {
            TabView {
                POSTabView()
                    .tabItem {
                        Label("POS", systemImage: "storefront")
                    }

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape")
                    }
            }
            .environmentObject(cartStore)
            .environmentObject(paymentService)
            .transactionModal(with: paymentService.paymentService, logo: nil)
            .task {
                if AppSettings.warmUpOnLaunch {
                    await paymentService.warmUp()
                }
            }
        }
    }
}
