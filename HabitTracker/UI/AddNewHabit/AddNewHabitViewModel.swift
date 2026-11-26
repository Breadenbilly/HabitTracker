//
//  AddNewHabitViewModel.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.11.2025.
//
import Foundation

final class AddNewHabitViewModel: AddNewHabitViewModelProtocol {

    // MARK: - Callbacks
    var onSelectedDaysChanged: (([Weekday]) -> Void)?
    var onSelectedCategoryChanged: ((CategoryVM?) -> Void)?
    var onValidationChanged: ((Bool) -> Void)?

    // MARK: - State
    private(set) var selectedDays: [Weekday] = [] {
        didSet { onSelectedDaysChanged?(selectedDays); validate() }
    }

    private(set) var selectedCategory: CategoryVM? {
        didSet { onSelectedCategoryChanged?(selectedCategory); validate() }
    }

    private(set) var selectedEmoji: String? {
        didSet { validate() }
    }

    private(set) var selectedColor: String? {
        didSet { validate() }
    }

    var title: String = "" {
        didSet { validate() }
    }

    // MARK: - Setters
    func setSelectedDays(_ days: [Weekday]) {
        selectedDays = days
    }

    func setSelectedCategory(_ category: CategoryVM?) {
        selectedCategory = category
    }

    func setSelectedEmoji(_ emoji: String?) {
        selectedEmoji = emoji
    }

    func setSelectedColor(_ color: String?) {
        selectedColor = color
    }

    // MARK: - Data
    func completedDaysCount(for id: UUID) -> Int {
        RecordStore.shared.completedDaysCount(for: id)
    }

    func prefillForm(with tracker: TrackerVM) {
        title = tracker.title
        setSelectedDays(tracker.schedule)
        setSelectedEmoji(tracker.emoji)
        setSelectedColor(tracker.color)

        if let categoryID = tracker.categoryID,
           let category = CategoryStore.shared.fetchCategory(by: categoryID) {
            setSelectedCategory(category)
        }
    }

    // MARK: - Actions
    func saveTracker(editingID: UUID?) {
        guard let category = selectedCategory,
              let emoji = selectedEmoji,
              let color = selectedColor,
              !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let tracker = TrackerVM(
            id: editingID ?? UUID(),
            title: title.trimmingCharacters(in: .whitespaces),
            emoji: emoji,
            color: color,
            categoryID: category.id,
            schedule: selectedDays
        )

        if editingID != nil {
            TrackerStore.shared.updateTracker(tracker, categoryID: category.id)
        } else {
            TrackerStore.shared.createTracker(tracker, categoryID: category.id)
        }
    }

    // MARK: - Private
    private func validate() {
        let isValid = !title.trimmingCharacters(in: .whitespaces).isEmpty
            && selectedCategory != nil
            && !selectedDays.isEmpty
            && selectedEmoji != nil
            && selectedColor != nil
        onValidationChanged?(isValid)
    }
}
