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
            }
            
            Text(listing.title)
                .font(.title3)
                .bold()
            
            Text(listing.price.priceAsText)
                .font(.system(size: 22, weight: .semibold))
                
            Label(listing.createdAt.formatted(date: .long, time: .shortened), systemImage: "clock")
                .font(.footnote)
                    
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }
    
    var secondaryDetail: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Description")
                .font(.title3)
                .bold()
            
            Text(listing.description)
                .font(.body)
            
        }
        .padding(.horizontal, 16)
    }
    
    var notRequiredDetail: some View {
        HStack {
            Text("Annonce n° \(listing.id)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Button("Signaler", action: {})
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
            }
        }
        .ignoresSafeArea(edges: .top)
        .toolbarBackground(.hidden, for: .navigationBar)
    }
}
