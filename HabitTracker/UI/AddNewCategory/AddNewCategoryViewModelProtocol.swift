//
//  AddNewCategoryViewModelProtocol.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 2.4.2026.
//

import Foundation

protocol AddNewCategoryViewModelProtocol: AnyObject {
    func createCategory(title: String)
    func updateCategory(_ category: CategoryVM, newTitle: String)
}
