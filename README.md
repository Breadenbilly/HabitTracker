# HabitTracker

An iOS app for building habits: create trackers, schedule them by weekday,
mark them as done and follow your progress in statistics.

> 🚧 Work in progress

## Screenshots

<p>
  <img src="Screenshots/01-trackers.png" width="180" alt="Trackers">
  <img src="Screenshots/02-new-habit.png" width="180" alt="New habit">
  <img src="Screenshots/03-statistics.png" width="180" alt="Statistics">
  <img src="Screenshots/04-filters.png" width="180" alt="Filters">
  <img src="Screenshots/05-onboarding.png" width="180" alt="Onboarding">
</p>

## Features

- Create habits with a name, emoji, colour, category and weekly schedule
- Mark habits as completed for any date
- Pin, edit and delete trackers
- Search and filters: all, today, completed, not completed
- Statistics: best streak, perfect days, total completed, daily average
- Onboarding screens
- Localisation: English and Russian

## Tech stack

- Swift, UIKit, layout in code with Auto Layout
- MVVM architecture with protocol-based view models
- Core Data: relational data model (categories, trackers, records)
  with relationships and cascade deletion
- NSFetchedResultsController, NSPredicate for filtering and search

## Requirements

- iOS 26.0+
- Xcode 26+

## License

MIT
