//
//  TrackerViewModel.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 31.10.2025.
//


import Foundation

final class TrackerViewModel: TrackerViewModelProtocol {

    // MARK: - Callbacks
    var onDataUpdated: (() -> Void)?

    // MARK: - State
    var currentFilter: TrackerFilter = .all
    var currentDate: Date = Date()

    // MARK: - Data
    func groupedTrackers() -> [(categoryName: String, trackers: [TrackerVM])] {
        TrackerStore.shared.currentDate = currentDate
        return TrackerStore.shared.trackersForCurrentDate()
    }

    func completedDaysCount(for id: UUID) -> Int {
         RecordStore.shared.completedDaysCount(for: id)
    }

    func isCompletedForSelectedDate(trackerID: UUID) -> Bool {
        RecordStore.shared.isCompletedToday(trackerID: trackerID, date: currentDate)
    }

    func isTrackerPinned(id: UUID) -> Bool {
         TrackerStore.shared.isTrackerPinned(id: id)
    }
    func onDateChanged (date: Date) {
    TrackerStore.shared.currentDate = date

    }
    func trackerForEditing(id: UUID) -> TrackerVM? {
        guard let trackerCD = TrackerStore.shared.fetchTrackerCD(id: id),
              let trackerID = trackerCD.id else { return nil }

        let schedule = (trackerCD.schedule as? [Int])?.compactMap { Weekday(rawValue: $0) } ?? []

        return TrackerVM(
            id: trackerID,
            title: trackerCD.title ?? "",
            emoji: trackerCD.emoji ?? "",
            color: trackerCD.color ?? "",
            categoryID: trackerCD.category?.id,
            schedule: schedule
        )
    }
    // MARK: - Actions
    func toggleRecord(trackerID: UUID) {
            RecordStore.shared.toggleRecordForToday(trackerID: trackerID, date: currentDate)
            onDataUpdated?()
    }

    func deleteTracker(id: UUID) {
        TrackerStore.shared.deleteTracker(id: id)
        onDataUpdated?()
    }

    func pinTracker(id: UUID) {
        TrackerStore.shared.pinTracker(id: id)
        onDataUpdated?()
    }

    func unpinTracker(id: UUID) {
        TrackerStore.shared.unpinTracker(id: id)
        onDataUpdated?()
    }

    func applyFilter(_ filter: TrackerFilter, date: Date) {
        currentFilter = filter
        TrackerStore.shared.applyFilter(filter, date: date)
    }

    func applySearch(_ text: String) {
        TrackerStore.shared.applySearch(text)
    }
}

    


