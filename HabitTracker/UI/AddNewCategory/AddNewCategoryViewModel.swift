//
//  AddNewCategoryViewModel.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 11.12.2025.
//

import Foundation

final class AddNewCategoryViewModel: AddNewCategoryViewModelProtocol {

    // MARK: - Actions
    func createCategory(title: String) {
        let category = CategoryVM(id: UUID(), title: title)
        CategoryStore.shared.createCategory(category)
    }

    func updateCategory(_ category: CategoryVM, newTitle: String) {
        CategoryStore.shared.updateCategory(id: category.id, newTitle: newTitle)
    }
}
