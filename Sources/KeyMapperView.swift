
import SwiftUI

struct KeyItem: Identifiable, Codable {
    var id: UUID
    var title: String
    var x: Double
    var y: Double

    init(title: String, x: Double, y: Double) {
        self.id = UUID()
        self.title = title
        self.x = x
        self.y = y
    }
}

final class KeyMapperModel: ObservableObject {
    @Published var keys: [KeyItem] = [] {
        didSet { saveKeys() }
    }

    @Published var assignments: [String: String] = [:] {
        didSet { saveAssignments() }
    }

    private let keysStorage = "KMController.KeyLayout"
    private let assignmentsStorage = "KMController.Assignments"

    init() {
        load()
    }

    func addKey(_ title: String) {
        keys.append(KeyItem(title: title, x: 0.5, y: 0.5))
    }

    func removeKey(_ id: UUID) {
        keys.removeAll { $0.id == id }
        assignments.removeValue(forKey: id.uuidString)
    }

    func moveKey(_ id: UUID, x: Double, y: Double) {
        guard let index = keys.firstIndex(where: { $0.id == id }) else {
            return
        }

        keys[index].x = min(max(x, 0.05), 0.95)
        keys[index].y = min(max(y, 0.05), 0.95)
        saveKeys()
    }

    func assign(_ key: KeyItem, physicalKey: String) {
        assignments[key.id.uuidString] = physicalKey
    }

    func resetAssignments() {
        assignments.removeAll()
    }

    private func saveKeys() {
        if let data = try? JSONEncoder().encode(keys) {
            UserDefaults.standard.set(data, forKey: keysStorage)
        }
    }

    private func saveAssignments() {
        UserDefaults.standard.set(assignments, forKey: assignmentsStorage)
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: keysStorage),
           let saved = try? JSONDecoder().decode([KeyItem].self, from: data) {
            keys = saved
        }

        assignments = UserDefaults.standard.dictionary(
            forKey: assignmentsStorage
        ) as? [String: String] ?? [:]
    }
}

struct KeyMapperView: View {
    @ObservedObject var monitor: InputMonitor
    @StateObject private var model = KeyMapperModel()

    @State private var selectedKeyID: UUID?
    @State private var isListening = false

    private let availableKeys = [
        "W", "A", "S", "D",
        "Space", "Shift", "Ctrl",
        "E", "R", "F", "Q",
        "1", "2", "3", "4"
    ]

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 14) {

                HStack {
                    Text("Key Mapper")
                        .font(.title2)
                        .bold()

                    Spacer()

                    Text("\(model.keys.count) keys")
                        .foregroundColor(.secondary)
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(UIColor.secondarySystemBackground))

                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.secondary.opacity(0.3), lineWidth: 1)

                    ForEach(model.keys) { key in
                        keyButton(key, in: geometry.size)
                    }
                }
                .frame(height: 300)

                if let selectedID = selectedKeyID,
                   let selectedKey = model.keys.first(where: {
                       $0.id == selectedID
                   }) {

                    GroupBox("Selected: \(selectedKey.title)") {
                        VStack(spacing: 10) {
                            Text(
                                "Physical key: \(model.assignments[selectedID.uuidString] ?? "Not assigned")"
                            )
                            .font(.subheadline)

                            Button {
                                isListening = true
                            } label: {
                                Label(
                                    isListening ? "Press a keyboard key..." : "Assign physical key",
                                    systemImage: "keyboard"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)

                            Button(role: .destructive) {
                                model.removeKey(selectedID)
                                selectedKeyID = nil
                            } label: {
                                Label("Delete selected key", systemImage: "trash")
                            }
                        }
                    }
                }

                if isListening {
                    Text("Waiting for keyboard input...")
                        .foregroundColor(.orange)
                        .font(.footnote)
                }

                Text("Add a virtual key")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 65))],
                    spacing: 8
                ) {
                    ForEach(availableKeys, id: \.self) { key in
                        Button {
                            model.addKey(key)
                        } label: {
                            Text("+ \(key)")
                                .font(.system(size: 14, weight: .semibold))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(9)
                        }
                    }
                }

                Button {
                    model.resetAssignments()
                } label: {
                    Label("Clear all assignments", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)

                Spacer(minLength: 4)
            }
            .padding()
            .onChange(of: monitor.lastKey) { newValue in
                guard isListening,
                      newValue != "None",
                      let selectedID = selectedKeyID,
                      let selectedKey = model.keys.first(where: {
                          $0.id == selectedID
                      }) else {
                    return
                }

                model.assign(
                    selectedKey,
                    physicalKey: newValue
                )

                isListening = false
            }
        }
        .navigationTitle("Key Mapper")
    }

    private func keyButton(
        _ key: KeyItem,
        in size: CGSize
    ) -> some View {
        Text(key.title)
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(.white)
            .frame(minWidth: 48, minHeight: 44)
            .padding(.horizontal, 5)
            .background(
                selectedKeyID == key.id ? Color.orange : Color.blue
            )
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white, lineWidth: 2)
            )
            .position(
                x: size.width * key.x,
                y: size.height * key.y
            )
            .onTapGesture {
                selectedKeyID = key.id
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let x = Double(value.location.x / size.width)
                        let y = Double(value.location.y / size.height)

                        model.moveKey(key.id, x: x, y: y)
                    }
            )
    }
}
