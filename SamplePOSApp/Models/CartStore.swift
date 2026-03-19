//
//  CartStore.swift
//  SamplePOSApp
//

import Foundation

struct CartLine: Identifiable, Hashable {
    let id: String
    var product: Product
    var quantity: Int

    var lineTotal: Decimal {
        product.unitPrice * Decimal(quantity)
    }
}

@MainActor
final class CartStore: ObservableObject {
    @Published private(set) var lines: [CartLine] = []

    var isEmpty: Bool { lines.isEmpty }

    var total: Decimal {
        lines.reduce(Decimal.zero) { $0 + $1.lineTotal }
    }

    var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }

    func add(_ product: Product) {
        if let idx = lines.firstIndex(where: { $0.product.id == product.id }) {
            lines[idx].quantity += 1
        } else {
            lines.append(CartLine(id: UUID().uuidString, product: product, quantity: 1))
        }
    }

    func decrement(lineId: String) {
        guard let idx = lines.firstIndex(where: { $0.id == lineId }) else { return }
        if lines[idx].quantity > 1 {
            lines[idx].quantity -= 1
        } else {
            lines.remove(at: idx)
        }
    }

    func increment(lineId: String) {
        guard let idx = lines.firstIndex(where: { $0.id == lineId }) else { return }
        lines[idx].quantity += 1
    }

    func remove(lineId: String) {
        lines.removeAll { $0.id == lineId }
    }

    func clear() {
        lines.removeAll()
    }

    func formattedTotal() -> String {
        let n = NSDecimalNumber(decimal: total)
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = AppSettings.currencyCode
        return f.string(from: n) ?? "\(total)"
    }
}
