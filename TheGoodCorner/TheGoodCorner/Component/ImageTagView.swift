//
//  UregentTag.swift
//  TheGoodCorner
//
//  Created by mahmoud on 30/11/2026.
//
import SwiftUI

struct ImageTagView: View {
    
    enum Icon: String {
        case bolt = "bolt"
        case flame = "flame.fill"
    }
    
    enum Style {
        case regular
        case compact
    }
    
    let tag: String
    let icon: Icon
    let style: Style
    
    init(tag: String = "Urgent", icon: Icon = .flame, style: Style = .regular) {
        self.tag = tag
        self.icon = icon
        self.style = style
    }
    
    var body: some View {
        Label(tag, systemImage: icon.rawValue)
            .labelStyle(TagLabelStyle())
            .font(style == .compact ? .caption.weight(.semibold) : .subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, style == .compact ? 6 : 10)
            .padding(.vertical, style == .compact ? 2 : 6)
            .background(Color.red, in: Capsule())
    }
}

struct TagLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
    }
}
