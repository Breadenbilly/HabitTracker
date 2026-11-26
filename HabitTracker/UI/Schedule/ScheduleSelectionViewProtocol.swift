//
//  ScheduleSelectionViewProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

import Foundation

protocol ScheduleSelectionViewModelProtocol: AnyObject {
    var selectedDays: [Bool] { get }
    func preselect(_ days: [Weekday])
    func toggleDay(at index: Int, isOn: Bool)
    func selectedWeekdays() -> [Weekday]
}
