//
//  CategorySelectionViewController.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 13.11.2025.
//
import UIKit
import SnapKit

final class CategorySelectionViewController: UIViewController {

    // MARK: - Properties
    private let viewModel: CategorySelectionViewModelProtocol = CategorySelectionViewModel()
    var onCategoryPicked: ((CategoryVM) -> Void)?
    private var addCategoryButtonBottomConstraint: Constraint?

    // MARK: - UI Components
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "Star")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()

    private lazy var label: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Habits and events can be grouped together by meaning", comment: "")
        label.numberOfLines = 2
        label.lineBreakMode = .byWordWrapping
        label.textAlignment = .center
        label.textColor = .label
        return label
    }()

    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        tableView.tableFooterView = UIView()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CategoryTableViewCell.self, forCellReuseIdentifier: CategoryTableViewCell.reuseIdentifier)
        tableView.isScrollEnabled = true
        tableView.backgroundColor = .systemBackground
        return tableView
    }()

    private lazy var addCategoryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("Add category", comment: ""), for: .normal)
        button.backgroundColor = .black
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.addAction(UIAction { [weak self] _ in
            self?.navigationController?.pushViewController(AddNewCategoryController(), animated: true)
        }, for: .touchUpInside)
        return button
    }()

    private lazy var doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("Done", comment: ""), for: .normal)
        button.backgroundColor = .black
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        return button
    }()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = NSLocalizedString("Category", comment: "")
        view.backgroundColor = .systemBackground
        setupConstraints()
        bindViewModel()
        viewModel.load()
        updateEmptyState()

        doneButton.addAction(UIAction { [weak self] _ in
            self?.viewModel.doneTapped()
        }, for: .touchUpInside)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.load()
    }

    // MARK: - Setup
    private func setupConstraints() {
        view.addSubview(imageView)
        view.addSubview(label)
        view.addSubview(doneButton)
        view.addSubview(addCategoryButton)
        view.addSubview(tableView)

        imageView.snp.makeConstraints { make in
            make.height.width.equalTo(80)
            make.centerX.equalTo(view)
            make.top.equalTo(view).inset(346)
        }

        label.snp.makeConstraints { make in
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.leading.trailing.equalTo(view).inset(60)
        }

        doneButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalTo(view).inset(50)
            make.height.equalTo(60)
        }

        addCategoryButton.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.height.equalTo(60)
            addCategoryButtonBottomConstraint = make.bottom.equalTo(doneButton.snp.top).offset(-12).constraint
        }

        tableView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(16)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.bottom.equalTo(addCategoryButton.snp.top).offset(-16)
        }

    }

    // MARK: - Helpers
    private func updateEmptyState() {
        let isEmpty = viewModel.numberOfRows() == 0
        imageView.isHidden = !isEmpty
        label.isHidden = !isEmpty
        tableView.isHidden = isEmpty
        doneButton.isHidden = isEmpty

        if isEmpty {
            addCategoryButtonBottomConstraint?.update(offset: 0)
            addCategoryButton.snp.remakeConstraints { make in
                make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
                make.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
                make.height.equalTo(60)
            }
        } else {
            addCategoryButton.snp.remakeConstraints { make in
                make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
                make.bottom.equalTo(doneButton.snp.top).offset(-12)
                make.height.equalTo(60)
            }
        }
    }

    private func bindViewModel() {
        viewModel.onChange = { [weak self] in
            self?.tableView.reloadData()
            self?.updateEmptyState()
        }

        viewModel.onSelectedCategory = { [weak self] category in
            self?.onCategoryPicked?(category)
            self?.navigationController?.popViewController(animated: true)
        }
    }

    // MARK: - Private Actions
    private func editCategory(_ category: CategoryVM) {
        let vc = AddNewCategoryController(categoryToEdit: category)
        navigationController?.pushViewController(vc, animated: true)
    }

    private func deleteCategory(_ category: CategoryVM) {
        let alert = UIAlertController(
            title: nil,
            message: NSLocalizedString("Delete category?", comment: ""),
            preferredStyle: .actionSheet
        )

        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel))

        alert.addAction(UIAlertAction(title: NSLocalizedString("Delete", comment: ""), style: .destructive) { [weak self] _ in
            self?.viewModel.deleteCategory(category.id)
        })

        present(alert, animated: true)
    }
}
// MARK: - UITableViewDataSource
extension CategorySelectionViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfRows()
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryTableViewCell.reuseIdentifier,
            for: indexPath
        ) as? CategoryTableViewCell else {
            return UITableViewCell()
        }

        let vm = viewModel.category(at: indexPath.row)
        let isSelected = viewModel.isSelected(at: indexPath.row)
        cell.configure(title: vm.title, isSelected: isSelected)
        cell.selectionStyle = .none
        return cell
    }
}

// MARK: - UITableViewDelegate
extension CategorySelectionViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.selectCategory(at: indexPath.row)
    }
    func tableView(_ tableView: UITableView,
                   contextMenuConfigurationForRowAt indexPath: IndexPath,
                   point: CGPoint) -> UIContextMenuConfiguration? {

        let category = viewModel.category(at: indexPath.row)

        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { [weak self] _ in
            guard let self else { return UIMenu() }

            let edit = UIAction(title: NSLocalizedString("Edit", comment: ""), image: UIImage(systemName: "pencil")) { _ in
                self.editCategory(category)
            }

            let delete = UIAction(
                title: NSLocalizedString("Delete", comment: ""),
                image: UIImage(systemName: "trash"),
                attributes: .destructive
            ) { _ in
                self.deleteCategory(category)
            }

            return UIMenu(children: [edit, delete])
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        75
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let count = viewModel.numberOfRows()
        let isFirst = indexPath.row == 0
        let isLast = indexPath.row == count - 1

        var corners: CACornerMask = []
        if isFirst {
            corners.formUnion([.layerMinXMinYCorner, .layerMaxXMinYCorner])
        }
        if isLast {
            corners.formUnion([.layerMinXMaxYCorner, .layerMaxXMaxYCorner])
            cell.separatorInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
        } else {
            cell.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        }

        cell.layer.cornerRadius = (isFirst || isLast) ? 16 : 0
        cell.layer.maskedCorners = corners
        cell.clipsToBounds = true
    }
}
