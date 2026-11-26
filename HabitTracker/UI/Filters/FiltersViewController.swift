//
//  FiltersViewController.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 20.3.2026.
//


import UIKit
import SnapKit

final class FiltersViewController: UIViewController {

    // MARK: - Properties
    var selectedFilter: TrackerFilter = .today
    var onFilterSelected: ((TrackerFilter) -> Void)?

    // MARK: - UI Components
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .insetGrouped)
        tv.dataSource = self
        tv.delegate = self
        tv.backgroundColor = .systemBackground
        tv.register(FiltersViewCell.self, forCellReuseIdentifier: FiltersViewCell.reuseIdentifier)
        return tv
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

    // MARK: - Setup
    private func setupUI() {
        title = NSLocalizedString("Filters", comment: "")
        navigationItem.largeTitleDisplayMode = .never
        view.backgroundColor = .systemBackground
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
    }
}

// MARK: - UITableViewDataSource
extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        TrackerFilter.allCases.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: FiltersViewCell.reuseIdentifier,
            for: indexPath
        ) as! FiltersViewCell
        let filter = TrackerFilter.allCases[indexPath.row]
        cell.configure(title: filter.title, isSelected: filter == selectedFilter)
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - UITableViewDelegate
extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedFilter = TrackerFilter.allCases[indexPath.row]
        tableView.reloadData()
        onFilterSelected?(selectedFilter)
        dismiss(animated: true)
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }
}
