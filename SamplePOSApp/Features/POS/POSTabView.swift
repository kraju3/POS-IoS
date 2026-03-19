//
//  POSTabView.swift
//  SamplePOSApp
//

import SwiftUI

struct POSTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                CatalogView()
            }
            .tabItem {
                Label("Menu", systemImage: "square.grid.2x2")
            }

            NavigationStack {
                CartPanelView()
            }
            .tabItem {
                Label("Cart", systemImage: "cart")
            }
        }
    }
}
