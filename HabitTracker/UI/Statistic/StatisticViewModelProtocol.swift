//
//  StatisticViewModelProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

import Foundation

protocol StatisticsViewModelProtocol: AnyObject {
    var onDataUpdated: (() -> Void)? { get set }
    func statistics() -> [(value: String, title: String)]
    func hasStatistics() -> Bool
}
