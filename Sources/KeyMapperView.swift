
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
        didSet { save() }
    }

    private let storageKey = "KMController.KeyLayout"

    init() {
        load()
    }

    func addKey(_ title: String) {
        let item = KeyItem(
            title: title,
            x: 0.5,
            y: 0.5
        )
        keys.append(item)
    }

    func removeKey(_ id: UUID) {
        keys.removeAll { $0.id == id }
    }

    func moveKey(_ id: UUID, x: Double, y: Double) {
        guard let index = keys.firstIndex(where: { $0.id == id }) else {
            return
        }

        keys[index].x = min(max(x, 0.05), 0.95)
        keys[index].y = min(max(y, 0.05), 0.95)
        save()
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(keys) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let saved = try? JSONDecoder().decode([KeyItem].self, from: data)
        else {
            return
        }

        keys = saved
    }
}

struct KeyMapperView: View {
    @StateObject private var model = KeyMapperModel()

    private let availableKeys = [
        "W", "A", "S", "D",
        "Space", "Shift", "Ctrl",
        "E", "R", "F", "Q",
        "1", "2", "3", "4"
    ]

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 12) {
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

                    Text("CONTROL LAYOUT")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .offset(y: -geometry.size.height * 0.25)

                    ForEach(model.keys) { key in
                        keyButton(key, in: geometry.size)
                    }
                }
                .frame(height: 340)

                Text("Add a key")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)

                LazyVGrid(
                    columns: [
                        GridItem(.adaptive(minimum: 65))
                    ],
                    spacing: 10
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

                Text("Drag keys to move them. Tap a key to remove it.")
                    .font(.footnote)
                    .foregroundColor(.secondary)

                Spacer()
            }
            .padding()
        }
        .navigationTitle("Key Mapper")
    }

    private func keyButton(_ key: KeyItem, in size: CGSize) -> some View {
        Text(key.title)
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(.white)
            .frame(minWidth: 48, minHeight: 44)
            .padding(.horizontal, 5)
            .background(Color.blue)
            .cornerRadius(10)
            .position(
                x: size.width * key.x,
                y: size.height * key.y
            )
            .onTapGesture {
                model.removeKey(key.id)
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        let x = Double(value.location.x / size.width)
                        let y = Double(value.location.y / size.height)

                        model.moveKey(
                            key.id,
                            x: x,
                            y: y
                        )
                    }
            )
    }
}
