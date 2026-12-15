import WidgetKit
import SwiftUI
import AppIntents

// MARK: - 配置项

struct CountdownConfigIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "倒计时设置"
    static var description = IntentDescription("填写要倒数的日子，标题、日期、表情都可以改")

    @Parameter(title: "标题", description: "例如：发工资、年假、结婚纪念日")
    var title: String?

    @Parameter(title: "目标日期", description: "格式如 2027-01-01，也可以只写 1-1")
    var targetDate: String?

    @Parameter(title: "表情符号", description: "例如 💰 ✈️ 🎂，也可以留空")
    var emoji: String?

    @Parameter(title: "样式")
    var style: CountdownStyle?

    static var parameterSummary: some ParameterSummary {
        Summary("\(\.$title) 倒数到 \(\.$targetDate)")
    }
}

// MARK: - Timeline

struct CountdownEntry: TimelineEntry {
    let date: Date
    let title: String
    let emoji: String
    let target: Date
    let style: CountdownStyle
}

struct CountdownProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CountdownEntry {
        CountdownEntry(
            date: Date(),
            title: "发工资",
            emoji: "💰",
            target: Calendar.current.date(byAdding: .day, value: 12, to: Date()) ?? Date(),
            style: .glass
        )
    }

    func snapshot(for configuration: CountdownConfigIntent, in context: Context) async -> CountdownEntry {
        makeEntry(configuration)
    }

    func timeline(for configuration: CountdownConfigIntent, in context: Context) async -> Timeline<CountdownEntry> {
        let entry = makeEntry(configuration)
        let now = Date()
        var next = now.addingTimeInterval(1800)

        if let midnight = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 0, second: 1),
            matchingPolicy: .nextTime
        ), midnight < next {
            next = midnight
        }

        if entry.target > now, entry.target < next {
            next = entry.target.addingTimeInterval(61)
        }

        return Timeline(entries: [entry], policy: .after(next))
    }

    private func makeEntry(_ configuration: CountdownConfigIntent) -> CountdownEntry {
        let now = Date()
        let rawDate = (configuration.targetDate ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let target = CountdownParser.date(from: rawDate, now: now) ?? CountdownParser.defaultTarget(now: now)

        return CountdownEntry(
            date: now,
            title: (configuration.title ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            emoji: (configuration.emoji ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
            target: target,
            style: configuration.style ?? .glass
        )
    }
}

// MARK: - 视图

struct CountdownWidgetView: View {
    var entry: CountdownEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        Group {
            if family == .accessoryRectangular {
                lockscreen
            } else {
                CountdownFace(
                    title: entry.title,
                    emoji: entry.emoji,
                    target: entry.target,
                    style: entry.style,
                    now: entry.date
                )
            }
        }
        .containerBackground(for: .widget) {
            CountdownBackdrop(style: entry.style)
        }
    }

    private var lockscreen: some View {
        let remaining = CountdownMath.remaining(target: entry.target, now: entry.date)
        return VStack(alignment: .leading, spacing: 1) {
            Text("\(entry.emoji.isEmpty ? "⏳" : entry.emoji) \(entry.title.isEmpty ? "倒计时" : entry.title)")
                .font(.caption2)
                .lineLimit(1)
                .widgetAccentable()

            if remaining.isPast {
                Text("已到期").font(.system(.headline, design: .rounded))
            } else if remaining.days > 0 {
                Text("\(remaining.days) 天").font(.system(.title2, design: .rounded)).bold()
            } else {
                Text("\(remaining.hours) 小时 \(remaining.minutes) 分")
                    .font(.system(.title3, design: .rounded))
                    .bold()
            }

            Text(CountdownMath.targetText(entry.target))
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Widget

struct CountdownWidget: Widget {
    let kind: String = "CountdownWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: kind,
            intent: CountdownConfigIntent.self,
            provider: CountdownProvider()
        ) { entry in
            CountdownWidgetView(entry: entry)
        }
        .configurationDisplayName("自定义倒计时")
        .description("想数到哪天就数到哪天：填标题、日期、表情，样式四种可选。")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

@main
struct CountdownWidgetBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()
    }
}
