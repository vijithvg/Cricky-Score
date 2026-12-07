//
//  BallOutcome.swift
//  Cricket Score
//
//  Created by Vijith V G on 07/12/26.
//


import Foundation

public enum BallOutcome: Hashable, Sendable {
    case dot
    case runs
    case boundary
    case wicket
    case extra
}

public struct BallSummary: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let label: String
    public let outcome: BallOutcome

    public init(id: UUID, label: String, outcome: BallOutcome) {
        self.id = id
        self.label = label
        self.outcome = outcome
    }
}

