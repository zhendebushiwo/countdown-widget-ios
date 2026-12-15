import SwiftUI
import UIKit

struct ContentView: View {
    @State private var title: String = "发工资"
    @State private var emoji: String = "💰"
    @State private var dateText: String = "2027-01-01"
    @State private var style: CountdownStyle = .glass

    private var previewTarget: Date {
        CountdownParser.date(from: dateText) ?? CountdownParser.defaultTarget()
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.06, blue: 0.10), Color(red: 0.09, green: 0.08, blue: 0.16)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    preview
                    settings
                    steps
                }
                .padding(20)
                .padding(.bottom, 30)
            }
        }
        .preferredColorScheme(.dark)
        .onTapGesture {
            hideKeyboard()
        }
    }

    // MARK: - 头部

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("自定义倒计时")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text("先在这里调到满意，再去桌面加小组件")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
        }
    }

    // MARK: - 实时预览

    private var preview: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            CountdownFace(
                title: title,
                emoji: emoji,
                target: previewTarget,
                style: style,
                now: context.date
            )
            .frame(width: 300, height: 300)
            .background(CountdownBackdrop(style: style))
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.45), radius: 22, x: 0, y: 12)
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - 设置

    private var settings: some View {
        VStack(spacing: 14) {
            field(label: "标题") {
                TextField("例如：发工资", text: $title)
            }

            field(label: "目标日期") {
                TextField("例如：2027-01-01 或 1-1", text: $dateText)
                    .keyboardType(.numbersAndPunctuation)
            }

            field(label: "表情") {
                TextField("例如：💰", text: $emoji)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("样式")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))

                HStack(spacing: 10) {
                    ForEach(CountdownStyle.allCases) { item in
                        Button {
                            style = item
                        } label: {
                            Text(item.label)
                                .font(.system(size: 13, weight: .semibold, design: .rounded))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(style == item ? Color.white.opacity(0.18) : Color.white.opacity(0.05))
                                )
                                .foregroundStyle(style == item ? .white : .white.opacity(0.55))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func field<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.45))

            content()
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )
        }
    }

    // MARK: - 使用步骤

    private var steps: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("在桌面添加")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))

            ForEach(Array(steps_list.enumerated()), id: \.offset) { index, text in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color.white.opacity(0.14)))

                    Text(text)
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
    }

    private var steps_list: [String] {
        [
            "回到桌面，长按空白处，点左上角「+」",
            "搜索「倒计时」，选小号或中号，点「添加小组件」",
            "长按刚添加的小组件，选「编辑小组件」",
            "把标题、目标日期、表情填成你自己的，样式选一个",
            "点桌面空白处，设置立即生效"
        ]
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
