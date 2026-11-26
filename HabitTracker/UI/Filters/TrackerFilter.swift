//
//  TrackerFilter.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//


import Foundation

enum TrackerFilter: String, CaseIterable {
    case all
    case today
    case completed
    case uncompleted

    var title: String {
        switch self {
        case .all:         return NSLocalizedString("All trackers", comment: "")
        case .today:       return NSLocalizedString("Trackers for today", comment: "")
        case .completed:   return NSLocalizedString("Completed", comment: "")
        case .uncompleted: return NSLocalizedString("Not Completed", comment: "")
        }
    }
}
