//
//  CatalogView.swift
//  SamplePOSApp
//

import SwiftUI

struct CatalogView: View {
    @EnvironmentObject private var cart: CartStore
    @State private var products: [Product] = []

    var body: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                ForEach(products) { product in
                    Button {
                        cart.add(product)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(product.name)
                                .font(.headline)
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                            Text(product.formattedPrice)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Label("Add to cart", systemImage: "plus.circle.fill")
                                .font(.caption)
                                .foregroundStyle(.tint)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Add \(product.name), \(product.formattedPrice)")
                }
            }
            .padding()
        }
        .navigationTitle("Menu")
        .onAppear {
            products = SampleCatalog.products(for: AppSettings.currencyCode)
        }
        .onReceive(NotificationCenter.default.publisher(for: UserDefaults.didChangeNotification)) { _ in
            products = SampleCatalog.products(for: AppSettings.currencyCode)
        }
    }
}
