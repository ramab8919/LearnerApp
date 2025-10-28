import Foundation
// هذا الموديل يمثل اليوم الواحد في التقويم
public struct CalendarDay: Identifiable, Hashable, Codable {
    // هنا عرفت الـ id عشان أقدر أميّز كل يوم عن الثاني، وأقدر أستخدمه في ForEach
    public let id: UUID
    
    // هذا هو التاريخ الفعلي لليوم، نوعه Date
    public var date: Date
    
    public var isLearned: Bool
    
    public var isFrozen: Bool
public init(id: UUID = UUID(), date: Date, isLearned: Bool = false, isFrozen: Bool = false) {
        self.id = id
        self.date = date
        self.isLearned = isLearned
        self.isFrozen = isFrozen
    }

    public static func placeholder() -> CalendarDay {
        CalendarDay(id: UUID(), date: Date.distantPast, isLearned: false, isFrozen: false)
    }

    // هذا property جاهز يرجع true إذا التاريخ يساوي تاريخ اليوم الحالي
    // أستخدمها مثلاً لتلوين مربع اليوم الحالي بلون مختلف
    public var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    // هذا يرجع true إذا اليوم اللي عندي أقدم من اليوم الحالي
    // أستخدمه مثلاً لتغيير المظهر للأيام الماضية
    public var isPast: Bool {
        date < Calendar.current.startOfDay(for: Date())
    }

    // الجزء هذا خصصته لأشياء تفيد الواجهة فقط

     public var dayNumber: Int {
        Calendar.current.component(.day, from: date)
    }

    // هذا يرجع اسم اليوم (زي Sun, Mon, Tue ...)
    public var weekday: String {
        let cal = Calendar.current
        let index = cal.component(.weekday, from: date) - 1
        // أجيب رموز الأيام المختصرة (Sun, Mon, Tue ...)
        let symbols = cal.shortStandaloneWeekdaySymbols

        // أتأكد إن الرقم ضمن النطاق، لو كان مضبوط أرجع الاسم من المصفوفة
        if index >= 0 && index < symbols.count {
            return symbols[index]
        } else {
            // لو صار خطأ أو شي غريب، أستخدم Formatter احتياطاً
            let f = DateFormatter()
            f.locale = cal.locale
            f.calendar = cal
            f.dateFormat = "EEE"
            return f.string(from: date)
        }
    }
}
