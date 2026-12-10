
import SwiftUI
import GameController

struct ContentView: View {
    @StateObject private var monitor = InputMonitor()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 8) {
                        Image(systemName: "keyboard")
                            .font(.system(size: 42))
                            .foregroundStyle(.blue)

                        Text("KM Controller")
                            .font(.largeTitle.bold())

                        Text("Keyboard & Mouse Tester")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 25)

                    deviceCard

                    VStack(alignment: .leading, spacing: 14) {
                        Text("Keyboard")
                            .font(.headline)

                        HStack {
                            Label("Last Key", systemImage: "keyboard")
                            Spacer()
                            Text(monitor.lastKey)
                                .fontWeight(.semibold)
                                .foregroundStyle(.blue)
                        }

                        Divider()

                        Text("Mouse")
                            .font(.headline)

                        HStack {
                            Label("Mouse Movement", systemImage: "computermouse")
                            Spacer()
                            Text(monitor.mouseMovement)
                                .fontWeight(.semibold)
                        }

                        HStack {
                            Text("Left Button")
                            Spacer()
                            statusText(monitor.leftPressed)
                        }

                        HStack {
                            Text("Right Button")
                            Spacer()
                            statusText(monitor.rightPressed)
                        }
                    }
                    .padding()
                    .background(.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Mouse Sensitivity")
                            .font(.headline)

                        Slider(value: $monitor.sensitivity, in: 0.5...3.0)

                        Text(String(format: "%.1fx", monitor.sensitivity))
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button {
                        monitor.refreshDevices()
                    } label: {
                        Label("Refresh Devices", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Text("This app tests keyboard and mouse input inside KM Controller. It cannot map controls into other apps or force system-wide mouse lock.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .background(Color(uiColor: .systemBackground))
        }
    }

    private var deviceCard: some View {
        VStack(spacing: 12) {
            deviceRow(
                title: "Keyboard",
                connected: monitor.keyboardConnected,
                icon: "keyboard"
            )

            Divider()

            deviceRow(
                title: "Mouse",
                connected: monitor.mouseConnected,
                icon: "computermouse"
            )
        }
        .padding()
        .background(.secondary.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func deviceRow(
        title: String,
        connected: Bool,
        icon: String
    ) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.title2)
                .frame(width: 35)

            Text(title)

            Spacer()

            Text(connected ? "Connected" : "Not detected")
                .font(.caption.bold())
                .foregroundStyle(connected ? .green : .secondary)
        }
    }

    private func statusText(_ pressed: Bool) -> some View {
        Text(pressed ? "Pressed" : "Released")
            .font(.caption.bold())
            .foregroundStyle(pressed ? .green : .secondary)
    }
}
