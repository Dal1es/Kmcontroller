
import SwiftUI
import UIKit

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
        didSet { save() }
    }

    @Published var assignments: [String: String] = [:] {
        didSet { save() }
    }

    private let storageKey = "KMController.KeyMapper"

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
        save()
    }

    func assign(_ id: UUID, to key: String) {
        assignments[id.uuidString] = key
    }

    private func save() {
        let encodedKeys = (try? JSONEncoder().encode(keys)) ?? Data()

        let data: [String: Any] = [
            "keys": encodedKeys,
            "assignments": assignments
        ]

        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.dictionary(
            forKey: storageKey
        ) else {
            return
        }

        if let savedKeys = data["keys"] as? Data,
           let decoded = try? JSONDecoder().decode(
                [KeyItem].self,
                from: savedKeys
           ) {
            keys = decoded
        }

        assignments = data["assignments"] as? [String: String] ?? [:]
    }
}

// MARK: - Physical keyboard capture

struct KeyCaptureView: UIViewRepresentable {
    var onKey: (String) -> Void

    func makeUIView(context: Context) -> CaptureUIView {
        let view = CaptureUIView()
        view.onKey = onKey
        return view
    }

    func updateUIView(_ uiView: CaptureUIView, context: Context) {
        uiView.onKey = onKey
        uiView.becomeFirstResponder()
    }

    class CaptureUIView: UIView {
        var onKey: ((String) -> Void)?

        override var canBecomeFirstResponder: Bool {
            true
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            becomeFirstResponder()
        }

        override var keyCommands: [UIKeyCommand]? {
            let inputs = [
                "w", "a", "s", "d",
                "e", "r", "f", "q",
                "1", "2", "3", "4",
                " "
            ]

            return inputs.map { input in
                UIKeyCommand(
                    input: input,
                    modifierFlags: [],
                    action: #selector(keyPressed(_:))
                )
            }
        }

        @objc func keyPressed(_ command: UIKeyCommand) {
            guard let input = command.input else {
                return
            }

            let value = input == " " ? "Space" : input.uppercased()
            onKey?(value)
        }
    }
}

// MARK: - Key Mapper screen

struct KeyMapperView: View {
    @ObservedObject var monitor: InputMonitor
    @StateObject private var model = KeyMapperModel()

    @State private var selectedID: UUID?
    @State private var listening = false
    @State private var capturedKey = "Henüz tuş algılanmadı"

    private let availableKeys = [
        "W", "A", "S", "D",
        "Space", "Shift", "Ctrl",
        "E", "R", "F", "Q",
        "1", "2", "3", "4"
    ]

    var body: some View {
        VStack(spacing: 12) {
            Text("KEY MAPPER")
                .font(.title2)
                .bold()

            Text("Fiziksel klavyeden tuş algılama ve atama")
                .font(.caption)
                .foregroundColor(.secondary)

            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.gray.opacity(0.15))

                GeometryReader { geometry in
                    ForEach(model.keys) { key in
                        Text(key.title)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 48, height: 48)
                            .background(
                                selectedID == key.id
                                    ? Color.orange
                                    : Color.blue
                            )
                            .clipShape(Circle())
                            .position(
                                x: key.x * geometry.size.width,
                                y: key.y * geometry.size.height
                            )
                            .onTapGesture {
                                selectedID = key.id
                            }
                            .gesture(
                                DragGesture()
                                    .onEnded { value in
                                        let x = key.x +
                                            value.translation.width /
                                            geometry.size.width

                                        let y = key.y +
                                            value.translation.height /
                                            geometry.size.height

                                        model.moveKey(
                                            key.id,
                                            x: x,
                                            y: y
                                        )
                                    }
                            )
                    }
                }
            }
            .frame(height: 280)

            if let selected = model.keys.first(where: {
                $0.id == selectedID
            }) {
                VStack(spacing: 10) {
                    Text("Seçilen tuş: \(selected.title)")
                        .font(.headline)

                    Text(
                        "Atanan fiziksel tuş: " +
                        (model.assignments[selected.id.uuidString] ?? "Yok")
                    )

                    Button {
                        listening = true
                        capturedKey = "Fiziksel tuşa bas..."
                    } label: {
                        Label(
                            listening ? "Tuş bekleniyor..." : "Fiziksel Tuş Ata",
                            systemImage: "keyboard"
                        )
                    }
                    .buttonStyle(.borderedProminent)

                    Text(capturedKey)
                        .font(.caption)
                        .foregroundColor(.secondary)

                    Button("Seçili Tuşu Sil", role: .destructive) {
                        model.removeKey(selected.id)
                        selectedID = nil
                    }
                }
            } else {
                Text("Atama yapmak için önce bir sanal tuş seç.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }

            Text("Sanal tuş ekle")
                .font(.headline)

            LazyVGrid(
                columns: [
                    GridItem(.adaptive(minimum: 65))
                ],
                spacing: 8
            ) {
                ForEach(availableKeys, id: \.self) { key in
                    Button(key) {
                        model.addKey(key)
                    }
                    .buttonStyle(.bordered)
                }
            }

            Spacer(minLength: 4)
        }
        .padding()
        .background {
            KeyCaptureView { key in
                guard listening else {
                    return
                }

                capturedKey = "Algılandı: \(key)"

                if let id = selectedID {
                    model.assign(id, to: key)
                }

                listening = false
            }
            .frame(width: 1, height: 1)
            .opacity(0.01)
        }
        .navigationTitle("Key Mapper")
    }
}
