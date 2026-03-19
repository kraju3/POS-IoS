//
//  AppSettings.swift
//  SamplePOSApp
//

import Foundation

enum AppSettings {
    private static let backendURLKey = "samplepos.backendURL"
    private static let currencyKey = "samplepos.currency"
    private static let warmUpKey = "samplepos.warmUpOnLaunch"

    static var backendSessionsURL: String {
        get { UserDefaults.standard.string(forKey: backendURLKey) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: backendURLKey) }
    }

    /// ISO 4217 code (e.g. USD, EUR)
    static var currencyCode: String {
        get {
            let v = UserDefaults.standard.string(forKey: currencyKey) ?? "USD"
            return v.isEmpty ? "USD" : v
        }
        set { UserDefaults.standard.set(newValue, forKey: currencyKey) }
    }

    static var warmUpOnLaunch: Bool {
        get { UserDefaults.standard.bool(forKey: warmUpKey) }
        set { UserDefaults.standard.set(newValue, forKey: warmUpKey) }
    }
}
