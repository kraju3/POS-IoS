//
//  CheckoutView.swift
//  SamplePOSApp
//

import SwiftUI
import AdyenPOS

struct CheckoutView: View {
    @EnvironmentObject private var cart: CartStore
    @EnvironmentObject private var payment: POSPaymentService

    @State private var paymentMethod: PaymentMethodChoice = .tapToPay
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false

    private enum PaymentMethodChoice: String, CaseIterable {
        case tapToPay = "Pay on iPhone"
        case cardReader = "Card reader"
    }

    var body: some View {
        Form {
            Section("Order") {
                ForEach(cart.lines) { line in
                    HStack {
                        Text("\(line.quantity)× \(line.product.name)")
                        Spacer()
                        Text(format(line.lineTotal))
                    }
                }
                HStack {
                    Text("Total")
                        .font(.headline)
                    Spacer()
                    Text(cart.formattedTotal())
                        .font(.title2.bold())
                }
                .accessibilityElement(children: .combine)
            }

            Section("Payment method") {
                Picker("How to pay", selection: $paymentMethod) {
                    ForEach(PaymentMethodChoice.allCases, id: \.self) { m in
                        Text(m.rawValue).tag(m)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityLabel("Payment method")
            }

            Section {
                Button {
                    Task { await pay() }
                } label: {
                    HStack {
                        Spacer()
                        if payment.isProcessing {
                            ProgressView()
                                .padding(.trailing, 8)
                        }
                        Text(payment.isProcessing ? "Processing…" : "Pay \(cart.formattedTotal())")
                            .font(.headline)
                        Spacer()
                    }
                }
                .disabled(cart.isEmpty || payment.isProcessing)
                .accessibilityHint("Starts Adyen payment flow")
            }
        }
        .navigationTitle("Checkout")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Payment successful", isPresented: $showSuccessAlert) {
            Button("OK") {
                cart.clear()
                payment.lastSuccessSummary = nil
            }
        } message: {
            Text("Thank you. Cart will be cleared.")
        }
        .alert("Payment failed", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {
                payment.lastErrorMessage = nil
            }
        } message: {
            Text(payment.lastErrorMessage ?? "Unknown error")
        }
    }

    private func format(_ d: Decimal) -> String {
        let n = NSDecimalNumber(decimal: d)
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = AppSettings.currencyCode
        return f.string(from: n) ?? "\(d)"
    }

    private func pay() async {
        payment.lastSuccessSummary = nil
        payment.lastErrorMessage = nil
        let iface: PaymentInterfaceType = paymentMethod == .tapToPay ? .tapToPay : .cardReader
        await payment.performCheckout(
            amount: cart.total,
            currencyCode: AppSettings.currencyCode,
            paymentInterface: iface,
            presentationMode: .viewModifier
        )
        if payment.lastErrorMessage != nil {
            showErrorAlert = true
        } else if payment.lastSuccessSummary != nil {
            showSuccessAlert = true
        }
    }
}
