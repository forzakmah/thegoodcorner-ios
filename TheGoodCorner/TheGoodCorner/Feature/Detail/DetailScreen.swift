//
//  DetailScreen.swift
//  TheGoodCorner
//
//  Created by mahmoud on 30/11/2026.
//
import SwiftUI

struct DetailScreen: View {
    
    let listing: Listing
    let category: Category?
    
    var topImage: some View {
        ZStack(alignment: .bottomLeading) {
            
            Color.clear
                .frame(maxWidth: .infinity)
                .aspectRatio(4/3, contentMode: .fit)
                .overlay { LoadableImage(listing.imagesUrl?.small) }
                .clipped()
                // Informative image: one element with a label (the fallback's icon and text are not read separately).
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(listing.imagesUrl?.small == nil ? L10n.Common.noPhoto : L10n.Detail.photo(listing.title))
                .accessibilityAddTraits(.isImage)
            
            if listing.isUrgent {
                ImageTagView(style: .regular)
                    .padding()
            }
        }
    }
    
    var primaryDetail: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            if let category {
                Chip(category.name, isSelected: false)
                    // Display only here: not announced as a button that does nothing.
                    .accessibilityRemoveTraits(.isButton)
            }
            
            Text(listing.title)
                .font(.title3)
                .bold()
            
            Text(listing.price.priceAsText)
                .font(.title2.weight(.semibold))
                
            Label(listing.createdAt.formatted(date: .long, time: .shortened), systemImage: "clock")
                .font(.footnote)
                    
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }
    
    var secondaryDetail: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.Detail.descriptionTitle)
                .font(.title3)
                .bold()
            
            Text(listing.description)
                .font(.body)
            
        }
        .padding(.horizontal, 16)
    }
    
    var notRequiredDetail: some View {
        HStack {
            Text(L10n.Detail.listingNumber(listing.id))
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Button(L10n.Detail.report, action: {})
        }
        .padding()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                topImage
                primaryDetail
                secondaryDetail
                notRequiredDetail
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {} label: {
                    Image(systemName: "heart")
                }
                .accessibilityLabel(L10n.Detail.addToFavorites)
            }
        }
        .ignoresSafeArea(edges: .top)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
