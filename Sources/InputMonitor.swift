
import Foundation
import GameController
import Combine

final class InputMonitor: ObservableObject {

    @Published var keyboardConnected = false
    @Published var mouseConnected = false

    @Published var lastKey = "None"
    @Published var mouseMovement = "0, 0"

    @Published var leftPressed = false
    @Published var rightPressed = false

    @Published var sensitivity: Double = 1.0

    private var observers: [NSObjectProtocol] = []

    init() {
        setupNotifications()
        refreshDevices()
    }

    deinit {
        observers.forEach {
            NotificationCenter.default.removeObserver($0)
        }
    }

    private func setupNotifications() {
        let center = NotificationCenter.default

        let notifications: [Notification.Name] = [
            .GCKeyboardDidConnect,
            .GCKeyboardDidDisconnect,
            .GCMouseDidConnect,
            .GCMouseDidDisconnect
        ]

        for notification in notifications {
            let observer = center.addObserver(
                forName: notification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.refreshDevices()
            }

            observers.append(observer)
        }
    }

    func refreshDevices() {
        DispatchQueue.main.async {
            self.keyboardConnected = GCKeyboard.coalesced != nil
            self.mouseConnected = !GCMouse.mice().isEmpty

            self.setupKeyboard()
            self.setupMouse()
        }
    }

    private func setupKeyboard() {
        guard let keyboard = GCKeyboard.coalesced else {
            keyboardConnected = false
            return
        }

        keyboard.keyboardInput?.keyChangedHandler = {
            [weak self] _, _, keyCode, pressed in

            guard pressed else { return }

            DispatchQueue.main.async {
                self?.lastKey = "Key \(keyCode.rawValue)"
            }
        }
    }

    private func setupMouse() {
        guard let mouse = GCMouse.mice().first else {
            mouseConnected = false
            return
        }

        mouse.mouseInput?.mouseMovedHandler = {
            [weak self] _, deltaX, deltaY in

            DispatchQueue.main.async {
                guard let self = self else { return }

                let x = Double(deltaX) * self.sensitivity
                let y = Double(deltaY) * self.sensitivity

                self.mouseMovement = String(
                    format: "%.1f, %.1f",
                    x,
                    y
                )
            }
        }

        mouse.mouseInput?.leftButton.pressedChangedHandler = {
            [weak self] _, _, pressed in

            DispatchQueue.main.async {
                self?.leftPressed = pressed
            }
        }

        mouse.mouseInput?.rightButton?.pressedChangedHandler = {
            [weak self] _, _, pressed in

            DispatchQueue.main.async {
                self?.rightPressed = pressed
            }
        }
    }
}
