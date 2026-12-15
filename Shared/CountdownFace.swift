import SwiftUI

/// 小组件背景
struct CountdownBackdrop: View {
    let style: CountdownStyle

    var body: some View {
        ZStack {
            LinearGradient(colors: style.colors, startPoint: .topLeading, endPoint: .bottomTrailing)

            if style.isLight {
                Circle()
                    .fill(Color.white.opacity(0.85))
                    .frame(width: 180, height: 180)
                    .blur(radius: 60)
                    .offset(x: 70, y: -80)

                Circle()
                    .fill(Color.black.opacity(0.05))
                    .frame(width: 150, height: 150)
                    .blur(radius: 55)
                    .offset(x: -70, y: 90)
            } else {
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
}

/// 倒计时主体：只显示还剩多少天
struct CountdownFace: View {
    let title: String
    let emoji: String
    let target: Date
    let style: CountdownStyle
    var now: Date = Date()

    var body: some View {
        let daysLeft = CountdownMath.days(from: now, to: target)

        GeometryReader { geo in
            let height = geo.size.height
            let width = geo.size.width
            let inset = min(height, width) * 0.10

            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: height * 0.05) {
                    Text(emoji.isEmpty ? "📅" : emoji)
                        .font(.system(size: max(12, height * 0.125)))

                    Text(title.isEmpty ? "倒计时" : title)
                        .font(.system(size: max(11, height * 0.095), weight: .semibold, design: .rounded))
                        .foregroundStyle(style.primaryText.opacity(0.95))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Spacer(minLength: 0)
                }

                Spacer(minLength: 0)

                if daysLeft > 0 {
                    HStack(alignment: .lastTextBaseline, spacing: height * 0.015) {
                        Text("\(daysLeft)")
                            .font(.system(size: height * 0.46, weight: .heavy, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(style.primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.35)

                        Text("天")
                            .font(.system(size: height * 0.14, weight: .bold, design: .rounded))
                            .foregroundStyle(style.primaryText.opacity(0.7))
                            .padding(.bottom, height * 0.075)
                    }
                } else if daysLeft == 0 {
                    Text("就是今天")
                        .font(.system(size: height * 0.26, weight: .heavy, design: .rounded))
                        .foregroundStyle(style.primaryText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                } else {
                    VStack(alignment: .leading, spacing: height * 0.02) {
                        Text("已结束")
                            .font(.system(size: height * 0.30, weight: .heavy, design: .rounded))
                            .foregroundStyle(style.primaryText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)

                        Text("过了 \(-daysLeft) 天")
                            .font(.system(size: max(10, height * 0.085), weight: .medium, design: .rounded))
                            .foregroundStyle(style.secondaryText)
                    }
                }

                Spacer(minLength: 0)

                Text(CountdownMath.targetText(target))
                    .font(.system(size: max(9, height * 0.075), weight: .medium, design: .rounded))
                    .foregroundStyle(style.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(inset)
            .frame(width: width, height: height, alignment: .topLeading)
        }
    }
}
