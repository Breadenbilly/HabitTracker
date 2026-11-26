//
//  AddNewHabitViewController.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 31.10.2025.
//


import UIKit
import SnapKit

final class AddNewHabitViewController: UIViewController {

    // MARK: - Properties
    var editingTracker: TrackerVM?
    var onTrackerCreated: (() -> Void)?

    private var didApplyInitialSelection = false
    private var selectedEmojiIndexPath: IndexPath?
    private var selectedColorIndexPath: IndexPath?

    private var errorLabelHeightConstraint: Constraint?
    private var daysCountLabelHeightConstraint: Constraint?
    private var daysCountLabelTopConstraint: Constraint?

    private let viewModel: AddNewHabitViewModelProtocol = AddNewHabitViewModel()

    let colors = ["#FD4C49", "#FF881E", "#007BFA", "#6E44FE", "#33CF69", "#E66DD4",
                  "#F9D4D4", "#34A7FE", "#46E69D", "#35347C", "#FF674D", "#FF99CC",
                  "#F6C48B", "#7994F5", "#832CF1", "#AD56DA", "#8D72E6", "#2FD058"]

    let emojis = ["🙂","😻","🌺","🐶","❤️","😱","😇","😡","🥶","🤔","🙌","🍔","🥦","🏓","🥇","🎸","🏝","😪"]

    // MARK: - UI Components

    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        return scrollView
    }()

    private lazy var daysCountLabel: UILabel = {
        let label = UILabel()
        label.text = ""
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 32, weight: .bold)
        return label
    }()

    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = NSLocalizedString("Type tracker's name", comment: "")
        textField.borderStyle = .none
        textField.backgroundColor = .clear
        textField.clearButtonMode = .whileEditing
        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        return textField
    }()

    private lazy var textFieldView: UIView = {
        let view = UIView()
        view.backgroundColor = .grayBackground.withAlphaComponent(0.3)
        view.layer.cornerRadius = 16
        return view
    }()

    private lazy var errorLabel: UILabel = {
        let errorLabel = UILabel()
        errorLabel.textColor = .red
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center
        errorLabel.isHidden = true
        errorLabel.text = NSLocalizedString("Too many symbols", comment: "")
        return errorLabel
    }()

    private lazy var separator: UIView = {
        let separator = UIView()
        separator.backgroundColor = .separator
        return separator
    }()

    // MARK: - Category Stack

    private lazy var categoryLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Category", comment: "")
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .label
        return label
    }()

    private lazy var categoryValueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .grayFontTextEditor
        label.textAlignment = .right
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    private lazy var categoryVerticalStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.distribution = .fillEqually
        stackView.alignment = .leading
        return stackView
    }()

    private lazy var categoryImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        imageView.clipsToBounds = true
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.tintColor = .grayFontTextEditor
        return imageView
    }()

    private lazy var categoryFinalStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fillProportionally
        stackView.alignment = .fill
        return stackView
    }()

    // MARK: - Schedule Stack

    private lazy var scheduleLabel: UILabel = {
        let label = UILabel()
        label.text = NSLocalizedString("Schedule", comment: "")
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .label
        return label
    }()

    private lazy var scheduleValueLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .regular)
        label.textColor = .grayFontTextEditor
        label.textAlignment = .right
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    private lazy var scheduleLabelStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 4
        stackView.distribution = .fillEqually
        stackView.alignment = .leading
        return stackView
    }()

    private lazy var scheduleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .center
        imageView.clipsToBounds = true
        imageView.image = UIImage(systemName: "chevron.right")
        imageView.tintColor = .grayFontTextEditor
        return imageView
    }()

    private lazy var scheduleFinalStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 16
        stackView.distribution = .fillProportionally
        stackView.alignment = .fill
        return stackView
    }()

    // MARK: - Emoji Collection

    private(set) lazy var emojiCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 5
        layout.minimumLineSpacing = 8
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.isScrollEnabled = false
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.allowsMultipleSelection = false
        collectionView.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.reuseIdentifier)
        collectionView.register(
            CollectionViewHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: CollectionViewHeader.reuseIdentifier
        )
        return collectionView
    }()

    // MARK: - Color Collection

    private(set) lazy var colorCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 5
        layout.minimumLineSpacing = 8
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.isScrollEnabled = false
        collectionView.backgroundColor = .clear
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.allowsMultipleSelection = false
        collectionView.register(ColorCell.self, forCellWithReuseIdentifier: ColorCell.reuseIdentifier)
        collectionView.register(
            CollectionViewHeader.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: CollectionViewHeader.reuseIdentifier
        )
        return collectionView
    }()

    // MARK: - Bottom Stack

    private lazy var finalStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.backgroundColor = .grayBackground.withAlphaComponent(0.3)
        stackView.layer.cornerRadius = 16
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.isLayoutMarginsRelativeArrangement = true
        stackView.layoutMargins = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        return stackView
    }()

    private lazy var cancelButton: UIButton = {
        let button = UIButton()
        button.setTitle(NSLocalizedString("Cancel", comment: ""), for: .normal)
        button.setTitleColor(.systemRed, for: .normal)
        button.backgroundColor = .white
        button.layer.cornerRadius = 16
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.systemRed.cgColor
        return button
    }()

    private lazy var createButton: UIButton = {
        let button = UIButton()
        button.setTitle(NSLocalizedString("Create", comment: ""), for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.backgroundColor = .systemGray
        button.isEnabled = false
        button.addTarget(self, action: #selector(createButtonTapped), for: .touchUpInside)
        return button
    }()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        textField.delegate = self
        title = NSLocalizedString("New habit", comment: "")
        navigationItem.largeTitleDisplayMode = .never

        setupConstraints()
        setupGestures()
        bindViewModel()

        updateScheduleLabel(selectedDays: [])
        updateCategoryLabel(selectedCategory: nil)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)

        if let tracker = editingTracker {
            title = NSLocalizedString("Edit habit", comment: "")
            createButton.setTitle(NSLocalizedString("Save", comment: ""), for: .normal)
            prefillForm(with: tracker)
            daysCountLabel.isHidden = false
            daysCountLabelHeightConstraint?.deactivate()
            let days = viewModel.completedDaysCount(for: tracker.id)
            daysCountLabel.text = String(format: NSLocalizedString("days_count", comment: ""), days)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didApplyInitialSelection, editingTracker != nil else { return }
        didApplyInitialSelection = true

        if let emojiIndexPath = selectedEmojiIndexPath {
            emojiCollectionView.selectItem(at: emojiIndexPath, animated: false, scrollPosition: [])
        }
        if let colorIndexPath = selectedColorIndexPath {
            colorCollectionView.selectItem(at: colorIndexPath, animated: false, scrollPosition: [])
        }
    }

    // MARK: - Setup

    private func bindViewModel() {
        viewModel.onSelectedDaysChanged = { [weak self] days in
            self?.updateScheduleLabel(selectedDays: days)
        }
        viewModel.onSelectedCategoryChanged = { [weak self] category in
            self?.updateCategoryLabel(selectedCategory: category)
        }
        viewModel.onValidationChanged = { [weak self] isValid in
            self?.createButton.isEnabled = isValid
            self?.createButton.backgroundColor = isValid ? .label : .systemGray
        }
    }

    private func setupGestures() {
        categoryFinalStackView.isUserInteractionEnabled = true
        let categoryTap = UITapGestureRecognizer(target: self, action: #selector(categoryTapped))
        categoryFinalStackView.addGestureRecognizer(categoryTap)

        scheduleLabelStackView.isUserInteractionEnabled = true
        let scheduleTap = UITapGestureRecognizer(target: self, action: #selector(scheduleTapped))
        scheduleLabelStackView.addGestureRecognizer(scheduleTap)

        setupHideKeyboardOnTap()
    }

    private func setupConstraints() {
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalTo(view)
        }

        scrollView.contentLayoutGuide.snp.makeConstraints { make in
            make.width.equalTo(scrollView.frameLayoutGuide)
        }

        scrollView.addSubview(daysCountLabel)
        daysCountLabel.snp.makeConstraints { make in
            daysCountLabelTopConstraint = make.top.equalTo(scrollView.contentLayoutGuide.snp.top).offset(0).constraint
            make.centerX.equalTo(scrollView.contentLayoutGuide)
            daysCountLabelHeightConstraint = make.height.equalTo(0).constraint
        }

        scrollView.addSubview(textFieldView)
        textFieldView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(16)
            make.top.equalTo(daysCountLabel.snp.bottom).offset(24)
            make.height.equalTo(75)
        }

        textFieldView.addSubview(textField)
        textField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(textFieldView).inset(16)
            make.centerY.equalTo(textFieldView)
        }

        scrollView.addSubview(errorLabel)
        errorLabel.snp.makeConstraints { make in
            make.top.equalTo(textFieldView.snp.bottom).offset(8)
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(28)
            errorLabelHeightConstraint = make.height.equalTo(0).constraint
        }

        scrollView.addSubview(finalStackView)
        finalStackView.snp.makeConstraints { make in
            make.top.equalTo(errorLabel.snp.bottom).offset(16)
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(16)
            make.height.equalTo(150)
        }

        categoryVerticalStackView.addArrangedSubview(categoryLabel)
        categoryVerticalStackView.addArrangedSubview(categoryValueLabel)
        categoryFinalStackView.addArrangedSubview(categoryVerticalStackView)
        categoryFinalStackView.addArrangedSubview(categoryImageView)

        categoryImageView.snp.makeConstraints { make in
            make.width.equalTo(24)
        }
        categoryValueLabel.snp.makeConstraints { make in
            make.top.equalTo(categoryLabel).offset(24)
        }

        scheduleLabelStackView.addArrangedSubview(scheduleLabel)
        scheduleLabelStackView.addArrangedSubview(scheduleValueLabel)
        scheduleFinalStackView.addArrangedSubview(scheduleLabelStackView)
        scheduleFinalStackView.addArrangedSubview(scheduleImageView)

        scheduleImageView.snp.makeConstraints { make in
            make.width.equalTo(24)

        }
        scheduleValueLabel.snp.makeConstraints { make in
            make.top.equalTo(scheduleLabel).offset(24)
        }

        finalStackView.addArrangedSubview(categoryFinalStackView)
        finalStackView.addArrangedSubview(scheduleFinalStackView)
        finalStackView.addSubview(separator)

        separator.snp.makeConstraints { make in
            make.centerY.equalTo(finalStackView)
            make.height.equalTo(1)
            make.leading.trailing.equalTo(finalStackView).inset(16)
        }

        scrollView.addSubview(emojiCollectionView)
        emojiCollectionView.snp.makeConstraints { make in
            make.top.equalTo(finalStackView.snp.bottom).offset(24)
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(18)
            make.height.equalTo(230)
        }

        scrollView.addSubview(colorCollectionView)
        colorCollectionView.snp.makeConstraints { make in
            make.top.equalTo(emojiCollectionView.snp.bottom).offset(24)
            make.leading.trailing.equalTo(scrollView.contentLayoutGuide).inset(18)
            make.height.equalTo(230)
        }

        scrollView.addSubview(cancelButton)
        scrollView.addSubview(createButton)

        cancelButton.snp.makeConstraints { make in
            make.top.equalTo(colorCollectionView.snp.bottom).offset(16)
            make.bottom.equalTo(scrollView.contentLayoutGuide).inset(34)
            make.leading.equalTo(scrollView.contentLayoutGuide).inset(20)
            make.height.equalTo(60)
        }

        createButton.snp.makeConstraints { make in
            make.trailing.equalTo(scrollView.frameLayoutGuide).inset(20)
            make.bottom.equalTo(scrollView.contentLayoutGuide).inset(34)
            make.top.equalTo(colorCollectionView.snp.bottom).offset(16)
            make.leading.equalTo(cancelButton.snp.trailing).offset(8)
            make.width.equalTo(cancelButton)
            make.height.equalTo(60)
        }
    }

    // MARK: - Actions

    @objc private func categoryTapped() {
        let vc = CategorySelectionViewController()
        vc.onCategoryPicked = { [weak self] category in
            self?.viewModel.setSelectedCategory(category)
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func scheduleTapped() {
        let vc = ScheduleSelectionViewController()
        vc.preselectedDays = viewModel.selectedDays
        vc.onDone = { [weak self] days in
            self?.viewModel.setSelectedDays(days)
        }
        navigationController?.pushViewController(vc, animated: true)
    }

    @objc private func cancelButtonTapped() {
        dismiss(animated: true)
    }

    @objc private func createButtonTapped() {
        viewModel.title = textField.text?.trimmingCharacters(in: .whitespaces) ?? ""
        viewModel.saveTracker(editingID: editingTracker?.id)
        dismiss(animated: true) { [weak self] in
            self?.onTrackerCreated?()
        }
    }

    @objc private func textFieldDidChange() {
        viewModel.title = textField.text ?? ""
        if (textField.text ?? "").count <= 38 {
            setErrorVisible(false)
        }
    }

    // MARK: - Helpers

    private func setErrorVisible(_ isVisible: Bool) {
        errorLabel.isHidden = !isVisible
        if isVisible {
            errorLabelHeightConstraint?.deactivate()
        } else {
            errorLabelHeightConstraint?.activate()
        }
        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }

    private func updateScheduleLabel(selectedDays: [Weekday]) {
        if selectedDays.isEmpty {
            scheduleValueLabel.text = nil
            scheduleValueLabel.isHidden = true
            scheduleLabelStackView.removeArrangedSubview(scheduleValueLabel)
        } else {
            if selectedDays.count == Weekday.allCases.count {
                scheduleValueLabel.text = NSLocalizedString("Every day", comment: "")
            } else {
                scheduleValueLabel.text = selectedDays
                    .sorted { $0.rawValue < $1.rawValue }
                    .map { $0.shortTitle }
                    .joined(separator: ", ")
            }
            scheduleLabelStackView.insertArrangedSubview(scheduleValueLabel, at: 1)
            scheduleValueLabel.isHidden = false
        }
    }

    private func updateCategoryLabel(selectedCategory: CategoryVM?) {
        categoryValueLabel.text = selectedCategory?.title
        categoryValueLabel.isHidden = (selectedCategory == nil)
    }

    private func prefillForm(with tracker: TrackerVM) {
        viewModel.prefillForm(with: tracker)
        textField.text = viewModel.title

        if let emojiIndex = emojis.firstIndex(of: tracker.emoji) {
            selectedEmojiIndexPath = IndexPath(item: emojiIndex, section: 0)
        }
        if let colorIndex = colors.firstIndex(of: tracker.color) {
            selectedColorIndexPath = IndexPath(item: colorIndex, section: 0)
        }
    }
}

// MARK: - UITextFieldDelegate
extension AddNewHabitViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField,
                   shouldChangeCharactersIn range: NSRange,
                   replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        let updatedText = (currentText as NSString).replacingCharacters(in: range, with: string)
        if updatedText.count > 38 {
            setErrorVisible(true)
            return false
        } else {
            setErrorVisible(false)
            return true
        }
    }
}

// MARK: - UICollectionViewDataSource & UICollectionViewDelegateFlowLayout
extension AddNewHabitViewController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    // размер хедера (либо 28 для цвета или эмодзи либо никакой)
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        guard collectionView === emojiCollectionView || collectionView === colorCollectionView else { return .zero }
        return CGSize(width: collectionView.bounds.width, height: 28)
    }
    // создает элемент для коллеции  либо хедер либо футер. сначала выбираем что создаем. потом для какой коллекции какой хедер. Возвращаем пустой реюзабл вью если не проходит ни одну из идентификаций
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {

        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }

        let header = collectionView.dequeueReusableSupplementaryView(
            ofKind: kind,
            withReuseIdentifier: "CollectionViewHeader",
            for: indexPath
        ) as! CollectionViewHeader

        let title: String
        if collectionView === emojiCollectionView {
            title = "Emoji"
        } else {
            title = NSLocalizedString("Color", comment: "")
        }

        header.configure(title: title)
        return header
    }
// отступ для коллеции. в нашем случае един для всего
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        UIEdgeInsets(top: 24, left: 10, bottom: 0, right: 10)
    }
// размер каждой ячейки
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: 52, height: 52)
    }
// количество ячеек в коллекциях. Можно улучшить. как?
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView === emojiCollectionView {
            return emojis.count
        } else if collectionView === colorCollectionView {
            return colors.count
        } else {fatalError("Unexpected collectionView") }
    }
// выбор ячейки из созданной
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView === emojiCollectionView {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCell.reuseIdentifier,
                for: indexPath
            ) as! EmojiCell
            let emoji = emojis[indexPath.item]
            cell.configure(with: emoji)
            return cell
        } else if collectionView === colorCollectionView {
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ColorCell.reuseIdentifier,
                for: indexPath
            ) as! ColorCell
            let color = colors[indexPath.item]

            cell.configure(with: color)
            return cell
        }
        else { fatalError("Unexpected collectionView")}
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView === emojiCollectionView {
            selectedEmojiIndexPath = indexPath
            viewModel.setSelectedEmoji(emojis[indexPath.item])
        } else if collectionView === colorCollectionView {
            selectedColorIndexPath = indexPath
            viewModel.setSelectedColor(colors[indexPath.item])
        } else {
            fatalError("Unexpected collectionView")
        }
    }
}
extension AddNewHabitViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        return !(touch.view is UITextField || touch.view is UITextView)
    }
}

