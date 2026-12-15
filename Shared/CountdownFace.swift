import SwiftUI

/// 小组件背景
struct CountdownBackdrop: View {
    let style: CountdownStyle

    var body: some View {
        ZStack {
            LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            Circle()
                .fill(Color.white.opacity(0.22))
                .frame(width: 170, height: 170)
                .blur(radius: 55)
                .offset(x: 80, y: -70)

            Circle()
                .fill(Color.white.opacity(0.10))
                .frame(width: 140, height: 140)
                .blur(radius: 50)
                .offset(x: -70, y: 80)

            LinearGradient(
                colors: [Color.white.opacity(0.16), Color.clear],
                startPoint: .top,
                endPoint: .center
            )
        }
    }
}

/// 倒计时主体内容，自适应当前可用尺寸
struct CountdownFace: View {
    let title: String
    let emoji: String
    let target: Date
    let style: CountdownStyle
    var now: Date = Date()

    var body: some View {
        let remaining = CountdownMath.remaining(target: target, now: now)

        GeometryReader { geo in
            let height = geo.size.height

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: height * 0.05) {
                    Text(emoji.isEmpty ? "⏳" : emoji)
                        .font(.system(size: max(13, height * 0.13)))

                    Text(title.isEmpty ? "倒计时" : title)
                        .font(.system(size: max(11, height * 0.095), weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Spacer(minLength: 0)
                }

                Spacer(minLength: 0)

                if remaining.isPast {
                    Text("已到期")
                        .font(.system(size: height * 0.28, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                } else {
                    HStack(alignment: .lastTextBaseline, spacing: height * 0.02) {
                        Text(remaining.days > 0 ? "\(remaining.days)" : "\(remaining.hours)")
                            .font(.system(size: height * 0.40, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)

                        Text(remaining.days > 0 ? "天" : "小时")
                            .font(.system(size: height * 0.13, weight: .bold, design: .rounded))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(.bottom, height * 0.055)
                    }

                    Text(subtitle(remaining))
                        .font(.system(size: max(10, height * 0.085), weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.80))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }

                Spacer(minLength: 0)

                Text(CountdownMath.targetText(target))
                    .font(.system(size: max(9, height * 0.075), weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.70))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(height * 0.10)
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }

    private func subtitle(_ remaining: CountdownRemaining) -> String {
        if remaining.days > 0 {
            return "还剩 \(remaining.hours) 小时 \(remaining.minutes) 分"
        } else {
            return "还剩 \(remaining.minutes) 分 \(remaining.seconds) 秒"
        }
    }
}
