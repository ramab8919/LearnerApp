import Foundation
import Combine
import SwiftUI
// استوردت Foundation للتواريخ والكلاسات الأساسية
// Combine عشان أتعامل مع الـ @Published والتحديث التلقائي بين البيانات والواجهة
// SwiftUI لأن هذا الـ ViewModel بيتربط مباشرة مع واجهة SwiftUI

// استخدمت @MainActor عشان أضمن إن كل التحديثات اللي تخص الواجهة تصير على الثريد الرئيسي
@MainActor
final class SecondViewModel: ObservableObject {
    // هذا يخزن التاريخ الحالي اللي المستخدم واقف عليه (عادة اليوم)
    @Published var currentDate = Date()
    
    // هذا يخزن كل الأيام اللي تخص الأسبوع الحالي (يعني من الأحد إلى السبت)
    @Published var days: [CalendarDay] = []
    
    // هذا اليوم اللي المستخدم محدده (مثلاً ضغط عليه في الواجهة)
    @Published var selectedDay: CalendarDay?
    
    // هذا فلاغ أعرف منه إذا المستخدم تعلم اليوم ولا لا
    @Published var isLearnedToday: Bool = false
    
    // وهذا فلاغ أعرف إذا اليوم مجمّد ولا لا
    @Published var isFrozenToday: Bool = false

    // MARK: - Navigation flags for sheets
    @Published var showCalendar: Bool = false
    @Published var showEditGoal: Bool = false

    // MARK: - Counts
    // هذي القيم أستخدمها في الواجهة لعرض عدد الأيام المتعلمة أو المجمدة
    var learnedCount: Int {
        store.learnedDates.count
    }

    var frozenCount: Int {
        store.frozenDates.count
    }

    // هنا استخدمت Calendar للتعامل مع التواريخ
    private let calendar = Calendar.current

    // أجيب نسخة ProgressStore (اللي فيه حالة التعلم والتجميد) عشان أقرأ وأحدث منه
    private let store = ProgressStore.shared

    // هذا يخزن الـ subscriptions اللي تجي من Combine عشان تظل شغالة
    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    init() {
        // أول ما ينشأ الـ ViewModel، أجهز أيام الأسبوع الحالي
        generateWeek(for: currentDate)
        // وأحدث حالة اليوم (هل متعلم أو مجمد)
        refreshTodayFlags()

        // هنا أراقب أي تغييرات تصير في ProgressStore (زي لو المستخدم تعلم يوم أو جمّد)
        // عشان التحديث ينعكس تلقائياً في الواجهة
        store.objectWillChange
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                guard let self else { return }
                // أعيد توليد الأسبوع الحالي بالتغييرات الجديدة
                self.generateWeek(for: self.currentDate)
                // وأحدث حالة اليوم الحالي
                self.refreshTodayFlags()
                // وأرسل إشعار للواجهة إنها تتحدث
                self.objectWillChange.send()
            }
            .store(in: &cancellables)
    }

    // MARK: - Generate Week
    // هذي الدالة تنشئ لي الأيام الخاصة بالأسبوع اللي فيه التاريخ الحالي
    func generateWeek(for date: Date) {
        // أول شي أمسح الأيام القديمة
        days.removeAll()
        
        // أجيب أول يوم في الأسبوع
        guard let startOfWeek = calendar.dateInterval(of: .weekOfMonth, for: date)?.start else { return }

        // أكرر سبع مرات عشان أجيب كل أيام الأسبوع (من الأحد إلى السبت مثلاً)
        for i in 0..<7 {
            // أضيف يوم واحد في كل مرة من بداية الأسبوع
            if let d = calendar.date(byAdding: .day, value: i, to: startOfWeek) {
                // أضبط التاريخ على بداية اليوم (أشيل الوقت)
                let dayStart = calendar.startOfDay(for: d)
                
                // أشوف من ProgressStore إذا اليوم متعلم أو مجمد
                let isLearned = store.isLearned(dayStart)
                let isFrozen = store.isFrozen(dayStart)
                
                // أضيف اليوم في المصفوفة مع حالته
                days.append(CalendarDay(date: dayStart, isLearned: isLearned, isFrozen: isFrozen))
            }
        }
    }

    // MARK: - Navigation
    // هذي للتنقل بين الأسابيع
    func goToNextWeek() {
        // أضيف أسبوع واحد على التاريخ الحالي
        if let next = calendar.date(byAdding: .weekOfMonth, value: 1, to: currentDate) {
            currentDate = next
            generateWeek(for: currentDate)
            refreshTodayFlags()
        }
    }

    func goToPreviousWeek() {
        // أنقص أسبوع واحد من التاريخ الحالي
        if let prev = calendar.date(byAdding: .weekOfMonth, value: -1, to: currentDate) {
            currentDate = prev
            generateWeek(for: currentDate)
            refreshTodayFlags()
        }
    }

    // MARK: - Actions
    // لما المستخدم يتعلم يوم، أسجله في ProgressStore
    func logLearned(for day: CalendarDay) {
        store.logLearned(date: day.date)
        generateWeek(for: currentDate)  // أعيد توليد الأسبوع عشان تتحدث الحالة
        refreshTodayFlags()
    }

    // نفس الشي، بس لما يجمد يوم
    func logFrozen(for day: CalendarDay) {
        store.logFrozen(date: day.date)
        generateWeek(for: currentDate)
        refreshTodayFlags()
    }

    // MARK: - Helpers
    // هذي الدالة تحدث القيم الخاصة باليوم الحالي (هل متعلم أو مجمد)
    func refreshTodayFlags() {
        let today = calendar.startOfDay(for: Date())
        isLearnedToday = store.isLearned(today)
        isFrozenToday = store.isFrozen(today)
    }

    // هذي تجيب اسم الشهر الحالي مع السنة (زي "October 2025")
    func monthTitle() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: currentDate)
    }

    // MARK: - UI Helpers
    // هذي الدالة تحدد لون الدائرة لكل يوم حسب حالته
    func circleColor(for day: CalendarDay) -> Color {
        if day.isToday {
            if day.isLearned { return .orange }        // يوم اليوم متعلم → برتقالي
            if day.isFrozen { return .blue }           // يوم اليوم مجمد → أزرق
            return Color.orange.opacity(0.85)          // اليوم الحالي بدون تعلم أو تجميد → لون باهت
        }
        if day.isPast {
            if day.isLearned { return Color.brown.opacity(0.8) } // يوم ماضي متعلم → بني باهت
            if day.isFrozen { return Color.blue.opacity(0.6) }   // يوم ماضي مجمد → أزرق باهت
        }
        return .clear // باقي الأيام بدون لون
    }

    // هذي تحدد لون النص داخل الدائرة حسب حالة اليوم
    func textColor(for day: CalendarDay) -> Color {
        if day.isToday { return .white } // اليوم الحالي النص أبيض
        if day.isPast && (day.isLearned || day.isFrozen) { return .orange } // يوم ماضي متعلم أو مجمد → نص برتقالي
        return .gray // باقي الأيام النص رمادي
    }
}
