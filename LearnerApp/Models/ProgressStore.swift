import Foundation
import Combine

@MainActor
final class ProgressStore: ObservableObject {
    static let shared = ProgressStore()

    // MARK: - القيم القابلة للتحديث
    @Published private(set) var learnedDates: Set<Date> = []     // الأيام اللي المستخدم تعلم فيها
    @Published private(set) var frozenDates: Set<Date> = []      // الأيام اللي المستخدم جمدها
    @Published private(set) var streakCount: Int = 0
    @Published private(set) var freezeCount: Int = 0
    @Published var learningGoal: String = "Swift"                // الهدف الحالي اللي المستخدم يبغى يتعلمه
    @Published var learningPeriod: String = "Month"              // المدة ( / Week / Month / Year)
    
    private let calendar = Calendar.current
        private init() {}

    // تسجيل التقدم
    func logLearned(date: Date) {
        let cleanDate = stripTime(from: date)
        learnedDates.insert(cleanDate)
        updateStreak()
    }

    func logFrozen(date: Date) {
        let cleanDate = stripTime(from: date)
        frozenDates.insert(cleanDate)
        freezeCount += 1
    }

    func isLearned(_ date: Date) -> Bool {
        learnedDates.contains(stripTime(from: date))
    }

    func isFrozen(_ date: Date) -> Bool {
        frozenDates.contains(stripTime(from: date))
    }

    // يصفر الستريك
    func resetAllProgress() {
        learnedDates.removeAll()
        frozenDates.removeAll()
        streakCount = 0
        freezeCount = 0
        objectWillChange.send()
    }


    private func stripTime(from date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    private func updateStreak() {
        // حالياً الـ streak هو عدد الأيام المتعلمة
        streakCount = learnedDates.count
    }
}
