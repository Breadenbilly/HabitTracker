//
//  StatisticsViewModel.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.11.2025.
//

import Foundation

final class StatisticsViewModel: StatisticsViewModelProtocol {
    
    // MARK: - Callbacks
    var onDataUpdated: (() -> Void)?
    
    // MARK: - Data
    func statistics() -> [(value: String, title: String)] {
        [
            ("\(RecordStore.shared.bestStreak())", NSLocalizedString("Best period", comment: "")),
            ("\(RecordStore.shared.perfectDays())", NSLocalizedString("Perfect days", comment: "")),
            ("\(RecordStore.shared.totalCompletedCount())", NSLocalizedString("Trackers completed", comment: "")),
            ("\(RecordStore.shared.averageCompletedPerDay())", NSLocalizedString("Average value", comment: ""))
        ]
    }
    
    func hasStatistics() -> Bool {
        RecordStore.shared.totalCompletedCount() > 0
    }
}


