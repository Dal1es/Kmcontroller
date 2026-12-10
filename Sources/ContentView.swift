
import SwiftUI

struct ContentView: View {
    @StateObject private var monitor = InputMonitor()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    statusCard(
                        title: "Keyboard",
                        connected: monitor.keyboardConnected,
                        symbol: "keyboard"
                    )

                    statusCard(
                        title: "Mouse",
                        connected: monitor.mouseConnected,
                        symbol: "computermouse"
                    )

                    GroupBox("Input Monitor") {
                        VStack(alignment: .leading, spacing: 12) {
                            infoRow("Last key", value: monitor.lastKey)
                            Divider()
                            infoRow("Mouse movement", value: monitor.mouseMovement)
                            Divider()
                            infoRow(
                                "Left button",
                                value: monitor.leftPressed ? "Pressed" : "Released"
                            )
                            Divider()
                            infoRow(
                                "Right button",
                                value: monitor.rightPressed ? "Pressed" : "Released"
                            )
                        }
                        .padding(.vertical, 4)
                    }

                    GroupBox("Mouse sensitivity") {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("Sensitivity")
                                Spacer()
                                Text(String(format: "%.1fx", monitor.sensitivity))
                                    .monospacedDigit()
                            }

                            Slider(
                                value: $monitor.sensitivity,
                                in: 0.2...3.0,
                                step: 0.1
                            )
                        }
                    }

                    Button(action: {
                        monitor.refreshDevices()
                    }) {
                        Label("Refresh devices", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Text("KM Controller tests keyboard and mouse input inside this app. iPadOS does not allow an ordinary app to remap controls inside other apps.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.top, 4)
                }
                .padding()
            }
            .navigationTitle("KM Controller")
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }

    private func statusCard(
        title: String,
        connected: Bool,
        symbol: String
    ) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 42, height: 42)
                .background(Color.secondary.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)

                Text(connected ? "Connected" : "Not connected")
                    .font(.subheadline)
                    .foregroundColor(
                        connected ? .green : .secondary
                    )
            }

            Spacer()

            Image(
                systemName: connected
                    ? "checkmark.circle.fill"
                    : "minus.circle"
            )
            .foregroundColor(connected ? .green : .secondary)
            .font(.title3)
        }
        .padding()
        .background(Color(UIColor.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}
