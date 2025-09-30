//
//  OnboardingView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var appSettings: AppSettings
    @State private var currentPage = 0
    @State private var userName = ""
    @State private var selectedCurrency = "USD"
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Welcome to Travelmentum Tor",
            subtitle: "Your Ultimate Travel Companion",
            description: "Plan, organize, and discover amazing travel experiences with intelligent suggestions and seamless productivity tools.",
            imageName: "airplane.departure",
            color: Color.appPrimary
        ),
        OnboardingPage(
            title: "Smart Trip Planning",
            subtitle: "AI-Powered Itineraries",
            description: "Create detailed itineraries with smart suggestions based on your preferences, past trips, and local insights.",
            imageName: "map.fill",
            color: Color.appAccent
        ),
        OnboardingPage(
            title: "Expense Tracking",
            subtitle: "Budget Like a Pro",
            description: "Track your travel expenses across multiple currencies with intelligent categorization and budget alerts.",
            imageName: "dollarsign.circle.fill",
            color: Color.appSecondary
        ),
        OnboardingPage(
            title: "Local Discovery",
            subtitle: "Uncover Hidden Gems",
            description: "Discover authentic local experiences, restaurants, and attractions with daily curated tips and recommendations.",
            imageName: "location.magnifyingglass",
            color: Color.appPrimary
        ),
        OnboardingPage(
            title: "Task Management",
            subtitle: "Stay Organized",
            description: "Manage travel-related tasks with smart reminders, priority levels, and seamless integration with your trips.",
            imageName: "checkmark.circle.fill",
            color: Color.appAccent
        )
    ]
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress Indicator
                HStack {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Capsule()
                            .fill(index <= currentPage ? Color.appPrimary : Color.textTertiary)
                            .frame(height: 4)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        if index < onboardingPages.count - 1 {
                            OnboardingPageView(page: onboardingPages[index])
                                .tag(index)
                        } else {
                            // Final setup page
                            SetupPageView(
                                userName: $userName,
                                selectedCurrency: $selectedCurrency
                            )
                            .tag(index)
                        }
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.5), value: currentPage)
                
                // Navigation Buttons
                HStack {
                    if currentPage > 0 {
                        Button("Previous") {
                            withAnimation {
                                currentPage -= 1
                            }
                        }
                        .buttonStyle(SecondaryButtonStyle())
                    }
                    
                    Spacer()
                    
                    Button(currentPage == onboardingPages.count - 1 ? "Get Started" : "Next") {
                        if currentPage == onboardingPages.count - 1 {
                            completeOnboarding()
                        } else {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
    }
    
    private func completeOnboarding() {
        appSettings.userName = userName
        appSettings.preferredCurrency = selectedCurrency
        appSettings.hasCompletedOnboarding = true
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
    let imageName: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: page.imageName)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(page.color)
                .padding(.bottom, 20)
            
            // Content
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.appTitle2)
                    .foregroundColor(page.color)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.appBody)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct SetupPageView: View {
    @Binding var userName: String
    @Binding var selectedCurrency: String
    
    private let currencies = ["USD", "EUR", "GBP", "JPY", "CAD", "AUD"]
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 80, weight: .light))
                .foregroundColor(.appPrimary)
                .padding(.bottom, 20)
            
            // Content
            VStack(spacing: 24) {
                Text("Let's Personalize Your Experience")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text("Help us customize Travelmentum Tor for you")
                    .font(.system(.title3, design: .rounded))
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                
                // Form Fields
                VStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Name")
                            .font(.appSubheadline)
                            .foregroundColor(.textSecondary)
                        
                        TextField("Enter your name", text: $userName)
                            .textFieldStyle(CustomTextFieldStyle())
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preferred Currency")
                            .font(.appSubheadline)
                            .foregroundColor(.textSecondary)
                        
                        Picker("Currency", selection: $selectedCurrency) {
                            ForEach(currencies, id: \.self) { currency in
                                Text(currency).tag(currency)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                    }
                }
                .padding(.horizontal, 32)
            }
            
            Spacer()
        }
        .padding(.horizontal, 24)
    }
}

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .font(.appBody)
            .foregroundColor(.textPrimary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.cardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.appPrimary.opacity(0.3), lineWidth: 1)
                    )
            )
    }
}

#Preview {
    OnboardingView()
        .environmentObject(AppSettings.shared)
}
