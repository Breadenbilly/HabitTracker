//
//  AddNewHabitViewModelProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

import Foundation

protocol AddNewHabitViewModelProtocol: AnyObject {

    // MARK: - Callbacks
    var onSelectedDaysChanged: (([Weekday]) -> Void)? { get set }
    var onSelectedCategoryChanged: ((CategoryVM?) -> Void)? { get set }
    var onValidationChanged: ((Bool) -> Void)? { get set }

    // MARK: - State
    var selectedDays: [Weekday] { get }
    var selectedCategory: CategoryVM? { get }
    var selectedEmoji: String? { get }
    var selectedColor: String? { get }
    var title: String { get set }

    // MARK: - Setters
    func setSelectedDays(_ days: [Weekday])
    func setSelectedCategory(_ category: CategoryVM?)
    func setSelectedEmoji(_ emoji: String?)
    func setSelectedColor(_ color: String?)

    // MARK: - Data
    func completedDaysCount(for id: UUID) -> Int
    func prefillForm(with tracker: TrackerVM)

    // MARK: - Actions
    func saveTracker(editingID: UUID?)
}
