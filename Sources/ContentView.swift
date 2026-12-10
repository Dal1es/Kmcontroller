
import SwiftUI

struct ContentView: View {
    @StateObject private var monitor = InputMonitor()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {

                    Text("KM Controller")
                        .font(.largeTitle)
                        .bold()
                        .frame(maxWidth: .infinity, alignment: .leading)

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
                            infoRow(
                                "Last key",
                                value: monitor.lastKey
                            )

                            Divider()

                            infoRow(
                                "Mouse movement",
                                value: monitor.mouseMovement
                            )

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
                        VStack {
                            HStack {
                                Text("Sensitivity")
                                Spacer()

                                Text(
                                    String(
                                        format: "%.1fx",
                                        monitor.sensitivity
                                    )
                                )
                            }

                            Slider(
                                value: $monitor.sensitivity,
                                in: 0.2...3.0,
                                step: 0.1
                            )
                        }
                    }

                    NavigationLink(
                        destination: KeyMapperView(monitor: monitor)
                    ) {
                        HStack {
                            Image(systemName: "keyboard")
                            Text("Open Key Mapper")

                            Spacer()

                            Image(systemName: "chevron.right")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }

                    Button(action: {
                        monitor.refreshDevices()
                    }) {
                        Label(
                            "Refresh devices",
                            systemImage: "arrow.clockwise"
                        )
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Text(
                        "Keyboard and mouse input tester with custom key mapping."
                    )
                    .font(.footnote)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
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

                Text(
                    connected ? "Connected" : "Not connected"
                )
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
            .foregroundColor(
                connected ? .green : .secondary
            )
        }
        .padding()
        .background(
            Color(UIColor.secondarySystemBackground)
        )
        .cornerRadius(14)
    }

    private func infoRow(
        _ title: String,
        value: String
    ) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.secondary)

            Spacer()

            Text(value)
                .fontWeight(.medium)
        }
    }
}
