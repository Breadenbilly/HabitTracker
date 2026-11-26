//
//  UIViewController+Keyboard.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 15.4.2026.
//

import UIKit

extension UIViewController {
    func setupHideKeyboardOnTap() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(hideKeyboard))
        tap.cancelsTouchesInView = false
        tap.delegate = self as? UIGestureRecognizerDelegate
        view.addGestureRecognizer(tap)
    }

    @objc private func hideKeyboard() {
        view.endEditing(true)
    }
}
