//
//  Product.swift
//  SamplePOSApp
//

import Foundation

struct Product: Identifiable, Hashable {
    let id: String
    let name: String
    /// Price in major units (e.g. dollars), not cents
    let unitPrice: Decimal

    var formattedPrice: String {
        let n = NSDecimalNumber(decimal: unitPrice)
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = AppSettings.currencyCode
        return f.string(from: n) ?? "\(unitPrice)"
    }
}

enum SampleCatalog {
    static func products(for currencyCode: String) -> [Product] {
        // Simple demo prices; adjust mentally per currency or extend later
        switch currencyCode.uppercased() {
        case "EUR":
            return [
                Product(id: "coffee", name: "Coffee", unitPrice: 3.50),
                Product(id: "sandwich", name: "Sandwich", unitPrice: 8.99),
                Product(id: "water", name: "Water", unitPrice: 2.00),
                Product(id: "cookie", name: "Cookie", unitPrice: 1.50),
                Product(id: "salad", name: "Salad", unitPrice: 11.50)
            ]
        default:
            return [
                Product(id: "coffee", name: "Coffee", unitPrice: 3.50),
                Product(id: "sandwich", name: "Sandwich", unitPrice: 9.99),
                Product(id: "water", name: "Water", unitPrice: 1.99),
                Product(id: "cookie", name: "Cookie", unitPrice: 1.25),
                Product(id: "salad", name: "Salad", unitPrice: 12.50)
            ]
        }
    }
}
