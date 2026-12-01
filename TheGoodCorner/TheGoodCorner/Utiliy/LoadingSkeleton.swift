//
//  LoadingSkeleton.swift
//  TheGoodCorner
//
//  Created by mahmoud on 30/11/2026.
//
import SwiftUI

struct LoadingSkeleton: View {
    private static let titleWidths: [CGFloat] = [180, 132, 210, 156, 192, 200]

    private var placeholder: Color {
        Color(.secondarySystemBackground)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(Self.titleWidths, id: \.self) { titleWidth in
                    rowSkeleton(titleWidth: titleWidth)
                }
            }
            .padding(.horizontal, 14)
            .shimmering()
        }
        .scrollDisabled(true)
        .allowsHitTesting(false)
        // The shapes are decorative: VoiceOver announces the loading state instead.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Chargement des annonces")
    }

    private func rowSkeleton(titleWidth: CGFloat) -> some View {
        HStack(spacing: 10) {
            
            RoundedRectangle(cornerRadius: 16)
                .fill(placeholder)
                .frame(width: 100, height: 100)
        
            VStack(alignment: .leading) {
                Capsule()
                    .fill(placeholder)
                    .frame(width: titleWidth, height: 12)
                    
                Capsule()
                    .fill(placeholder)
                    .frame(width: 72, height: 10)
                
                Capsule()
                    .fill(placeholder)
                    .frame(width: 35, height: 10)
                
            }
            
            Spacer(minLength: 0)
        }
        .frame(height: 120)
    }
}
