import Foundation
import GameController
import Combine

@MainActor
final class InputMonitor: ObservableObject {
    @Published private(set) var keyboardConnected = false
    @Published private(set) var mouseConnected = false
    @Published private(set) var pressedKeys: Set<String> = []
    @Published private(set) var lastKeyEvent = "—"
    @Published private(set) var mouseDeltaX: Float = 0
    @Published private(set) var mouseDeltaY: Float = 0
    @Published private(set) var leftButtonDown = false
    @Published private(set) var rightButtonDown = false
    @Published var sensitivity: Double = 1.0

    private var observers: [NSObjectProtocol] = []

    init() {
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: .GCMouseDidConnect, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDevices() }
        })
        observers.append(center.addObserver(forName: .GCMouseDidDisconnect, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDevices() }
        })
        observers.append(center.addObserver(forName: .GCKeyboardDidConnect, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDevices() }
        })
        observers.append(center.addObserver(forName: .GCKeyboardDidDisconnect, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.refreshDevices() }
        })
        refreshDevices()
    }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    func refreshDevices() {
        if let keyboard = GCKeyboard.coalesced, let input = keyboard.keyboardInput {
            keyboardConnected = true
            input.keyChangedHandler = { [weak self] _, _, keyCode, isPressed in
                let label = String(describing: keyCode)
                Task { @MainActor in
                    guard let self else { return }
                    self.lastKeyEvent = "\(label) · \(isPressed ? "basıldı" : "bırakıldı")"
                    if isPressed {
                        self.pressedKeys.insert(label)
                    } else {
                        self.pressedKeys.remove(label)
                    }
                }
            }
        } else {
            keyboardConnected = false
            pressedKeys.removeAll()
        }

        let mice = GCMouse.mice()
        mouseConnected = !mice.isEmpty
        for mouse in mice {
            guard let input = mouse.mouseInput else { continue }
            input.mouseMovedHandler = { [weak self] _, deltaX, deltaY in
                Task { @MainActor in
                    guard let self else { return }
                    self.mouseDeltaX = deltaX
                    self.mouseDeltaY = deltaY
                }
            }
            input.leftButton.pressedChangedHandler = { [weak self] _, _, pressed in
                Task { @MainActor in self?.leftButtonDown = pressed }
            }
            input.rightButton?.pressedChangedHandler = { [weak self] _, _, pressed in
                Task { @MainActor in self?.rightButtonDown = pressed }
            }
        }
    }

    var scaledDeltaX: Double { Double(mouseDeltaX) * sensitivity }
    var scaledDeltaY: Double { Double(mouseDeltaY) * sensitivity }

    func resetMouseReadout() {
        mouseDeltaX = 0
        mouseDeltaY = 0
    }
}
