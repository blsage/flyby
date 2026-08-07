import EventKit
import SwiftUI

@MainActor
@Observable
final class CalendarWatcher {
    private let store = EKEventStore()
    private let controller: FlightController
    private var flownOccurrences: Set<String> = []
    private var watchTask: Task<Void, Never>?

    private(set) var authorized = EKEventStore.authorizationStatus(for: .event) == .fullAccess

    let leadMinutes = 5.0

    init(controller: FlightController) {
        self.controller = controller
    }

    func enable() async -> Bool {
        if !authorized {
            authorized = (try? await store.requestFullAccessToEvents()) ?? false
        }
        guard authorized else { return false }
        startWatching()
        return true
    }

    func disable() {
        watchTask?.cancel()
        watchTask = nil
    }

    func startWatching() {
        guard authorized, watchTask == nil else { return }
        watchTask = Task { [weak self] in
            while !Task.isCancelled {
                self?.checkUpcomingEvents()
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    private func checkUpcomingEvents() {
        let now = Date.now
        let windowEnd = now.addingTimeInterval(leadMinutes * 60 + 60)
        let predicate = store.predicateForEvents(withStart: now, end: windowEnd, calendars: nil)

        for event in store.events(matching: predicate) {
            guard !event.isAllDay,
                  let title = event.title?.trimmingCharacters(in: .whitespaces),
                  !title.isEmpty,
                  let startDate = event.startDate else { continue }

            let occurrenceKey = "\(event.eventIdentifier ?? title)-\(startDate.timeIntervalSince1970)"
            let lead = startDate.timeIntervalSince(now)
            guard lead > 0, lead <= leadMinutes * 60, !flownOccurrences.contains(occurrenceKey) else { continue }

            flownOccurrences.insert(occurrenceKey)
            var configuration = FlybyConfiguration.fromDefaults()
            configuration.message = "\(title) in \(max(1, Int((lead / 60).rounded()))) min"
            configuration.loops = false
            controller.start(configuration)
        }
    }
}
