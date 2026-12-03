import SwiftUI
import AppKit

private enum DigiRestPalette {
    static let green = Color(red: 0.17, green: 0.57, blue: 0.40)
    static let greenDark = Color(red: 0.10, green: 0.42, blue: 0.29)
    static let mint = Color(red: 0.82, green: 0.94, blue: 0.87)
    static let mintWash = Color(red: 0.93, green: 0.97, blue: 0.94)
    static let muted = Color.secondary
}

struct MenuBarDashboard: View {
    @ObservedObject var manager: ReminderManager

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 14) {
                countdown
                ruleCard
                controls
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)

            Spacer(minLength: 10)
            footer
        }
        .frame(width: 340, height: 458)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(DigiRestPalette.mint)
                    .frame(width: 42, height: 42)
                Image(systemName: "eye")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(DigiRestPalette.greenDark)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("DigiRest")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                    .foregroundStyle(.primary)
                Text("A little care for your eyes")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 5) {
                Circle()
                    .fill(manager.isRunning ? DigiRestPalette.green : Color.secondary.opacity(0.45))
                    .frame(width: 6, height: 6)
                Text(manager.isRunning ? "ACTIVE" : "PAUSED")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.7)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(Color.primary.opacity(0.045), in: Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.top, 19)
        .padding(.bottom, 16)
    }

    private var countdown: some View {
        VStack(spacing: 11) {
            Text(manager.isRunning ? "YOUR NEXT EYE BREAK" : "READY WHEN YOU ARE")
                .font(.system(size: 9.5, weight: .bold, design: .rounded))
                .tracking(1.25)
                .foregroundStyle(.secondary)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                let progress = manager.progress(at: context.date)

                ZStack {
                    Circle()
                        .stroke(Color.primary.opacity(0.065), lineWidth: 9)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(
                            AngularGradient(
                                colors: [DigiRestPalette.mint, DigiRestPalette.green],
                                center: .center
                            ),
                            style: StrokeStyle(lineWidth: 9, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 3) {
                        Text(manager.formattedTime(at: context.date))
                            .font(.system(size: 34, weight: .light, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(.primary)
                        Text(manager.isRunning ? "MINUTES : SECONDS" : "20 MINUTES")
                            .font(.system(size: 8, weight: .semibold, design: .rounded))
                            .tracking(0.8)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 152, height: 152)
                .padding(2)
            }

            Text(manager.isRunning
                 ? "A little screen break is on its way."
                 : "Give your eyes a moment away from the screen.")
                .font(.system(size: 11.5))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity)
        .padding(.bottom, 2)
    }

    private var ruleCard: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 7) {
                Image(systemName: "sparkles")
                    .font(.system(size: 12, weight: .semibold))
                Text("THE 20–20–20 RULE")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(0.8)
                Spacer()
                Text("A gentle reminder")
                    .font(.system(size: 9.5))
                    .foregroundStyle(.secondary)
            }
            .foregroundStyle(DigiRestPalette.greenDark)

            HStack(alignment: .firstTextBaseline, spacing: 0) {
                ruleValue("20", label: "MINUTES")
                Spacer(minLength: 5)
                ruleValue("20", label: "FEET AWAY")
                Spacer(minLength: 5)
                ruleValue("20", label: "SECONDS")
            }
        }
        .padding(14)
        .background(DigiRestPalette.mintWash, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 15, style: .continuous)
                .stroke(DigiRestPalette.green.opacity(0.08), lineWidth: 1)
        }
    }

    private func ruleValue(_ value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value)
                .font(.system(size: 23, weight: .semibold, design: .rounded))
                .foregroundStyle(DigiRestPalette.greenDark)
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(0.45)
                .foregroundStyle(DigiRestPalette.greenDark.opacity(0.75))
        }
    }

    private var controls: some View {
        VStack(spacing: 9) {
            Button {
                if manager.isRunning {
                    manager.pause()
                } else {
                    manager.start()
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: manager.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 11, weight: .bold))
                    Text(manager.isRunning ? "Pause reminders" : "Start reminders")
                        .font(.system(size: 12.5, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    LinearGradient(
                        colors: [DigiRestPalette.green, DigiRestPalette.greenDark],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
            }
            .buttonStyle(.plain)

            if manager.isRunning {
                Button {
                    manager.reset()
                } label: {
                    Label("Restart 20-minute timer", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            Text(manager.statusMessage)
                .font(.system(size: 9.5))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(maxWidth: .infinity)
        }
    }

    private var footer: some View {
        HStack {
            Label("No account. No tracking.", systemImage: "lock.shield")
            Spacer()
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Label("Quit DigiRest", systemImage: "power")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.primary.opacity(0.045), in: Capsule())
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q", modifiers: .command)
            .accessibilityLabel("Quit DigiRest")
        }
        .font(.system(size: 9.5, weight: .medium))
        .foregroundStyle(.tertiary)
        .padding(.horizontal, 20)
        .padding(.vertical, 13)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.primary.opacity(0.06))
                .frame(height: 1)
        }
    }
}
