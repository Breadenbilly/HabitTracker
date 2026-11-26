//
//  CategorySelectionViewModelProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

import Foundation

protocol CategorySelectionViewModelProtocol: AnyObject {

    // MARK: - Callbacks
    var onChange: (() -> Void)? { get set }
    var onSelectedCategory: ((CategoryVM) -> Void)? { get set }

    // MARK: - Data
    func numberOfRows() -> Int
    func category(at index: Int) -> CategoryVM
    func isSelected(at index: Int) -> Bool

    // MARK: - Actions
    func load()
    func selectCategory(at index: Int)
    func deleteCategory(_ id: UUID)
    func doneTapped()
}
