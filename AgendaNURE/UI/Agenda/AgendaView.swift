//
//  AgendaView.swift
//  AgendaNURE
//
//  Created by Maksym Horobets on 30.09.2025.
//

import SwiftUI

struct AgendaView: View {
    @Environment(\.nureManager) var nureManager
    @State private var loadedEntries: [NURE.ScheduleEntry] = []
    
    var body: some View {
        Group {
            if !loadedEntries.isEmpty {
                ScheduleView(schedule: loadedEntries)
            } else {
                ProgressView()
            }
        }
        .task(getEntries)
    }
    
    func getEntries() async {
        let entries = try? await nureManager.getEntries(for: 0)
        loadedEntries = entries ?? []
    }
}

#Preview {
    AgendaView()
}

import UIKit

// MARK: - SwiftUI Wrapper

struct ScheduleView: UIViewControllerRepresentable {
    
    let schedule: [NURE.ScheduleEntry]
    
    init(schedule: [NURE.ScheduleEntry]) {
        self.schedule = schedule
    }
    
    func makeUIViewController(context: Context) -> UIViewController {
        UINavigationController(
            rootViewController: TimetableViewController(schedule: schedule)
        )
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

// MARK: - TimetableViewController

final class TimetableViewController: UIViewController {
    
    private let viewModel: TimetableViewModel
    private var mainView: TimetableMainView = .init()
    
    init(schedule: [NURE.ScheduleEntry]) {
        self.viewModel = TimetableViewModel(schedule: schedule)
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder aDecoder: NSCoder) { nil }
    
    override func loadView() {
        viewModel.initialize()
        view = mainView
        mainView.add(collectionView: viewModel.collection)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.update()
    }
}

// MARK: - TimetableMainView

final class TimetableMainView: UIView {
    
    func add(collectionView: UICollectionView) {
        addSubview(collectionView)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }
}

// MARK: - TimetableViewModel

final class TimetableViewModel {
    
    private var collectionController: CollectionController = .init()
    private let schedule: [NURE.ScheduleEntry]
    
    @MainActor var collection: UICollectionView {
        collectionController.collection
    }
    
    init(schedule: [NURE.ScheduleEntry]) {
        self.schedule = schedule
    }
    
    @MainActor func initialize() {
        collectionController.create(
            scrollDirection: { .horizontal },
            isRelativeTimeZone: { true }
        )
    }
    
    @MainActor func update() {
        let lessons = schedule.map { entry in
            return CompositionalLessonCell.Model(
                identifier: String(entry.id),
                baseIdentifier: 0, // Default value, adjust as needed
                title: entry.subject.brief,
                subtitle: entry.auditorium.name,
                type: entry.type,
                startTime: Date(timeIntervalSince1970: TimeInterval(entry.startedAt)),
                endTime: Date(timeIntervalSince1970: TimeInterval(entry.endedAt)),
                timeZone: .current,
                number: entry.numberPair,
                dummy: false
            )
        }
        
        guard !lessons.isEmpty else {
            var snapshot = NSDiffableDataSourceSnapshot<CollectionModel.Section, [CompositionalLessonCell.Model]>()
            snapshot.deleteAllItems()
            collectionController.dataSource.apply(snapshot, animatingDifferences: false)
            return
        }
        
        let calendar = Calendar.current
        let firstDate = calendar.startOfDay(for: lessons.min(by: { $0.startTime < $1.startTime })!.startTime)
        let lastEventDate = calendar.startOfDay(for: lessons.max(by: { $0.startTime < $1.startTime })!.startTime)
        let lastDate = calendar.date(byAdding: .day, value: 5, to: lastEventDate)!

        var allDays: [Date] = []
        var currentDate = firstDate
        while currentDate <= lastDate {
            allDays.append(currentDate)
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        let allPairNumbers = lessons.map(\.number)
        let minPair = allPairNumbers.min() ?? 1
        let maxPair = allPairNumbers.max() ?? 5
        let pairRange = minPair...maxPair
        
        let groupedByDay = Dictionary(grouping: lessons, by: { calendar.startOfDay(for: $0.startTime) })
        
        let sections = allDays.map { day -> CollectionModel.Section in
            let lessonsForDay = groupedByDay[day] ?? []
            
            let cellModels = pairRange.map { pairNumber -> [CompositionalLessonCell.Model] in
                let lessonsForPair = lessonsForDay.filter { $0.number == pairNumber }
                
                if lessonsForPair.isEmpty {
                    return [
                        CompositionalLessonCell.Model(
                            identifier: UUID().uuidString,
                            baseIdentifier: 0, title: "", subtitle: "", type: "",
                            startTime: day, endTime: day,
                            timeZone: .current,
                            number: pairNumber,
                            dummy: true
                        )
                    ]
                } else {
                    return lessonsForPair
                }
            }
            return CollectionModel.Section(cellModels: cellModels)
        }
        
        let model = CollectionModel(sections: sections)
        
        var snapshot = NSDiffableDataSourceSnapshot<CollectionModel.Section, [CompositionalLessonCell.Model]>()
        snapshot.appendSections(model.sections)
        model.sections.forEach { section in
            snapshot.appendItems(section.cellModels, toSection: section)
        }
        
        collectionController.dataSource.apply(snapshot, animatingDifferences: false)
    }
}

extension TimetableViewModel {
    
    struct CollectionModel {
        
        let sections: [Section]
        
        struct Section: nonisolated Hashable {
            let cellModels: [[CompositionalLessonCell.Model]]
        }
    }
}

// MARK: - CollectionController

extension TimetableViewModel {
    
    @MainActor final class CollectionController {
        
        private let itemSpacing: CGFloat = 4.0
        private let headerHeight: CGFloat = 44.0
        
        private(set) var collection: UICollectionView!
        private(set) var dataSource: UICollectionViewDiffableDataSource<TimetableViewModel.CollectionModel.Section, [CompositionalLessonCell.Model]>!
        
        func create(
            scrollDirection: @escaping () -> UICollectionView.ScrollDirection,
            isRelativeTimeZone: @escaping () -> Bool
        ) {
            var dataSource: UICollectionViewDiffableDataSource<CollectionModel.Section, [CompositionalLessonCell.Model]>!
            let layout = makeLayout(scrollDirection: scrollDirection, dataSource: { dataSource })
            
            layout.register(SectionBackgroundDecorationView.self, forDecorationViewOfKind: SectionBackgroundDecorationView.elementKind)

            collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
            let registration = UICollectionView.CellRegistration<
            CompositionalLessonCell, [CompositionalLessonCell.Model]
            > { cell, _, item in
                
                let formatter = Formatters.timeFormatter
                formatter.timeZone = isRelativeTimeZone() ? .current : item.first?.timeZone
                
                cell.configure(
                    with: item,
                    shouldDisplayHint: scrollDirection() == .horizontal,
                    formatter: formatter,
                    onTap: { _, model in
                        print("Tapped on lesson: \(model.title)")
                    }
                )
            }
            
            dataSource = .init(collectionView: collection) { collectionView, indexPath, item in
                collectionView.dequeueConfiguredReusableCell(using: registration, for: indexPath, item: item)
            }
            
            let dayHeaderRegistration = UICollectionView.SupplementaryRegistration<DayColumnHeaderView>(
                elementKind: DayColumnHeaderView.identifier
            ) { [weak dataSource] view, _, indexPath in
                if let model = dataSource?.itemIdentifier(for: indexPath)?.first {
                    let formatter = scrollDirection() == .vertical ? Formatters.verticalDate : Formatters.horizontalDate
                    formatter.timeZone = isRelativeTimeZone() ? .current : model.timeZone
                    
                    view.configure(
                        title: formatter.string(from: model.startTime),
                        isCurrentDay: Calendar.current.isDateInToday(model.startTime)
                    )
                }
            }
            
            dataSource.supplementaryViewProvider = { collectionView, kind, indexPath in
                switch kind {
                case DayColumnHeaderView.identifier:
                    return collectionView.dequeueConfiguredReusableSupplementary(using: dayHeaderRegistration, for: indexPath)
                default:
                    return nil
                }
            }
            
            self.dataSource = dataSource
        }
        
        private func makeLayout(
            scrollDirection: @escaping () -> UICollectionView.ScrollDirection,
            dataSource: @escaping () -> UICollectionViewDiffableDataSource<CollectionModel.Section, [CompositionalLessonCell.Model]>
        ) -> UICollectionViewCompositionalLayout {
            let configuration = UICollectionViewCompositionalLayoutConfiguration()
            configuration.scrollDirection = scrollDirection()
            configuration.interSectionSpacing = itemSpacing
            
            return .init(sectionProvider: { sectionIndex, environment in
                
                let snapshot = dataSource().snapshot()
                guard sectionIndex < snapshot.sectionIdentifiers.count else { return nil }
                
                let section = snapshot.sectionIdentifiers[sectionIndex]
                
                return self.makeHorizontalSection(
                    section,
                    environment: environment
                )
                
            }, configuration: configuration)
        }
        
        private func makeHorizontalSection(
            _ section: CollectionModel.Section,
            environment: NSCollectionLayoutEnvironment
        ) -> NSCollectionLayoutSection {
            
            let maxNumberOfPairs = section.cellModels.count
            
            let itemHeight = 1.0 / CGFloat(maxNumberOfPairs > 0 ? maxNumberOfPairs : 1)
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .fractionalHeight(itemHeight)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .absolute(150.0),
                heightDimension: .fractionalHeight(1.0)
            )
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])
            group.interItemSpacing = .fixed(itemSpacing)
            
            // --- CHANGE 1: Use a fixed inset to push the cells down below the header ---
            group.contentInsets = NSDirectionalEdgeInsets(
                top: headerHeight + itemSpacing, // Header height + padding
                leading: 0,
                bottom: 0,
                trailing: 0
            )
            
            let header = NSCollectionLayoutBoundarySupplementaryItem(
                layoutSize: NSCollectionLayoutSize(
                    widthDimension: .absolute(150.0),
                    heightDimension: .absolute(headerHeight)
                ),
                elementKind: DayColumnHeaderView.identifier,
                alignment: .top
            )
            
            let compositionalSection = NSCollectionLayoutSection(group: group)
            compositionalSection.boundarySupplementaryItems = [header]
            
            let backgroundItem = NSCollectionLayoutDecorationItem.background(
                elementKind: SectionBackgroundDecorationView.elementKind
            )
            
            // --- CHANGE 2: Add an inset to the background to also push it down ---
            backgroundItem.contentInsets = NSDirectionalEdgeInsets(
                top: headerHeight + itemSpacing, // Match the group's inset
                leading: 0,
                bottom: 0,
                trailing: 0
            )
            
            compositionalSection.decorationItems = [backgroundItem]
            
            return compositionalSection
        }
    }
}

// MARK: - LessonCollectionViewCell

final class CompositionalLessonCell: UICollectionViewCell {
    
    private var cells: [LessonCell] = []
    private let stackView: UIStackView
    
    override init(frame: CGRect) {
        
        self.stackView = UIStackView()
        self.stackView.axis = .horizontal
        self.stackView.spacing = 4
        self.stackView.distribution = .fillEqually
        
        super.init(frame: frame)
        
        contentView.addSubview(stackView)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }
    

    override func prepareForReuse() {
        super.prepareForReuse()
        cells.removeAll()
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        accessibilityElements = []
    }
    
    func configure(
        with models: [Model],
        shouldDisplayHint: Bool,
        formatter: DateFormatter,
        onTap: ((_ cell: CompositionalLessonCell.LessonCell, _ model: CompositionalLessonCell.Model) -> Void)?
    ) {
        stackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let visibleModels = models.filter { !$0.dummy }
        
        for model in visibleModels {
            let cell = LessonCell()
            cell.configure(with: model, shouldDisplayHint: shouldDisplayHint, formatter: formatter)
            cell.onTap = onTap
            cells.append(cell)
            stackView.addArrangedSubview(cell)
        }
        
        self.backgroundColor = .clear
        
        accessibilityElements = cells
        accessibilityTraits = .none
    }
    
    final class LessonCell: UIView {
        
        private let title: UILabel
        private let subtitle: UILabel
        private let hint: UILabel
        private let decorationView: UIView
        
        private var model: Model?
        
        var onTap: ((_ cell: CompositionalLessonCell.LessonCell, _ model: CompositionalLessonCell.Model) -> Void)?
        
        override init(frame: CGRect) {
            title = .init(frame: .zero)
            title.adjustsFontForContentSizeCategory = true
            title.font = .preferredFont(forTextStyle: .headline)
            title.isAccessibilityElement = false
            
            subtitle = .init(frame: .zero)
            subtitle.adjustsFontForContentSizeCategory = true
            subtitle.font = .preferredFont(forTextStyle: .subheadline)
            subtitle.isAccessibilityElement = false
            
            hint = .init(frame: .zero)
            hint.adjustsFontForContentSizeCategory = true
            hint.numberOfLines = 2
            hint.font = .preferredFont(forTextStyle: .caption2)
            hint.isAccessibilityElement = false
            
            decorationView = UIView()
            decorationView.layer.cornerRadius = 2
            
            super.init(frame: frame)
            
            layer.cornerRadius = 4
            
            let stackView = UIStackView(arrangedSubviews: [title, subtitle, hint, UIView()])
            stackView.axis = .vertical
            stackView.spacing = 4
            
            let rootStackView = UIStackView(arrangedSubviews: [decorationView, stackView])
            rootStackView.axis = .horizontal
            rootStackView.spacing = 4
            
            addSubview(rootStackView)
            rootStackView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                decorationView.widthAnchor.constraint(equalToConstant: 4),
                
                rootStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 4),
                rootStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -4),
                rootStackView.topAnchor.constraint(equalTo: topAnchor, constant: 4),
                rootStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4)
            ])
            
            let tapGestureRecognizer = UITapGestureRecognizer()
            let longPressGestureRecognizer = UILongPressGestureRecognizer()
            
            addGestureRecognizer(tapGestureRecognizer)
            addGestureRecognizer(longPressGestureRecognizer)
            
            tapGestureRecognizer.addTarget(self, action: #selector(tapGestureRecognizerTapped))
            longPressGestureRecognizer.addTarget(self, action: #selector(longPressGestureRecognizerTapped))
        }
        
        @available(*, unavailable)
        required init?(coder: NSCoder) { nil }
        
        func configure(with model: Model, shouldDisplayHint: Bool, formatter: DateFormatter) {
            guard !model.dummy else {
                self.isHidden = true
                return
            }
            self.isHidden = false
            self.model = model
            title.text = model.title
            subtitle.text = model.subtitle
            
            if shouldDisplayHint {
                hint.text = String(
                    format: "%@-%@",
                    formatter.string(from: model.startTime),
                    formatter.string(from: model.endTime)
                )
            }
            
            isAccessibilityElement = !model.dummy
            accessibilityHint = "Double-tap for more information"
            accessibilityTraits = .button
            accessibilityLabel = [title.text, subtitle.text, hint.text].compactMap(\.self).joined(separator: ". ")
            accessibilityValue = model.type
            
            switch model.baseIdentifier {
            case 0...2:
                backgroundColor = .systemYellow.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemYellow
                
            case 10...12:
                backgroundColor = .systemGreen.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemGreen
                
            case 20...24:
                backgroundColor = .systemPurple.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemPurple
                
            case 40...41:
                backgroundColor = .systemPink.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemPink
                
            case 50...55:
                backgroundColor = .systemBlue.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemBlue
                
            case 60...65:
                backgroundColor = .systemPink.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemPink
                
            default:
                backgroundColor = .systemGray.withAlphaComponent(0.35)
                decorationView.backgroundColor = .systemGray
            }
        }
        
        @objc private func tapGestureRecognizerTapped() {
            guard model?.dummy == false else { return }
            UIView.animate(withDuration: 0.15, animations: {
                self.backgroundColor = self.backgroundColor?.withAlphaComponent(1.0)
            }, completion: { [weak self] _ in
                guard let self else { return }
                if let model = self.model {
                    self.onTap?(self, model)
                }
                
                UIView.animate(withDuration: 0.15) {
                    self.backgroundColor = self.backgroundColor?.withAlphaComponent(0.35)
                }
            })
        }
        
        @objc private func longPressGestureRecognizerTapped() {
            guard model?.dummy == false else { return }
            UIView.animate(withDuration: 0.2) {
                self.backgroundColor = self.backgroundColor?.withAlphaComponent(1.0)
            }
        }
    }
}

extension CompositionalLessonCell {
    struct Model: nonisolated Hashable {
        let identifier: String
        let baseIdentifier: Int64
        let title: String
        let subtitle: String
        let type: String
        let startTime: Date
        let endTime: Date
        let timeZone: TimeZone
        let number: Int
        let dummy: Bool
    }
}
