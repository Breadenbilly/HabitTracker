
//
//  RecordStore.swift
//  HabitTracker
//
//  Created by Timur Mamedov on 18.11.2025.
//

import CoreData

final class RecordStore {

    static let shared = RecordStore()
    private init() {}

    private var context: NSManagedObjectContext {
        CoreDataManager.shared.persistentContainer.viewContext
    }

    func completedDaysCount(for trackerID: UUID) -> Int {
        let request = RecordCD.fetchRequest()
        request.predicate = NSPredicate(format: "trackerID == %@", trackerID as CVarArg)
        return (try? context.count(for: request)) ?? 0
    }

    func isCompletedToday(trackerID: UUID, date: Date = Date()) -> Bool {
        let request = RecordCD.fetchRequest()
        let (start, end) = dayRange(for: date)
        request.predicate = NSPredicate(
            format: "trackerID == %@ AND date >= %@ AND date < %@",
            trackerID as CVarArg,
            start as NSDate,
            end as NSDate
        )
        request.fetchLimit = 1
        return ((try? context.fetch(request))?.isEmpty == false)
    }

    func completedTodayIDs(date: Date = Date()) -> [UUID] {
        let (start, end) = dayRange(for: date)
        let request = RecordCD.fetchRequest()
        request.predicate = NSPredicate(
            format: "date >= %@ AND date < %@",
            start as NSDate,
            end as NSDate
        )
        let records = (try? context.fetch(request)) ?? []
        return records.compactMap { $0.trackerID }
    }

    func totalCompletedCount() -> Int {
        let request = RecordCD.fetchRequest()
        return (try? context.count(for: request)) ?? 0
    }

    func averageCompletedPerDay() -> Int {
        let request = RecordCD.fetchRequest()
        let records = (try? context.fetch(request)) ?? []
        guard !records.isEmpty else { return 0 }

        let calendar = Calendar.current
        let grouped = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.date ?? Date())
        }
        return records.count / grouped.keys.count
    }

    func bestStreak() -> Int {
        let trackers = TrackerStore.shared.fetchAllTrackers()
        let calendar = Calendar.current
        var best = 0

        for tracker in trackers {
            let request = RecordCD.fetchRequest()
            request.predicate = NSPredicate(format: "trackerID == %@", tracker.id as CVarArg)
            let records = (try? context.fetch(request)) ?? []

            let days = Set(records.compactMap { record -> Date? in
                guard let date = record.date else { return nil }
                return calendar.startOfDay(for: date)
            }).sorted()

            guard !days.isEmpty else { continue }

            var current = 1
            var max = 1

            for i in 1..<days.count {
                let diff = calendar.dateComponents([.day], from: days[i-1], to: days[i]).day ?? 0
                if diff == 1 {
                    current += 1
                    max = Swift.max(max, current)
                } else {
                    current = 1
                }
            }
            best = Swift.max(best, max)
        }
        return best
    }

    func perfectDays() -> Int {
        let calendar = Calendar.current
        let request = RecordCD.fetchRequest()
        let records = (try? context.fetch(request)) ?? []
        let grouped = Dictionary(grouping: records) { record in
            calendar.startOfDay(for: record.date ?? Date())
        }

        let trackers = TrackerStore.shared.fetchAllTrackers()
        var perfectCount = 0

        for (day, dayRecords) in grouped {
            let calendarWeekday = calendar.component(.weekday, from: day)
            let weekdayIndex = (calendarWeekday + 5) % 7
            let scheduledTrackers = trackers.filter {
                $0.schedule.map { $0.rawValue }.contains(weekdayIndex)
            }
            guard !scheduledTrackers.isEmpty else { continue }

            let completedIDs = Set(dayRecords.compactMap { $0.trackerID })
            if scheduledTrackers.allSatisfy({ completedIDs.contains($0.id) }) {
                perfectCount += 1
            }
        }
        return perfectCount
    }

    @discardableResult
    func toggleRecordForToday(trackerID: UUID, date: Date = Date()) -> Bool {
        if isCompletedToday(trackerID: trackerID, date: date) {
            return deleteRecordForToday(trackerID: trackerID, date: date)
        } else {
            return createRecordForToday(trackerID: trackerID, date: date)
        }
    }

    @discardableResult
    private func createRecordForToday(trackerID: UUID, date: Date) -> Bool {
        guard !isCompletedToday(trackerID: trackerID, date: date) else { return false }
        let request = TrackerCD.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", trackerID as CVarArg)
        let tracker = try? context.fetch(request).first
        let recordCD = RecordCD(context: context)
        recordCD.date = date
        recordCD.trackerID = trackerID
        recordCD.tracker = tracker
        return save()
    }

    @discardableResult
    private func deleteRecordForToday(trackerID: UUID, date: Date) -> Bool {
        let (start, end) = dayRange(for: date)
        let request = RecordCD.fetchRequest()
        request.predicate = NSPredicate(
            format: "trackerID == %@ AND date >= %@ AND date < %@",
            trackerID as CVarArg,
            start as NSDate,
            end as NSDate
        )
        request.fetchLimit = 1

        guard let record = try? context.fetch(request).first else { return false }
        context.delete(record)
        return save()
    }

    private func dayRange(for date: Date) -> (start: Date, end: Date) {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start)!
        return (start, end)
    }

    @discardableResult
    private func save() -> Bool {
        do {
            try context.save()
            return true
        } catch {
            print("RecordStore: failed to save — \(error.localizedDescription)")
            return false
        }
    }
}
////  RecordStore.swift
////  HabitTracker
////
////  Created by Timur Mamedov on 18.11.2025.
////
//
//import CoreData
//
//final class RecordStore: NSObject, NSFetchedResultsControllerDelegate {
//
//    static let shared = RecordStore()
//
//    var context: NSManagedObjectContext {
//        CoreDataManager.shared.persistentContainer.viewContext
//    }
//
//    lazy var fetchedResultsController: NSFetchedResultsController<RecordCD> = {
//        let fetchedRequest = RecordCD.fetchRequest()
//        fetchedRequest.sortDescriptors = [NSSortDescriptor(key: "trackerID", ascending: true)]
//
//        let fetchedResultsController = NSFetchedResultsController(
//            fetchRequest: fetchedRequest,
//            managedObjectContext: context,
//            sectionNameKeyPath: "trackerID",
//            cacheName: nil
//        )
//        fetchedResultsController.delegate = self
//        do {
//            try fetchedResultsController.performFetch()
//        } catch {
//            print("Failed to fetch entities: \(error)")
//        }
//
//        return fetchedResultsController
//    }()
//
////    func fetchTrackers() -> [RecordVM] {
////        fetchedResultsController.fetchedObjects
////        return []
////    }
//
//    @discardableResult
//    func createRecord(_ vm: RecordVM) -> Bool {
//        let recordCD = RecordCD(context: context)
//        recordCD.date = vm.date
//        recordCD.trackerID = vm.trackerID
//
//        do {
//            try context.save()
//            return true
//        } catch {
//           print(error.localizedDescription)
//        }
//        return false
//    }
//}
//
//extension RecordStore {
//
//    func completedDaysCount(for trackerID: UUID) -> Int {
//        let request = RecordCD.fetchRequest()
//        request.predicate = NSPredicate(format: "trackerID == %@", trackerID as CVarArg)
//        do {
//            return try context.count(for: request)
//        } catch {
//            print("count error:", error)
//            return 0
//        }
//    }
//
//    func isCompletedToday(trackerID: UUID, date: Date = Date()) -> Bool {
//        let request = RecordCD.fetchRequest()
//
//        let calendar = Calendar.current
//        let startOfDay = calendar.startOfDay(for: date)
//        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
//
//        request.predicate = NSPredicate(
//            format: "trackerID == %@ AND date >= %@ AND date < %@",
//            trackerID as CVarArg,
//            startOfDay as NSDate,
//            endOfDay as NSDate
//        )
//        request.fetchLimit = 1
//
//        do {
//            return !(try context.fetch(request)).isEmpty
//        } catch {
//            print("fetch today error:", error)
//            return false
//        }
//    }
//
//    @discardableResult
//    func createRecordForToday(trackerID: UUID, date: Date = Date()) -> Bool {
//        guard !isCompletedToday(trackerID: trackerID, date: date) else { return false }
//
//        let recordCD = RecordCD(context: context)
//        recordCD.date = date
//        recordCD.trackerID = trackerID
//
//        do {
//            try context.save()
//            return true
//        } catch {
//            print(error.localizedDescription)
//            return false
//        }
//    }
//
//    @discardableResult
//    func deleteRecordForToday(trackerID: UUID, date: Date = Date()) -> Bool {
//        let request = RecordCD.fetchRequest()
//
//        let calendar = Calendar.current
//        let startOfDay = calendar.startOfDay(for: date)
//        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
//
//        request.predicate = NSPredicate(
//            format: "trackerID == %@ AND date >= %@ AND date < %@",
//            trackerID as CVarArg,
//            startOfDay as NSDate,
//            endOfDay as NSDate
//        )
//        request.fetchLimit = 1
//
//        do {
//            if let record = try context.fetch(request).first {
//                context.delete(record)
//                try context.save()
//                return true
//            }
//            return false
//        } catch {
//            print("delete today error:", error)
//            return false
//        }
//    }
//
//    @discardableResult
//    func toggleRecordForToday(trackerID: UUID, date: Date = Date()) -> Bool {
//        if isCompletedToday(trackerID: trackerID, date: date) {
//            return deleteRecordForToday(trackerID: trackerID, date: date)
//        } else {
//            return createRecordForToday(trackerID: trackerID, date: date)
//        }
//    }
//
//    func completedTodayIDs(date: Date = Date()) -> [UUID] {
//        let calendar = Calendar.current
//        let startOfDay = calendar.startOfDay(for: date)
//        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
//
//        let request = RecordCD.fetchRequest()
//        request.predicate = NSPredicate(
//            format: "date >= %@ AND date < %@",
//            startOfDay as NSDate,
//            endOfDay as NSDate
//        )
//
//        let records = (try? context.fetch(request)) ?? []
//        return records.compactMap { $0.trackerID }
//    }
//
//    func totalCompletedCount() -> Int {
//        let request = RecordCD.fetchRequest()
//        return (try? context.count(for: request)) ?? 0
//    }
//
//    func averageCompletedPerDay() -> Int {
//        let request = RecordCD.fetchRequest()
//        let records = (try? context.fetch(request)) ?? []
//
//        guard !records.isEmpty else { return 0 }
//
//        // группируем по дате (только день, без времени)
//        let calendar = Calendar.current
//        let grouped = Dictionary(grouping: records) { record in
//            calendar.startOfDay(for: record.date ?? Date())
//        }
//
//        let totalDays = grouped.keys.count
//        return records.count / totalDays
//    }
//
//    func bestStreak() -> Int {
//        let trackers = TrackerStore.shared.fetchTrackers()
//        var best = 0
//
//        let calendar = Calendar.current
//
//        for tracker in trackers {
//            let request = RecordCD.fetchRequest()
//            request.predicate = NSPredicate(format: "trackerID == %@", tracker.id as CVarArg)
//            let records = (try? context.fetch(request)) ?? []
//
//            // уникальные дни, отсортированные
//            let days = Set(records.compactMap { record -> Date? in
//                guard let date = record.date else { return nil }
//                return calendar.startOfDay(for: date)
//            }).sorted()
//
//            guard !days.isEmpty else { continue }
//
//            var current = 1
//            var max = 1
//
//            for i in 1..<days.count {
//                let diff = calendar.dateComponents([.day], from: days[i-1], to: days[i]).day ?? 0
//                if diff == 1 {
//                    current += 1
//                    max = Swift.max(max, current)
//                } else {
//                    current = 1
//                }
//            }
//
//            best = Swift.max(best, max)
//        }
//
//        return best
//    }
//
//    func perfectDays() -> Int {
//        let calendar = Calendar.current
//
//        // все записи
//        let request = RecordCD.fetchRequest()
//        let records = (try? context.fetch(request)) ?? []
//
//        // группируем по дням
//        let grouped = Dictionary(grouping: records) { record -> Date in
//            calendar.startOfDay(for: record.date ?? Date())
//        }
//
//        let trackers = TrackerStore.shared.fetchTrackers()
//        var perfectCount = 0
//
//        for (day, dayRecords) in grouped {
//            // день недели для этого дня
//            let calendarWeekday = calendar.component(.weekday, from: day)
//            let weekdayIndex = (calendarWeekday + 5) % 7
//
//            // трекеры запланированные на этот день
//            let scheduledTrackers = trackers.filter { tracker in
//                tracker.schedule.map { $0.rawValue }.contains(weekdayIndex)
//            }
//
//            guard !scheduledTrackers.isEmpty else { continue }
//
//            // выполненные trackerID в этот день
//            let completedIDs = Set(dayRecords.compactMap { $0.trackerID })
//
//            // все ли запланированные выполнены?
//            let allCompleted = scheduledTrackers.allSatisfy { completedIDs.contains($0.id) }
//
//            if allCompleted { perfectCount += 1 }
//        }
//
//        return perfectCount
//    }
//}
//
