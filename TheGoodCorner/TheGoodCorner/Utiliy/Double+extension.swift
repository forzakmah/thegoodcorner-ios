//
//  Double+extension.swift
//  TheGoodCorner
//
//  Created by mahmoud on 30/11/2026.
//
import Foundation

extension Double {
    var priceAsText: String {
        let fractionDigits = self.rounded() == self ? 0 : 2
        return formatted(.currency(code: "EUR").precision(.fractionLength(fractionDigits)))
    }
}
