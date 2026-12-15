import Foundation
import SwiftUI
import AppIntents

/// 小组件外观样式
enum CountdownStyle: String, AppEnum, CaseIterable, Identifiable {
    case white
    case paper
    case mist
    case mono
    case ink
    case glass
    case deep
    case warm

    var id: String { rawValue }

    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "样式")
    }

    static var caseDisplayRepresentations: [CountdownStyle: DisplayRepresentation] {
        [
            .white: DisplayRepresentation(title: "简约白"),
            .paper: DisplayRepresentation(title: "米白纸感"),
            .mist: DisplayRepresentation(title: "浅灰"),
            .mono: DisplayRepresentation(title: "纯黑"),
            .ink: DisplayRepresentation(title: "墨绿"),
            .glass: DisplayRepresentation(title: "玻璃紫"),
            .deep: DisplayRepresentation(title: "夜蓝"),
            .warm: DisplayRepresentation(title: "暖橙")
        ]
    }

    var label: String {
        switch self {
        case .white: return "简约白"
        case .paper: return "米白"
        case .mist: return "浅灰"
        case .mono: return "纯黑"
        case .ink: return "墨绿"
        case .glass: return "玻璃紫"
        case .deep: return "夜蓝"
        case .warm: return "暖橙"
        }
    }

    var isLight: Bool {
        switch self {
        case .white, .paper, .mist: return true
        default: return false
        }
    }

    var colors: [Color] {
        switch self {
        case .white:
            return [Color.white, Color(red: 0.95, green: 0.95, blue: 0.97)]
        case .paper:
            return [Color(red: 0.99, green: 0.97, blue: 0.93), Color(red: 0.94, green: 0.90, blue: 0.84)]
        case .mist:
            return [Color(red: 0.95, green: 0.96, blue: 0.98), Color(red: 0.86, green: 0.89, blue: 0.93)]
        case .mono:
            return [Color(red: 0.09, green: 0.09, blue: 0.10), Color(red: 0.18, green: 0.18, blue: 0.20)]
        case .ink:
            return [Color(red: 0.05, green: 0.18, blue: 0.16), Color(red: 0.08, green: 0.31, blue: 0.25)]
        case .glass:
            return [Color(red: 0.29, green: 0.32, blue: 0.88), Color(red: 0.58, green: 0.33, blue: 0.92)]
        case .deep:
            return [Color(red: 0.05, green: 0.13, blue: 0.35), Color(red: 0.07, green: 0.36, blue: 0.62)]
        case .warm:
            return [Color(red: 0.95, green: 0.45, blue: 0.22), Color(red: 0.86, green: 0.24, blue: 0.42)]
        }
    }

    var primaryText: Color {
        isLight ? Color(red: 0.07, green: 0.08, blue: 0.10) : Color.white
    }

    var secondaryText: Color {
        isLight ? Color(red: 0.07, green: 0.08, blue: 0.10).opacity(0.50) : Color.white.opacity(0.75)
    }
}

/// 目标日期解析：支持 2027-03-20、2027/1/1、3-20、12月31日 等写法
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

    /// 未填写日期时的默认目标：2027 年云南省考笔试参考日（预估，公告发布后自行修改）
    static func defaultTarget(now: Date = Date()) -> Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.year = 2027
        components.month = 3
        components.day = 20
        if let candidate = calendar.date(from: components), candidate > now {
            return candidate
        }
        return date(from: "2028-03-18", now: now) ?? now.addingTimeInterval(86400 * 90)
    }
}

enum CountdownMath {
    /// 自然日相差天数：今天就是目标日则返回 0
    static func days(from now: Date, to target: Date) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: now)
        let end = calendar.startOfDay(for: target)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    static func targetText(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy年M月d日"
        return formatter.string(from: date)
    }
}
