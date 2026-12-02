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
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    
    var body: some View {
        layout
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilitySummary)
            .accessibilityHint(L10n.Listing.Row.hint)
    }

    // "Véhicule, Clio 4, 8 500 €, publié le 4 novembre 2021, urgent"
    private var accessibilitySummary: String {
        var parts: [String] = []
        if let category {
            parts.append(category.name)
        }
        parts.append(listing.title)
        parts.append(listing.price.priceAsText)
        parts.append(L10n.Listing.Row.publishedOn(listing.createdAt.formatted(date: .long, time: .omitted)))
        if listing.isUrgent {
            parts.append(L10n.Listing.Row.urgent)
        }
        return parts.joined(separator: ", ")
    }

    @ViewBuilder
    private var layout: some View {
        if dynamicTypeSize.isAccessibilitySize {
            // AX1 to AX5: image above, text below at full width
            VStack(alignment: .leading, spacing: 10) {
                Color.clear
                    .aspectRatio(4/3, contentMode: .fit)
                    .overlay { LoadableImage(listing.imagesUrl?.thumb) }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                details
            }
        } else {
            // normal sizes: unchanged
            HStack(spacing: 10) {
                LoadableImage(listing.imagesUrl?.thumb)
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color(.separator), lineWidth: 1))
                details
            }
        }
    }
    
    private var details: some View {
        VStack(alignment: .leading) {
            VStack(alignment: .leading) {
                if let category {
                    Text(category.name)
                        .font(.caption)
                }
                Text(listing.title)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 2)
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
