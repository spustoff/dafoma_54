//
//  DiscoverView.swift
//  Travelmentum Tor
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject var discoverViewModel: LocalDiscoverViewModel
    @State private var selectedSegment = 0
    
    private let segments = ["Spots", "Tips", "Bookmarks"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.appBackground.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Header
                    headerSection
                    
                    // Daily Tip Card
                    if let todayTip = discoverViewModel.todayTip {
                        dailyTipCard(todayTip)
                    }
                    
                    // Segment Control
                    segmentControl
                    
                    // Content
                    ScrollView {
                        LazyVStack(spacing: 16) {
                            switch selectedSegment {
                            case 0: spotsContent
                            case 1: tipsContent
                            case 2: bookmarksContent
                            default: spotsContent
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Discover")
                    .font(.appLargeTitle)
                    .foregroundColor(.textPrimary)
                
                Text("Explore local gems and travel tips")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.textSecondary)
            }
            
            Spacer()
            
            Button(action: { discoverViewModel.navigateToNextTip() }) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.appAccent)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }
    
    private func dailyTipCard(_ tip: DailyTip) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: tip.category.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.appAccent)
                
                Text("Daily Tip")
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Button(action: { discoverViewModel.toggleTipFavorite(tip) }) {
                    Image(systemName: tip.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(tip.isFavorite ? .appSecondary : .textTertiary)
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(tip.title)
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
                
                Text(tip.content)
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
                    .lineLimit(3)
            }
            
            HStack {
                Text(tip.category.rawValue)
                    .font(.appCaption2)
                    .foregroundColor(.appAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.appAccent.opacity(0.1))
                    )
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: { discoverViewModel.navigateToPreviousTip() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.textSecondary)
                    }
                    
                    Button(action: { discoverViewModel.navigateToNextTip() }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.textSecondary)
                    }
                }
            }
        }
        .padding(16)
        .cardStyle()
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }
    
    private var segmentControl: some View {
        Picker("Content Type", selection: $selectedSegment) {
            ForEach(0..<segments.count, id: \.self) { index in
                Text(segments[index]).tag(index)
            }
        }
        .pickerStyle(SegmentedPickerStyle())
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    private var spotsContent: some View {
        ForEach(discoverViewModel.filteredSpots, id: \.id) { spot in
            LocalSpotCard(spot: spot, viewModel: discoverViewModel)
        }
    }
    
    private var tipsContent: some View {
        ForEach(TipCategory.allCases, id: \.self) { category in
            let categoryTips = discoverViewModel.tipsByCategory[category] ?? []
            if !categoryTips.isEmpty {
                TipCategorySection(category: category, tips: categoryTips)
            }
        }
    }
    
    private var bookmarksContent: some View {
        ForEach(discoverViewModel.bookmarkedSpots, id: \.id) { spot in
            LocalSpotCard(spot: spot, viewModel: discoverViewModel)
        }
    }
}

struct LocalSpotCard: View {
    let spot: LocalSpot
    let viewModel: LocalDiscoverViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(spot.name)
                        .font(.appHeadline)
                        .foregroundColor(.textPrimary)
                    
                    Text(spot.location)
                        .font(.appCaption)
                        .foregroundColor(.textSecondary)
                }
                
                Spacer()
                
                Button(action: { viewModel.toggleBookmark(spot) }) {
                    Image(systemName: spot.isBookmarked ? "bookmark.fill" : "bookmark")
                        .font(.system(size: 20))
                        .foregroundColor(spot.isBookmarked ? .appPrimary : .textTertiary)
                }
            }
            
            // Description
            Text(spot.description)
                .font(.system(.subheadline, design: .rounded))
                .foregroundColor(.textSecondary)
                .lineLimit(3)
            
            // Metadata
            HStack {
                // Category
                HStack(spacing: 4) {
                    Image(systemName: spot.category.icon)
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: spot.category.color))
                    
                    Text(spot.category.rawValue)
                        .font(.appCaption2)
                        .foregroundColor(Color(hex: spot.category.color))
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(Color(hex: spot.category.color).opacity(0.1))
                )
                
                // Price Range
                Text(spot.priceRange.rawValue)
                    .font(.appCaption2)
                    .foregroundColor(.textTertiary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.surfaceBackground)
                    )
                
                Spacer()
                
                // Rating
                HStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.appAccent)
                    
                    Text(String(format: "%.1f", spot.rating))
                        .font(.appCaption)
                        .foregroundColor(.textPrimary)
                }
            }
        }
        .padding(16)
        .cardStyle()
    }
}

struct TipCategorySection: View {
    let category: TipCategory
    let tips: [DailyTip]
    
    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Image(systemName: category.icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.appAccent)
                
                Text(category.rawValue)
                    .font(.appHeadline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                Text("\(tips.count)")
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.surfaceBackground)
                    )
            }
            
            // Tips
            ForEach(tips.prefix(3), id: \.id) { tip in
                TipRow(tip: tip)
            }
            
            if tips.count > 3 {
                Text("+ \(tips.count - 3) more tips")
                    .font(.appCaption)
                    .foregroundColor(.textSecondary)
            }
        }
        .padding(16)
        .cardStyle()
    }
}

struct TipRow: View {
    let tip: DailyTip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(tip.title)
                    .font(.appSubheadline)
                    .foregroundColor(.textPrimary)
                
                Spacer()
                
                if tip.isFavorite {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.appSecondary)
                }
            }
            
            Text(tip.content)
                .font(.appCaption)
                .foregroundColor(.textSecondary)
                .lineLimit(2)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DiscoverView()
        .environmentObject(LocalDiscoverViewModel())
}
