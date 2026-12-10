
import SwiftUI

struct CounterFlameProfileView: View {
    @ObservedObject var monitor: InputMonitor

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)

                Text("COUNTERFLAME")
                    .font(.title2)
                    .bold()

                Text("Game Control Profile")
                    .foregroundColor(.secondary)

                GroupBox("Device Status") {
                    VStack(spacing: 12) {
                        statusRow(
                            "Keyboard",
                            connected: monitor.keyboardConnected
                        )

                        Divider()

                        statusRow(
                            "Mouse",
                            connected: monitor.mouseConnected
                        )
                    }
                }

                GroupBox("Suggested Keyboard Layout") {
                    VStack(spacing: 12) {
                        layoutRow("Movement", "W / A / S / D")
                        layoutRow("Jump", "Space")
                        layoutRow("Reload", "R")
                        layoutRow("Interact", "E")
                        layoutRow("Other", "Q / F")
                    }
                }

                NavigationLink(
                    destination: KeyMapperView(
                        monitor: monitor,
                        profileName: "CounterFlame"
                    )
                ) {
                    Label(
                        "Configure CounterFlame Keys",
                        systemImage: "keyboard"
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }

                GroupBox("Integration Status") {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(
                            "Keyboard and mouse detection",
                            systemImage: "checkmark.circle.fill"
                        )
                        .foregroundColor(.green)

                        Label(
                            "Game input integration not verified",
                            systemImage: "info.circle"
                        )
                        .foregroundColor(.orange)

                        Text(
                            "This profile saves your key layout. " +
                            "It cannot send inputs directly to another game."
                        )
                        .font(.footnote)
                        .foregroundColor(.secondary)
                    }
                }

                Button("Refresh Devices") {
                    monitor.refreshDevices()
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .navigationTitle("CounterFlame")
    }

    private func statusRow(
        _ title: String,
        connected: Bool
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(connected ? "Connected" : "Not connected")
                .foregroundColor(connected ? .green : .secondary)
        }
    }

    private func layoutRow(
        _ title: String,
        _ keys: String
    ) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(keys)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
        }
    }
}
