//
//  StatisticsViewController.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 31.10.2025.
//

import SnapKit
import UIKit

final class StatisticsViewController: UIViewController {

    // MARK: - Properties
    var viewModel: StatisticsViewModelProtocol = StatisticsViewModel()

    // MARK: - UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Statistics", comment: "")
        label.font = .systemFont(ofSize: 34, weight: .bold)
        return label
    }()

    private let placeholderImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "CryingFace")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private let placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Nothing to analyse yet", comment: "")
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textAlignment = .center
        return label
    }()

    private lazy var placeholderStackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [placeholderImageView, placeholderLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8
        return stack
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(StatisticsCollectionViewCell.self, forCellWithReuseIdentifier: StatisticsCollectionViewCell.reuseId)
        return collectionView
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateState()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        collectionView.reloadData()
        updateState()
    }

    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground

        view.addSubview(titleLabel)
        view.addSubview(placeholderStackView)
        view.addSubview(collectionView)

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.equalToSuperview().offset(16)
        }

        collectionView.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(77)
            make.leading.trailing.bottom.equalToSuperview()
        }

        placeholderStackView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(20)
        }

        placeholderImageView.snp.makeConstraints { make in
            make.width.height.equalTo(80)
        }
    }

    // MARK: - Helpers
    private func updateState() {
        placeholderStackView.isHidden = viewModel.hasStatistics()
        collectionView.isHidden = !viewModel.hasStatistics()
    }
}
// MARK: - UICollectionViewDataSource
extension StatisticsViewController: UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.statistics().count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: StatisticsCollectionViewCell.reuseId,
            for: indexPath
        ) as? StatisticsCollectionViewCell else {
            return UICollectionViewCell()
        }

        let item = viewModel.statistics()[indexPath.item]
        cell.configure(value: item.value, title: item.title)
        return cell
    }
}
// MARK: - UICollectionViewDelegateFlowLayout
extension StatisticsViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let width = collectionView.bounds.width - 32
        return CGSize(width: width, height: 90)
    }
}
