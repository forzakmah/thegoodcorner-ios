//
//  ListingRow.swift
//  TheGoodCorner
//
//  Created by mahmoud on 29/11/2026.
//
import SwiftUI


struct ListingRow: View {
    
    let listing: Listing
    let category: Category?
    
    var body: some View {
        HStack(spacing: 10) {
            
            LoadableImage(listing.imagesUrl?.thumb)
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(.separator), lineWidth: 1)
                )
                
            VStack(alignment: .leading) {
                if let category {
                    Text(category.name)
                        .font(.caption)
                }
                Text(listing.title)
                    .lineLimit(2)
                    .font(.body.bold())
                    
                Text(listing.price.priceAsText)
                    .font(.body.bold())
                
                ViewThatFits(in: .horizontal) {
                    HStack { dateText; Spacer(); urgentTag }
                    VStack(alignment: .leading, spacing: 4) { dateText; urgentTag }
                }
            }
        }
    }
    
    private var dateText: some View {
        Text(listing.createdAt.formatted(.dateTime.day(.twoDigits).month(.abbreviated).year()))
            .font(.footnote)
            .foregroundStyle(.secondary)
    }

    @ViewBuilder
    private var urgentTag: some View {
        if listing.isUrgent {
            ImageTagView(style: .compact)
        }
    }
}
