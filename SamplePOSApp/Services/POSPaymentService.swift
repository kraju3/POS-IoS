//
//  POSPaymentService.swift
//  SamplePOSApp
//

import Foundation
import AdyenPOS
import TerminalAPIKit

struct SessionsResponse: Decodable {
    let sdkData: String
}

private struct SessionRegisterBody: Encodable {
    let setupToken: String
}

@MainActor
final class POSPaymentService: ObservableObject {
    /// Strong reference required for transaction lifetime
    private let delegateBox = PaymentDelegateBox()

    lazy var paymentService: PaymentService = {
        let ps = PaymentService(delegate: delegateBox)
        ps.deviceManager.delegate = delegateBox
        return ps
    }()

    @Published var lastErrorMessage: String?
    @Published var lastSuccessSummary: String?
    @Published var isProcessing = false

    init() {
        delegateBox.owner = self
    }

    func warmUp() async {
        _ = paymentService
        try? await paymentService.warmUp()
    }

    func performCheckout(
        amount: Decimal,
        currencyCode: String,
        paymentInterface: PaymentInterfaceType,
        presentationMode: TransactionPresentationMode
    ) async {
        lastErrorMessage = nil
        lastSuccessSummary = nil
        isProcessing = true
        defer { isProcessing = false }

        do {
            let installationId = try paymentService.installationId
            let request = Self.buildPaymentRequest(
                installationId: installationId,
                amount: amount,
                currencyCode: currencyCode
            )
            let iface = try await paymentService.getPaymentInterface(with: paymentInterface)
            let response = try await paymentService.performTransaction(
                with: Payment.Request(data: Coder.encode(request)),
                paymentInterface: iface,
                presentationMode: presentationMode
            )
            lastSuccessSummary = String(describing: response).prefix(500).description
        } catch {
            lastErrorMessage = error.localizedDescription
        }
    }

    private static func buildPaymentRequest(
        installationId: String,
        amount: Decimal,
        currencyCode: String
    ) -> Message<PaymentRequest> {
        let header = MessageHeader(
            protocolVersion: "3.0",
            messageClass: .service,
            messageCategory: .payment,
            messageType: .request,
            serviceIdentifier: String(UUID().uuidString.prefix(6)),
            saleIdentifier: UUID().uuidString,
            poiIdentifier: installationId
        )
        let doubleAmount = NSDecimalNumber(decimal: amount).doubleValue
        let paymentRequest = PaymentRequest(
            saleData: .init(
                saleTransactionIdentifier: .init(
                    transactionIdentifier: UUID().uuidString,
                    date: .init()
                )
            ),
            paymentTransaction: .init(
                amounts: .init(
                    currency: currencyCode.uppercased(),
                    requestedAmount: doubleAmount
                )
            )
        )
        return Message(header: header, body: paymentRequest)
    }
}

/// Holds weak back-reference to POSPaymentService for delegate callbacks
private final class PaymentDelegateBox: PaymentServiceDelegate, DeviceManagerDelegate {
    weak var owner: POSPaymentService?

    func register(with setupToken: String) async throws -> String {
        let raw = AppSettings.backendSessionsURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty, let url = URL(string: raw), url.scheme == "https" || url.scheme == "http" else {
            throw NSError(
                domain: "SamplePOSApp",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Set a valid backend Sessions URL in Settings."]
            )
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(SessionRegisterBody(setupToken: setupToken))
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200 ... 299).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        let decoded = try JSONDecoder().decode(SessionsResponse.self, from: data)
        return decoded.sdkData
    }

    func onDeviceDiscovered(device: AdyenPOS.Device, by manager: DeviceManager) {}
    func onDeviceDiscoveryFailed(with error: Error, by manager: DeviceManager) {}
    func onDeviceConnected(with error: Error?, to manager: DeviceManager) {}
    func onDeviceDisconnected(from manager: DeviceManager) {}
}
