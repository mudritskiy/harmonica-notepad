//
//  EventStream.swift
//  HarmonicaNotepad
//
//  Created by Volodymyr Mudrik on 25.03.2026.
//

final class EventStream<Event: Sendable> {
    private var _continuation: AsyncStream<Event>.Continuation?

    lazy var stream: AsyncStream<Event> = AsyncStream { continuation in
        _continuation = continuation
    }

    func send(_ event: Event) {
        _continuation?.yield(event)
    }
}
