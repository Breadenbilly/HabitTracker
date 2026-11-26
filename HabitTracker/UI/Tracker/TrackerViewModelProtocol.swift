//
//  TrackerViewModelProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

// TrackerViewModelProtocol.swift

import Foundation

protocol TrackerViewModelProtocol: AnyObject {

    // MARK: - Callbacks
    var onDataUpdated: (() -> Void)? { get set }

    // MARK: - State
    var currentFilter: TrackerFilter { get set }
    var currentDate: Date { get set }

    // MARK: - Data
    func groupedTrackers() -> [(categoryName: String, trackers: [TrackerVM])]
    func completedDaysCount(for id: UUID) -> Int
    func isCompletedForSelectedDate(trackerID: UUID) -> Bool
    func isTrackerPinned(id: UUID) -> Bool
    func trackerForEditing(id: UUID) -> TrackerVM?
    // MARK: - Actions
    func toggleRecord(trackerID: UUID)
    func deleteTracker(id: UUID)
    func pinTracker(id: UUID)
    func unpinTracker(id: UUID)
    func applyFilter(_ filter: TrackerFilter, date: Date)
    func applySearch(_ text: String)
}
