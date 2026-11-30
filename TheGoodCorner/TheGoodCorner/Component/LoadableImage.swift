//
//  LoadableImage.swift
//  TheGoodCorner
//
//  Created by mahmoud on 29/11/2026.
//
import SwiftUI

struct LoadableImage: View {

    let url: URL?

    init(_ url: URL?) {
        self.url = url
    }

    var body: some View {
        if let url {
            AsyncImage(url: url, transaction: Transaction(animation: .easeInOut(duration: 0.2))) { phase in
                switch phase {
                case let .success(image):
                    image.resizable().scaledToFill()
                case .empty:
                    placeholder
                default:
                    fallback
                }
            }
        } else {
            fallback
        }
    }

    private var placeholder: some View {
        Rectangle()
            .fill(Color(.secondarySystemBackground))
            .overlay(
                ProgressView()
            )
    }

    private var fallback: some View {
        Rectangle().fill(Color(.secondarySystemBackground))
            .overlay(
                VStack(alignment: .center, spacing: 5) {
                    Image(systemName: "photo.trianglebadge.exclamationmark.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                    Text("Pas de photo")
                        .font(.caption2)
                }
                .foregroundStyle(.gray)
            )
    }
}
