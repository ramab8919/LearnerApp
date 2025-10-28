import Foundation
import SwiftUI
import Combine
@MainActor
final class CalendarViewModel: ObservableObject {
    // هنا بخزن كل الشهور اللي بعرضها في التقويم (زي يناير، فبراير، الخ)
    @Published var months: [Date] = []
   @Published var daysByMonth: [Date: [CalendarDay]] = [:]
    @Published var selectedDate: Date = Date()
private let cal = Calendar.current

    // هنا أجيب نسخة الـ ProgressStore (اللي يخزن التقدم) عشان أقدر أربط حالة التعلم والتجميد مع التقويم
    private let store = ProgressStore.shared
private var cancellables = Set<AnyCancellable>()

    // الـ init يشتغل أول ما ينشأ الـ ViewModel
    init() {
        // أول شي، أجهز كل الشهور الخاصة بالسنة الحالية
        generateYear(for: Date())

        // بعدين أراقب أي تغييرات تصير في ProgressStore
        // إذا المستخدم تعلم يوم جديد أو جمّد يوم، التقويم يتحدث تلقائياً
        store.objectWillChange
            .receive(on: DispatchQueue.main) // أستقبل التحديث على الثريد الرئيسي
            .sink { [weak self] in               self?.regenerateMonths()     }
            .store(in: &cancellables)         }

     func generateYear(for date: Date) {
        months.removeAll()
        daysByMonth.removeAll()
        // أجيب رقم السنة من التاريخ
        let year = cal.component(.year, from: date)

        // أكرر على كل الشهور من 1 إلى 12
        for month in 1...12 {
            var comps = DateComponents()
            comps.year = year
            comps.month = month
            comps.day = 1 // دايم أبدأ من أول يوم في الشهر

            // إذا قدرت أنشئ التاريخ، أضيف الشهر لقائمة الشهور
            if let monthStart = cal.date(from: comps) {
                months.append(monthStart)
                // وأضيف الأيام الخاصة بهذا الشهر بعد توليدها
                daysByMonth[monthStart] = generateDays(for: monthStart)
            }
        }
    }

    // MARK: - Regenerate months
    // هذي الدالة أعيد فيها توليد كل أيام الشهور — أستخدمها لما تتغير بيانات التعلم أو التجميد
    private func regenerateMonths() {
        for ms in months {
            daysByMonth[ms] = generateDays(for: ms)
        }
        // أرسل إشعار للواجهة عشان تتحدث
        objectWillChange.send()
    }

    // MARK: - Generate days
    // هذي أهم دالة — تولد كل الأيام اللي بتظهر في التقويم لشهر معيّن
    func generateDays(for monthStart: Date) -> [CalendarDay] {
        var result: [CalendarDay] = []

        // أجيب المدى (range) للأيام في هذا الشهر (مثلاً من 1 إلى 31)
        guard let rng = cal.range(of: .day, in: .month, for: monthStart) else { return result }

        // أجيب اليوم اللي يبدأ فيه الشهر (زي الأحد أو الاثنين)
        let firstWeekday = cal.component(.weekday, from: monthStart)

        // أحسب كم يوم لازم أترك فراغ قبله عشان الأيام تصف صح في الشبكة
        let offset = (firstWeekday - cal.firstWeekday + 7) % 7

        // أضيف أماكن فاضية (placeholders) في البداية عشان يصير شكل التقويم مضبوط
        for _ in 0..<offset { result.append(.placeholder()) }

        // الحين أضيف الأيام الفعلية
        for d in rng {
            // أستخدم Calendar لإضافة الأيام وحدة وحدة من بداية الشهر
            if let date = cal.date(byAdding: .day, value: d - 1, to: monthStart) {
                result.append(CalendarDay(
                    date: date,
                    // أربط اليوم بمعلوماته من ProgressStore
                    isLearned: store.isLearned(date),
                    isFrozen: store.isFrozen(date)
                ))
            }
        }
        return result
    }

    // MARK: - Month Titles
    // هذي دالة ترجّع اسم الشهر الحالي مع السنة (زي "October 2025")
    func monthTitle() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: selectedDate)
    }

    // وهذي نفس الفكرة، بس تمرر تاريخ بداية الشهر وتجيب اسمه
    func monthTitle(for monthStart: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: monthStart)
    }

    // MARK: - UI Helper
    // هذي دالة تساعدني أختار الألوان حسب حالة اليوم
    func colorInfo(for day: CalendarDay) -> (fill: Color, text: Color) {
        // إذا اليوم هذا placeholder (يعني مو يوم حقيقي)، ما أعطيه أي لون
        if day.date == Date.distantPast { return (.clear, .clear) }

        // أول شي، لو اليوم هو اليوم الحالي
        if day.isToday {
            if day.isLearned { return (.orange, .white) } // لو متعلمه، برتقالي
            if day.isFrozen { return (.blue, .white) }    // لو مجمده، أزرق
            return (.clear, .white)                       // غير كذا، بدون لون خلفية
        }

        // لو اليوم ماضي
        if day.isPast {
            if day.isLearned { return (.brown.opacity(0.85), .orange) } // يوم ماضي متعلم
            if day.isFrozen { return (.blue.opacity(0.85), .cyan) }     // يوم ماضي مجمد
            return (.clear, .gray)                                       }

        return (.clear, .gray)
    }
}
