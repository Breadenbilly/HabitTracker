//
//  ScheduleSelectionViewModel.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 13.11.2025.
//

import Foundation

final class ScheduleSelectionViewModel: ScheduleSelectionViewModelProtocol {


    // MARK: - State
    private(set) var selectedDays: [Bool] = Array(repeating: false, count: 7)

    // MARK: - Methods
    func preselect(_ days: [Weekday]) {
        for day in days {
            selectedDays[day.rawValue] = true
        }
    }

    func toggleDay(at index: Int, isOn: Bool) {
        selectedDays[index] = isOn
    }

    func selectedWeekdays() -> [Weekday] {
        selectedDays.enumerated().compactMap { index, isOn in
            guard isOn else { return nil }
            return Weekday(rawValue: index)
        }
    }
}

