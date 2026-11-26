//
//  TabBarViewController.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 31.10.2025.
//

import UIKit

final class TabBarViewController: UITabBarController {

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        showOnboardingIfNeeded()
    }

    // MARK: - Setup

    private func setupView() {
        let trackerViewController = TrackerViewController()
        let statisticsViewController = StatisticsViewController()

        let trackerNavigationController = UINavigationController(rootViewController: trackerViewController)
        let statisticsNavigationController = UINavigationController(rootViewController: statisticsViewController)

        trackerNavigationController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("Trackers", comment: ""),
            image: UIImage(systemName: "record.circle.fill"),
            tag: 0
        )
        statisticsNavigationController.tabBarItem = UITabBarItem(
            title: NSLocalizedString("Statistics", comment: ""),
            image: UIImage(systemName: "hare.fill"),
            tag: 1
        )

        viewControllers = [trackerNavigationController, statisticsNavigationController]
    }

    // MARK: - Private

    private func showOnboardingIfNeeded() {
        guard !UserDefaults.standard.bool(forKey: "hasSeenOnboarding") else { return }
        let onboardingContainer = OnboardingContainer()
        onboardingContainer.modalPresentationStyle = .fullScreen
        present(onboardingContainer, animated: true)
    }
}
