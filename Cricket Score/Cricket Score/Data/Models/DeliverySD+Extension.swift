//
//  DeliverySD+Extension.swift
//  Cricket Score
//
//  Created by Vijith V G on 07/12/26.
//

import Foundation

extension DeliverySD {
    var decodedExtras: DeliveryExtras? {
        guard let extrasData else { return nil }
        return try? JSONDecoder().decode(DeliveryExtras.self, from: extrasData)
    }

    var isWicket: Bool {
        wicketData != nil
    }

    var extraRuns: Int {
        decodedExtras?.runValue ?? 0
    }

    /// Total runs conceded on this delivery (bat + extras)
    var totalRuns: Int {
        runsOffBat + extraRuns
    }

    /// Wides and No-Balls do not count toward the 6 legal balls in an over
    var isLegalDelivery: Bool {
        guard let extras = decodedExtras else { return true }
        switch extras {
        case .wide, .noBall:
            return false
        case .bye, .legBye, .penalty:
            return true
        }
    }

    /// Compact per-ball badge label (e.g., "0", "4", "W", "Wd", "4Nb", "2Lb", "5P")
    var ballStatusText: String {
        if isWicket {
            return totalRuns > 0 ? "W+\(totalRuns)" : "W"
        }

        if let extras = decodedExtras {
            switch extras {
            case .wide:
                // Handles extra runs ran/overthrows on a wide if stored in runsOffBat
                return runsOffBat > 0 ? "\(1 + runsOffBat)Wd" : "Wd"
            case .noBall:
                return runsOffBat > 0 ? "\(runsOffBat)Nb" : "Nb"
            case .bye(let runs):
                return "\(runs)B"
            case .legBye(let runs):
                return "\(runs)Lb"
            case .penalty(let runs):
                return "\(runs)P"
            }
        }

        return "\(runsOffBat)"
    }
}

extension DeliverySD {
    var ballSummary: BallSummary {
        if isWicket {
            let label = totalRuns > 0 ? "W+\(totalRuns)" : "W"
            return BallSummary(id: id, label: label, outcome: .wicket)
        }

        if let extras = decodedExtras {
            let label: String
            switch extras {
            case .wide:
                label = runsOffBat > 0 ? "\(1 + runsOffBat)Wd" : "Wd"
            case .noBall:
                label = runsOffBat > 0 ? "\(runsOffBat)Nb" : "Nb"
            case .bye(let runs):
                label = "\(runs)B"
            case .legBye(let runs):
                label = "\(runs)Lb"
            case .penalty(let runs):
                label = "\(runs)P"
            }
            return BallSummary(id: id, label: label, outcome: .extra)
        }

        let outcome: BallOutcome = switch runsOffBat {
        case 0: .dot
        case 4, 6: .boundary
        default: .runs
        }

        return BallSummary(id: id, label: "\(runsOffBat)", outcome: outcome)
    }
}
