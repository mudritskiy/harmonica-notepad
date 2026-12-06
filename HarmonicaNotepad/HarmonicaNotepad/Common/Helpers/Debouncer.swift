//
//  Debouncer.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 20.03.2026.
//

import Foundation

final class Debouncer {
    // MARK: - Properties
    private let _delay: TimeInterval
    private var _timer: Timer?
    private var _action: Action?

    // MARK: - Init
    init(delay: TimeInterval) {
        _delay = delay
    }

    isolated deinit {
        invalidate()
    }

    func run(repeats: Bool = false, _ action: @escaping Action) {
        _action = action
        _timer?.invalidate()

        _timer = Timer.scheduledTimer(
            withTimeInterval: _delay,
            repeats: repeats
        ) { [weak self] timer in
            let isTimerValid = timer.isValid
            MainActor.assumeIsolated {
                guard let self, isTimerValid else { return }

                self._action?()
                if !repeats {
                    self._action = nil
                }
            }
        }
    }

    func invalidate() {
        _timer?.invalidate()
        _action = nil
    }
}
