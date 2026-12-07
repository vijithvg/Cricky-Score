//
//  Untitled.swift
//  Cricket Score
//
//  Created by Vijith V G on 07/12/26.
//

import SwiftUI

public extension BallOutcome {
    var foregroundColor: Color {
        switch self {
        case .wicket:   return .red
        case .boundary: return .green
        case .extra:    return .orange
        case .runs:     return .primary
        case .dot:      return .secondary
        }
    }

    var backgroundColor: Color {
        switch self {
        case .wicket:   return .red.opacity(0.2)
        case .boundary: return .green.opacity(0.2)
        case .extra:    return .orange.opacity(0.2)
        case .runs:     return .secondary.opacity(0.15)
        case .dot:      return .secondary.opacity(0.08)
        }
    }
}
