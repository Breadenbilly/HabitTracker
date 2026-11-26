//
//  TrackerStore.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 12.11.2025.
//

import CoreData

final class TrackerStore: NSObject, NSFetchedResultsControllerDelegate {

    static let shared = TrackerStore()
    private override init() {}

    var onDataChanged: (() -> Void)?

    var currentDate: Date = Date()

    private var activeFilter: TrackerFilter = .all
    private var filterDate: Date = Date()
    private var searchText: String = ""

    private var context: NSManagedObjectContext {
        CoreDataManager.shared.persistentContainer.viewContext
    }

    lazy var fetchedResultsController: NSFetchedResultsController<TrackerCD> = {

        let fetchRequest: NSFetchRequest<TrackerCD> = TrackerCD.fetchRequest()

        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "isPinned", ascending: false),
            NSSortDescriptor(key: "category.title", ascending: true),
            NSSortDescriptor(key: "title", ascending: true)
        ]

        let frc = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: "sectionIdentifier",
            cacheName: nil
        )
        frc.delegate = self

        do {
            try frc.performFetch()
        } catch {
            print("TrackerStore: failed to fetch — \(error.localizedDescription)")
        }
        return frc
    }()

//    //Эта функция не используется нигде!!!
//    func applyWeekdayFilter(weekday: Int) {
//        fetchedResultsController.fetchRequest.predicate = NSPredicate(format: "schedule = %@", weekday as CVarArg )
//        do {
//            try fetchedResultsController.performFetch()
//        } catch {
//            print("TrackerStore: failed to fetch — \(error.localizedDescription)")
//        }
//
//    }

    func fetchTrackers() -> [TrackerVM] {
        fetchedResultsController.fetchedObjects?.compactMap { trackerCD in
            guard let id = trackerCD.id else { return nil }
            return TrackerVM(
                id: id,
                title: trackerCD.title ?? "",
                emoji: trackerCD.emoji ?? "",
                color: trackerCD.color ?? "",
                categoryID: trackerCD.category?.id,
                schedule: (trackerCD.schedule as? [Int])?.compactMap { Weekday(rawValue: $0) } ?? []
            )
        } ?? []
    }

    func fetchAllTrackers() -> [TrackerVM] {
        let request: NSFetchRequest<TrackerCD> = TrackerCD.fetchRequest()
        let objects = (try? context.fetch(request)) ?? []
        return objects.compactMap { trackerCD in
            guard let id = trackerCD.id else { return nil }
            return TrackerVM(
                id: id,
                title: trackerCD.title ?? "",
                emoji: trackerCD.emoji ?? "",
                color: trackerCD.color ?? "",
                categoryID: trackerCD.category?.id,
                schedule: (trackerCD.schedule as? [Int])?.compactMap { Weekday(rawValue: $0) } ?? []
            )
        }
    }

    func fetchTrackerCD(id: UUID) -> TrackerCD? {
        fetchedResultsController.fetchedObjects?.first(where: { $0.id == id }) /*?? nil*/
    }

        // упростить!
    func trackersForCurrentDate() -> [(categoryName: String, trackers: [TrackerVM])] {
        let calendarWeekday = Calendar.current.component(.weekday, from: currentDate)
        let weekdayIndex = (calendarWeekday + 5) % 7

        let filtered = fetchTrackers().filter {
            $0.schedule.map { $0.rawValue }.contains(weekdayIndex)
        }

        let pinned = filtered.filter { isTrackerPinned(id: $0.id) }
        let unpinned = filtered.filter { !isTrackerPinned(id: $0.id) }

        var groups: [(categoryName: String, trackers: [TrackerVM])] = []

        if !pinned.isEmpty {
            groups.append((NSLocalizedString("Pinned", comment: ""), pinned))
        }

        for tracker in unpinned {
            let categoryTitle = fetchTrackerCD(id: tracker.id)?.category?.title ?? ""
            if let index = groups.firstIndex(where: { $0.categoryName == categoryTitle }) {
                groups[index].trackers.append(tracker)
            } else {
                groups.append((categoryTitle, [tracker]))
            }
        }

        return groups
    }

    @discardableResult
    func createTracker(_ vm: TrackerVM, categoryID: UUID) -> Bool {
        let trackerCD = TrackerCD(context: context)
        trackerCD.id = vm.id
        trackerCD.title = vm.title
        trackerCD.emoji = vm.emoji
        trackerCD.color = vm.color
        trackerCD.schedule = vm.schedule.map { $0.rawValue } as NSArray

        guard let category = fetchCategoryCD(by: categoryID) else {
            context.delete(trackerCD)
            print("TrackerStore: category not found")
            return false
        }

        trackerCD.category = category
        return save()
    }

    @discardableResult
    func updateTracker(_ vm: TrackerVM, categoryID: UUID) -> Bool {
        guard let trackerCD = fetchTrackerCD(id: vm.id),
              let category = fetchCategoryCD(by: categoryID) else { return false }

        trackerCD.title = vm.title
        trackerCD.emoji = vm.emoji
        trackerCD.color = vm.color
        trackerCD.category = category
        trackerCD.schedule = vm.schedule.map { $0.rawValue } as NSArray
        return save()
    }

    func deleteTracker(id: UUID) {
        guard let object = fetchTrackerCD(id: id) else { return }
        context.delete(object)
        save()
    }

    func isTrackerPinned(id: UUID) -> Bool {
        fetchTrackerCD(id: id)?.isPinned ?? false
    }

    func pinTracker(id: UUID) {
        setPin(true, for: id)
    }

    func unpinTracker(id: UUID) {
        setPin(false, for: id)
    }

    func applyFilter(_ filter: TrackerFilter, date: Date) {
        activeFilter = filter
        filterDate = date
        applyPredicates()
    }

    func applySearch(_ text: String) {
        searchText = text
        applyPredicates()
    }

    private func applyPredicates() {
        var predicates: [NSPredicate] = []

        if !searchText.isEmpty {
            predicates.append(NSPredicate(format: "(title CONTAINS[c] %@) OR (category.title CONTAINS[c] %@)", searchText, searchText))
        }

        switch activeFilter {
        case .all, .today:
            break
        case .completed:
            let ids = RecordStore.shared.completedTodayIDs(date: filterDate)
            predicates.append(ids.isEmpty
                ? NSPredicate(value: false)
                : NSPredicate(format: "id IN %@", ids as CVarArg))
        case .uncompleted:
            let ids = RecordStore.shared.completedTodayIDs(date: filterDate)
            if !ids.isEmpty {
                predicates.append(NSPredicate(format: "NOT (id IN %@)", ids as CVarArg))
            }
        }

        fetchedResultsController.fetchRequest.predicate = predicates.isEmpty
            ? nil
            : NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        try? fetchedResultsController.performFetch()
    }

// код ниже не работал потому что при подключении фильтра и поиска в одно и то же время предикат не срабатывал
//    func applyFilter(_ filter: TrackerFilter, date: Date) {
//        switch filter {
//        case .all, .today:
//            fetchedResultsController.fetchRequest.predicate = nil
//        case .completed:
//            let ids = RecordStore.shared.completedTodayIDs(date: date)
//            fetchedResultsController.fetchRequest.predicate = ids.isEmpty
//                ? NSPredicate(value: false)
//                : NSPredicate(format: "id IN %@", ids as CVarArg)
//        case .uncompleted:
//            let ids = RecordStore.shared.completedTodayIDs(date: date)
//            fetchedResultsController.fetchRequest.predicate = ids.isEmpty
//                ? nil
//                : NSPredicate(format: "NOT (id IN %@)", ids as CVarArg)
//        }
//        try? fetchedResultsController.performFetch()
//    }
//
//    func applySearch(_ text: String) {
//        fetchedResultsController.fetchRequest.predicate = text.isEmpty
//            ? nil
//            : NSPredicate(format: "(title CONTAINS[c] %@) OR (category.title CONTAINS[c] %@)", text, text)
//        try? fetchedResultsController.performFetch()
//    }

    private func setPin(_ isPinned: Bool, for id: UUID) {
        guard let tracker = fetchTrackerCD(id: id) else { return }
        tracker.isPinned = isPinned
        save()
    }

    private func fetchCategoryCD(by id: UUID) -> CategoryCD? {
        let request: NSFetchRequest<CategoryCD> = CategoryCD.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        onDataChanged?()
    }

    @discardableResult
    private func save() -> Bool {
        do {
            try context.save()
            return true
        } catch {
            print("TrackerStore: failed to save — \(error.localizedDescription)")
            return false
        }
    }
}

extension TrackerCD {
    @objc var sectionIdentifier: String {
        isPinned ? "0" : "1_\(category?.title ?? "")"
    }
}
