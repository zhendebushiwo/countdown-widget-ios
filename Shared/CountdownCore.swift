import Foundation
import SwiftUI
import AppIntents

/// 小组件外观样式
enum CountdownStyle: String, AppEnum, CaseIterable, Identifiable {
    case glass
    case deep
    case warm
    case mono

    var id: String { rawValue }

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "样式")
    }

    static var caseDisplayRepresentations: [CountdownStyle: DisplayRepresentation] {
        [
            .glass: DisplayRepresentation(title: "玻璃紫"),
            .deep: DisplayRepresentation(title: "夜蓝"),
            .warm: DisplayRepresentation(title: "暖橙"),
            .mono: DisplayRepresentation(title: "纯黑")
        ]
    }

    var label: String {
        switch self {
        case .glass: return "玻璃紫"
        case .deep: return "夜蓝"
        case .warm: return "暖橙"
        case .mono: return "纯黑"
        }
    }

    var colors: [Color] {
        switch self {
        case .glass:
            return [Color(red: 0.29, green: 0.32, blue: 0.88),
                    Color(red: 0.58, green: 0.33, blue: 0.92)]
        case .deep:
            return [Color(red: 0.05, green: 0.13, blue: 0.35),
                    Color(red: 0.07, green: 0.36, blue: 0.62)]
        case .warm:
            return [Color(red: 0.95, green: 0.45, blue: 0.22),
                    Color(red: 0.86, green: 0.24, blue: 0.42)]
        case .mono:
            return [Color(red: 0.11, green: 0.11, blue: 0.12),
                    Color(red: 0.19, green: 0.19, blue: 0.21)]
        }
    }
}

/// 目标日期解析：支持 2027-01-01、2027/1/1、1-1、12月31日 等写法
enum CountdownParser {
    private static let formats = [
        "yyyy-MM-dd HH:mm",
        "yyyy-MM-dd HH:mm:ss",
        "yyyy/MM/dd HH:mm",
        "yyyy-MM-dd",
        "yyyy/MM/dd",
        "yyyy.MM.dd",
        "yyyy年M月d日",
        "M月d日",
        "MM-dd",
        "M-d"
    ]

    static func date(from text: String, now: Date = Date()) -> Date? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.timeZone = TimeZone.current
        formatter.isLenient = true

        for format in formats {
            formatter.dateFormat = format
            guard let parsed = formatter.date(from: trimmed) else { continue }

            if format.contains("y") {
                return parsed
            }

            // 没有年份：按今年推断，若已过则算明年
            let calendar = Calendar.current
            var components = calendar.dateComponents([.month, .day, .hour, .minute], from: parsed)
            components.year = calendar.component(.year, from: now)
            components.second = 0
            guard var candidate = calendar.date(from: components) else { continue }
            if candidate < now.addingTimeInterval(-86400), let nextYear = calendar.date(byAdding: .year, value: 1, to: candidate) {
                candidate = nextYear
            }
            return candidate
        }
        return nil
    }

    /// 未填写日期时的默认目标：下一个元旦
    static func defaultTarget(now: Date = Date()) -> Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = calendar.component(.year, from: now) + 1
        components.month = 1
        components.day = 1
        components.hour = 0
        components.minute = 0
        return calendar.date(from: components) ?? now.addingTimeInterval(86400 * 30)
    }
}

struct CountdownRemaining {
    let isPast: Bool
    let days: Int
    let hours: Int
    let minutes: Int
    let seconds: Int
}

enum CountdownMath {
    static func remaining(target: Date, now: Date) -> CountdownRemaining {
        let total = Int(target.timeIntervalSince(now).rounded(.down))
        if total <= 0 {
            return CountdownRemaining(isPast: true, days: 0, hours: 0, minutes: 0, seconds: 0)
        }
        return CountdownRemaining(
            isPast: false,
            days: total / 86400,
            hours: (total % 86400) / 3600,
            minutes: (total % 3600) / 60,
            seconds: total % 60
        )
    }

    static func targetText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}
