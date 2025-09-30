//
//  SettingsView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appSettings: AppSettings
    @Environment(\.presentationMode) var presentationMode
    @State private var showingResetAlert = false
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                        
                        // Profile Section
                        profileSection
                        
                        // Preferences Section
                        preferencesSection
                        
                        // App Settings Section
                        appSettingsSection
                        
                        // Account Management Section
                        accountSection
                        
                        // About Section
                        aboutSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarHidden(true)
        }
        .alert("Reset Settings", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                appSettings.resetAllSettings()
            }
        } message: {
            Text("This will reset all your app settings to default values. Your trips and data will not be affected.")
        }
        .alert("Delete All Data", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                DataManager.shared.resetAllData()
                appSettings.resetAllSettings()
            }
        } message: {
            Text("This will permanently delete all your trips, expenses, tasks, and reset all settings. This action cannot be undone.")
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Settings")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                
                Text("Customize your experience")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button("Done") {
                presentationMode.wrappedValue.dismiss()
            }
            .font(.appHeadline)
            .foregroundColor(.appPrimary)
        }
        .padding(.top, 20)
    }
    
    private var profileSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Profile")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                SettingsRow(
                    icon: "person.fill",
                    title: "Name",
                    value: appSettings.userName.isEmpty ? "Not set" : appSettings.userName,
                    color: .appPrimary
                )
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var preferencesSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Preferences")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "dollarsign.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.appSecondary)
                        .frame(width: 32)
                    
                    Text("Currency")
                        .font(.appSubheadline)
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Picker("Currency", selection: $appSettings.preferredCurrency) {
                        ForEach(appSettings.supportedCurrencies, id: \.self) { currency in
                            Text(currency).tag(currency)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .accentColor(.appPrimary)
                }
                
                Divider()
                    .background(Color.surfaceBackground)
                
                HStack {
                    Image(systemName: "globe")
                        .font(.system(size: 20))
                        .foregroundColor(.appPrimary)
                        .frame(width: 32)
                    
                    Text("Language")
                        .font(.appSubheadline)
                        .foregroundColor(.textPrimary)
                    
                    Spacer()
                    
                    Picker("Language", selection: $appSettings.preferredLanguage) {
                        ForEach(Array(appSettings.supportedLanguages.keys), id: \.self) { key in
                            Text(appSettings.supportedLanguages[key] ?? key).tag(key)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .accentColor(.appPrimary)
                }
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var appSettingsSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("App Settings")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                ToggleRow(
                    icon: "bell.fill",
                    title: "Notifications",
                    subtitle: "Get reminders for tasks and trips",
                    isOn: $appSettings.notificationsEnabled,
                    color: .appAccent
                )
                
                Divider()
                    .background(Color.surfaceBackground)
                
                ToggleRow(
                    icon: "arrow.clockwise",
                    title: "Background Refresh",
                    subtitle: "Update content in the background",
                    isOn: $appSettings.backgroundRefreshEnabled,
                    color: .appPrimary
                )
                
                Divider()
                    .background(Color.surfaceBackground)
                
                ToggleRow(
                    icon: "faceid",
                    title: "Biometric Authentication",
                    subtitle: "Use Face ID or Touch ID",
                    isOn: $appSettings.biometricAuthEnabled,
                    color: .appSecondary
                )
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var accountSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Account Management")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                Button(action: { showingResetAlert = true }) {
                    HStack {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.warning)
                            .frame(width: 32)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Reset Settings")
                                .font(.appSubheadline)
                                .foregroundColor(.textPrimary)
                            
                            Text("Reset all app settings to defaults")
                                .font(.appCaption)
                                .foregroundColor(.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14))
                            .foregroundColor(.textTertiary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Divider()
                    .background(Color.surfaceBackground)
                
                Button(action: { showingDeleteAlert = true }) {
                    HStack {
                        Image(systemName: "trash.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.error)
                            .frame(width: 32)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Delete All Data")
                                .font(.appSubheadline)
                                .foregroundColor(.error)
                            
                            Text("Permanently delete all trips and data")
                                .font(.appCaption)
                                .foregroundColor(.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14))
                            .foregroundColor(.textTertiary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .cardStyle()
        .padding(20)
    }
    
    private var aboutSection: some View {
        VStack(spacing: 16) {
            HStack {
                Text("About")
                    .font(.appTitle2)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            
            VStack(spacing: 12) {
                SettingsRow(
                    icon: "info.circle.fill",
                    title: "Version",
                    value: "1.0.0",
                    color: .info
                )
                
                SettingsRow(
                    icon: "heart.fill",
                    title: "Made with",
                    value: "SwiftUI & Love",
                    color: .appSecondary
                )
            }
        }
        .cardStyle()
        .padding(20)
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 32)
            
            Text(title)
                .font(.appSubheadline)
                .foregroundColor(.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.textSecondary)
        }
    }
}

struct ToggleRow: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
                
                Text(subtitle)
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .toggleStyle(SwitchToggleStyle(tint: .appPrimary))
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppSettings.shared)
}
