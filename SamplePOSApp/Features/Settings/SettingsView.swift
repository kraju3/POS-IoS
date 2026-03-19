//
//  SettingsView.swift
//  SamplePOSApp
//

import SwiftUI
import AdyenPOS

struct SettingsView: View {
    @EnvironmentObject private var payment: POSPaymentService
    @State private var backendURL: String = ""
    @State private var currencyCode: String = "USD"
    @State private var warmUpOnLaunch = false
    @State private var showDeviceManagement = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("https://your-api.example/sessions", text: $backendURL)
                        .textContentType(.URL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .accessibilityLabel("Backend sessions URL")
                } header: {
                    Text("Backend")
                } footer: {
                    Text(
                        "Your server must accept POST with JSON body {\"setupToken\":\"<token>\"} and respond with {\"sdkData\":\"<string>\"} from Adyen /sessions. Do not call Adyen from the app directly."
                    )
                    .font(.caption)
                }

                Section("Store currency") {
                    Picker("Currency", selection: $currencyCode) {
                        Text("USD").tag("USD")
                        Text("EUR").tag("EUR")
                        Text("GBP").tag("GBP")
                    }
                    .accessibilityLabel("Store currency for prices and payments")
                }

                Section {
                    Toggle("Warm up SDK on launch", isOn: $warmUpOnLaunch)
                        .accessibilityHint("Prepares Tap to Pay before checkout")
                    Button {
                        showDeviceManagement = true
                    } label: {
                        Label("Card reader device management", systemImage: "antenna.radiowaves.left.and.right")
                    }
                    .accessibilityHint("Pair NYC1 Bluetooth card readers")
                } header: {
                    Text("Adyen POS")
                } footer: {
                    Text("Use device management to discover and connect a card reader before paying with Card reader at checkout.")
                        .font(.caption)
                }

                Section("About") {
                    Link(
                        "Adyen POS Mobile docs (TEST)",
                        destination: URL(string: "https://docs.adyen.com/point-of-sale/ipp-mobile/")!
                    )
                    Text("SamplePOSApp — demo cart and checkout. TEST environment only.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                backendURL = AppSettings.backendSessionsURL
                currencyCode = AppSettings.currencyCode
                warmUpOnLaunch = AppSettings.warmUpOnLaunch
            }
            .onChange(of: backendURL) { _, v in
                AppSettings.backendSessionsURL = v
            }
            .onChange(of: currencyCode) { _, v in
                AppSettings.currencyCode = v
            }
            .onChange(of: warmUpOnLaunch) { _, v in
                AppSettings.warmUpOnLaunch = v
            }
            .sheet(isPresented: $showDeviceManagement) {
                NavigationStack {
                    DeviceManagementView(paymentService: payment.paymentService)
                        .navigationTitle("Readers")
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Done") { showDeviceManagement = false }
                            }
                        }
                }
            }
        }
    }
}
