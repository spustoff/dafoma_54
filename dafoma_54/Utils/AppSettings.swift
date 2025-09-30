//
//  AppSettings.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import Foundation
import SwiftUI

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("preferredCurrency") var preferredCurrency: String = "USD"
    @AppStorage("preferredLanguage") var preferredLanguage: String = "en"
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("backgroundRefreshEnabled") var backgroundRefreshEnabled: Bool = true
    @AppStorage("biometricAuthEnabled") var biometricAuthEnabled: Bool = false
    @AppStorage("darkModeEnabled") var darkModeEnabled: Bool = true
    @AppStorage("userName") var userName: String = ""
    @AppStorage("lastAppVersion") var lastAppVersion: String = ""
    
    private init() {}
    
    func resetAllSettings() {
        hasCompletedOnboarding = false
        preferredCurrency = "USD"
        preferredLanguage = "en"
        notificationsEnabled = true
        backgroundRefreshEnabled = true
        biometricAuthEnabled = false
        darkModeEnabled = true
        userName = ""
        lastAppVersion = ""
    }
    
    var supportedCurrencies: [String] {
        return ["USD", "EUR", "GBP", "JPY", "CAD", "AUD", "CHF", "CNY", "INR", "KRW"]
    }
    
    var supportedLanguages: [String: String] {
        return [
            "en": "English",
            "es": "Español",
            "fr": "Français",
            "de": "Deutsch",
            "it": "Italiano",
            "pt": "Português",
            "ja": "日本語",
            "ko": "한국어",
            "zh": "中文"
        ]
    }
    
    func getCurrencySymbol(_ currency: String) -> String {
        let symbols: [String: String] = [
            "USD": "$",
            "EUR": "€",
            "GBP": "£",
            "JPY": "¥",
            "CAD": "C$",
            "AUD": "A$",
            "CHF": "CHF",
            "CNY": "¥",
            "INR": "₹",
            "KRW": "₩"
        ]
        return symbols[currency] ?? currency
    }
}
