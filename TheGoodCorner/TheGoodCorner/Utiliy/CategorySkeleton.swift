//
//  CategorySkeleton.swift
//  TheGoodCorner
//
//  Created by mahmoud on 30/11/2026.
//
import SwiftUI

struct CategorySkeleton: View {
    private static let chipWidths: [CGFloat] = [56, 92, 70, 104, 84, 76]
    private static let defaultString = " "

    private var placeholder: Color {
        Color(.secondarySystemBackground)
    }

    var body: some View {
        HStack(spacing: 5) {
            ForEach(Self.chipWidths, id: \.self) { width in
                chipSkeleton(width: width)
            }
        }
        .shimmering()
        .allowsHitTesting(false)
    }

    private func chipSkeleton(width: CGFloat) -> some View {
        Text(Self.defaultString)
            .font(.subheadline.weight(.medium))
            .padding(.vertical, 8)
            .frame(width: width)
            .hidden()
            .background(Capsule().fill(placeholder))
    }
}
