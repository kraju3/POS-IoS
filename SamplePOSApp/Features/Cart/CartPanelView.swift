//
//  CartPanelView.swift
//  SamplePOSApp
//

import SwiftUI

struct CartPanelView: View {
    @EnvironmentObject private var cart: CartStore

    var body: some View {
        Group {
            if cart.isEmpty {
                ContentUnavailableView(
                    "Cart is empty",
                    systemImage: "cart",
                    description: Text("Add items from the menu tab.")
                )
            } else {
                List {
                    ForEach(cart.lines) { line in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(line.product.name)
                                    .font(.headline)
                                Text(line.product.formattedPrice + " each")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            HStack(spacing: 16) {
                                Button {
                                    cart.decrement(lineId: line.id)
                                } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .font(.title2)
                                }
                                .accessibilityLabel("Decrease \(line.product.name)")
                                Text("\(line.quantity)")
                                    .font(.title3.monospacedDigit())
                                    .frame(minWidth: 24)
                                Button {
                                    cart.increment(lineId: line.id)
                                } label: {
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title2)
                                }
                                .accessibilityLabel("Increase \(line.product.name)")
                            }
                            .buttonStyle(.borderless)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                cart.remove(lineId: line.id)
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !cart.isEmpty {
                VStack(spacing: 8) {
                    HStack {
                        Text("Subtotal")
                            .font(.headline)
                        Spacer()
                        Text(cart.formattedTotal())
                            .font(.title2.bold())
                            .accessibilityLabel("Total \(cart.formattedTotal())")
                    }
                    NavigationLink {
                        CheckoutView()
                    } label: {
                        Text("Checkout")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Checkout, total \(cart.formattedTotal())")
                }
                .padding()
                .background(.ultraThinMaterial)
            }
        }
        .navigationTitle("Cart (\(cart.itemCount))")
    }
}
