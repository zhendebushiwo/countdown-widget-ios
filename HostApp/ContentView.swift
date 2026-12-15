import SwiftUI
import UIKit

struct ContentView: View {
    @State private var title: String = "省考倒计时"
    @State private var emoji: String = "📝"
    @State private var dateText: String = "2027-03-20"
    @State private var style: CountdownStyle = .white
    @State private var copied: Bool = false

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
                VStack(alignment: .leading, spacing: 20) {
                    header
                    notice
                    preview
                    settings
                    copyButton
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

            Text("只数天数，不数秒")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
        }
    }

    private var notice: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "info.circle.fill")
                .font(.system(size: 14))
                .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.32))
                .padding(.top, 1)

            Text("这一页只是预览。侧载安装的 App 和桌面小组件之间不能互通数据，所以真正生效的设置在桌面：长按小组件 →「编辑小组件」里填标题和日期。")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.72))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(red: 0.98, green: 0.78, blue: 0.32).opacity(0.10))
        )
    }

    // MARK: - 实时预览

    private var preview: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            previewCard(now: context.date)
        }
    }

    private func previewCard(now: Date) -> some View {
        let face = CountdownFace(
            title: title,
            emoji: emoji,
            target: previewTarget,
            style: style,
            now: now
        )

        return face
            .frame(width: 300, height: 300)
            .background(CountdownBackdrop(style: style))
            .clipShape(RoundedRectangle(cornerRadius: 32, style: .continuous))
            .overlay(previewBorder)
            .shadow(color: Color.black.opacity(0.45), radius: 22, x: 0, y: 12)
            .frame(maxWidth: .infinity)
    }

    private var previewBorder: some View {
        RoundedRectangle(cornerRadius: 32, style: .continuous)
            .strokeBorder(borderColor, lineWidth: 1)
    }

    private var borderColor: Color {
        style.isLight ? Color.black.opacity(0.06) : Color.white.opacity(0.12)
    }

    // MARK: - 设置

    private var settings: some View {
        VStack(spacing: 14) {
            field(label: "标题") {
                TextField("例如：省考倒计时", text: $title)
            }

            field(label: "目标日期") {
                TextField("例如：2027-03-20 或 3-20", text: $dateText)
                    .keyboardType(.numbersAndPunctuation)
            }

            field(label: "表情") {
                TextField("例如：📝", text: $emoji)
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("样式")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))

                LazyVGrid(columns: gridColumns, spacing: 8) {
                    ForEach(CountdownStyle.allCases) { item in
                        StyleChip(
                            option: item,
                            isSelected: style == item,
                            action: { style = item }
                        )
                    }
                }
            }
        }
    }

    private var gridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8),
            GridItem(.flexible(), spacing: 8)
        ]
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

    // MARK: - 复制配置

    private var copyButton: some View {
        Button {
            UIPasteboard.general.string = "\(title)|\(dateText)"
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                copied = false
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: copied ? "checkmark.circle.fill" : "doc.on.doc")
                    .font(.system(size: 14, weight: .semibold))
                Text(copied ? "已复制，去小组件编辑里粘贴" : "复制标题和日期，省得手打")
                    .font(.system(size: 13.5, weight: .semibold, design: .rounded))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.10))
            )
            .foregroundStyle(.white.opacity(0.9))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 使用步骤

    private var steps: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("在桌面添加")
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.75))

            ForEach(Array(stepsList.enumerated()), id: \.offset) { index, text in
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

    private var stepsList: [String] {
        [
            "回到桌面，长按空白处，点左上角「+」",
            "搜索「倒计时」，选小号或中号，点「添加小组件」",
            "长按刚添加的小组件，选「编辑小组件」",
            "标题填「省考倒计时」，日期填你想倒数的日子，样式挑一个",
            "点桌面空白处，设置立即生效"
        ]
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}


private struct StyleChip: View {
    let option: CountdownStyle
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(option.label)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(background)
                .overlay(outline)
                .foregroundStyle(textColor)
        }
        .buttonStyle(.plain)
    }

    private var background: some View {
        RoundedRectangle(cornerRadius: 11, style: .continuous)
            .fill(isSelected ? Color.white.opacity(0.20) : Color.white.opacity(0.05))
    }

    private var outline: some View {
        RoundedRectangle(cornerRadius: 11, style: .continuous)
            .strokeBorder(isSelected ? Color.white.opacity(0.35) : Color.clear, lineWidth: 1)
    }

    private var textColor: Color {
        isSelected ? Color.white : Color.white.opacity(0.55)
    }
}
