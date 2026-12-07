//
//  CricketScoreWidget.swift
//  CricketScoreWidget
//

import WidgetKit
import SwiftUI
import SwiftData

// MARK: - View Model
struct MatchScoreSummary {
    let title: String       // e.g., "LIVE MATCH"
    let score: String       // e.g., "142/3"
    let overs: String       // e.g., "16.4 ov"
    let runRate: String     // e.g., "CRR 8.52"
    let lastBalls: [BallSummary]
    
    static let empty = MatchScoreSummary(
        title: "NO ACTIVE MATCH",
        score: "0/0",
        overs: "0.0 ov",
        runRate: "CRR 0.00",
        lastBalls: []
    )

    static let preview = MatchScoreSummary(
        title: "1ST INNINGS",
        score: "142/3",
        overs: "16.4 ov",
        runRate: "CRR 8.52",
        lastBalls: [
                    BallSummary(id: UUID(), label: "1", outcome: .runs),
                    BallSummary(id: UUID(), label: "4", outcome: .boundary),
                    BallSummary(id: UUID(), label: "W", outcome: .wicket),
                    BallSummary(id: UUID(), label: "0", outcome: .dot),
                    BallSummary(id: UUID(), label: "6", outcome: .boundary),
                    BallSummary(id: UUID(), label: "Wd", outcome: .extra)
                ]
    )
}

// MARK: - Timeline Entry
struct CricketScoreEntry: TimelineEntry {
    let date: Date
    let summary: MatchScoreSummary
}

// MARK: - Timeline Provider
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> CricketScoreEntry {
        CricketScoreEntry(date: .now, summary: .preview)
    }

    func getSnapshot(in context: Context, completion: @escaping (CricketScoreEntry) -> Void) {
        let summary = context.isPreview ? .preview : fetchLatestScore()
        completion(CricketScoreEntry(date: .now, summary: summary))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CricketScoreEntry>) -> Void) {
        let entry = CricketScoreEntry(date: .now, summary: fetchLatestScore())
        // Fallback refresh every 15 mins; main app triggers immediate reloads via WidgetCenter
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 15, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func fetchLatestScore() -> MatchScoreSummary {
        guard let container = try? SharedModelContainer.makeContainer() else {
            return .empty
        }

        let context = ModelContext(container)
        let descriptor = FetchDescriptor<DeliverySD>(
            sortBy: [SortDescriptor(\.createdAt, order: .forward)]
        )

        guard let allDeliveries = try? context.fetch(descriptor),
              let latestDelivery = allDeliveries.last else {
            return .empty
        }

        // Filter deliveries belonging to the active match and innings
        let deliveries = allDeliveries.filter {
            $0.matchId == latestDelivery.matchId && $0.inningsId == latestDelivery.inningsId
        }

        let totalRuns = deliveries.reduce(0) { $0 + $1.totalRuns }
        let wickets = deliveries.filter(\.isWicket).count
        let legalBalls = deliveries.filter(\.isLegalDelivery).count

        let completedOvers = legalBalls / 6
        let ballsInOver = legalBalls % 6
        let oversText = "\(completedOvers).\(ballsInOver) ov"

        let exactOvers = Double(completedOvers) + (Double(ballsInOver) / 6.0)
        let crr = exactOvers > 0 ? Double(totalRuns) / exactOvers : 0.0

        // Per-ball text status for the last 6 deliveries
        let recentBalls = deliveries.suffix(6).map(\.ballSummary)

        return MatchScoreSummary(
            title: "LIVE SCORE",
            score: "\(totalRuns)/\(wickets)",
            overs: oversText,
            runRate: String(format: "CRR %.2f", crr),
            lastBalls: recentBalls
        )
    }
}

// MARK: - Widget View
struct CricketScoreWidgetEntryView: View {
    var entry: CricketScoreEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(entry.summary.title)
                    .font(.caption2.bold())
                    .foregroundStyle(.secondary)
                Spacer()
                Circle()
                    .fill(entry.summary.lastBalls.isEmpty ? Color.gray : Color.red)
                    .frame(width: 7, height: 7)
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(entry.summary.score)
                    .font(.system(size: family == .systemSmall ? 26 : 32, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.8)
                Text(entry.summary.overs)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Text(entry.summary.runRate)
                .font(.caption2)
                .foregroundStyle(.secondary)

            if family != .systemSmall && !entry.summary.lastBalls.isEmpty {
                Spacer(minLength: 2)
                HStack(spacing: 4) {
                    ForEach(entry.summary.lastBalls) { ball in
                        Text(ball.label)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)
                            .frame(width: 24, height: 24)
                            .background(ball.outcome.backgroundColor)
                            .foregroundStyle(ball.outcome.foregroundColor)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

// MARK: - Widget Configuration
struct CricketScoreWidget: Widget {
    let kind: String = "CricketScoreWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            CricketScoreWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Cricket Score")
        .description("Live runs, wickets, overs, and recent balls.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Previews
#Preview("Small", as: .systemSmall) {
    CricketScoreWidget()
} timeline: {
    CricketScoreEntry(date: .now, summary: .preview)
}

#Preview("Medium", as: .systemMedium) {
    CricketScoreWidget()
} timeline: {
    CricketScoreEntry(date: .now, summary: .preview)
}
