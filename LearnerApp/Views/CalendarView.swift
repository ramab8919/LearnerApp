import SwiftUI
struct CalendarView: View {
    // هنا أنشأت ViewModel خاص بالتقويم، خليته @StateObject عشان يعيش مع الواجهة ويتحدث معها
    @StateObject private var vm = CalendarViewModel()
    @Environment(\.dismiss) private var dismiss

    // هذي المصفوفة تحدد تصميم شبكة الأيام (7 أعمدة = عدد أيام الأسبوع)
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    // هنا أجيب اختصارات أسماء الأيام
    private let weekdaySymbols = Calendar.current.shortStandaloneWeekdaySymbols

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()

            // هنا كل محتوى الصفحة داخل VStack
            VStack(spacing: 20) {

                //  العنوان + زر الرجوع
                HStack {
                    // زر الرجوع — لما أضغط عليه، يسكر الصفحة
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.white)
                            .font(.title2)
                    }

                    Spacer()

                    // نص الشهر الحالي (مثلاً October 2025)
                    Text(vm.monthTitle())
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)

                    Spacer()
                    Image(systemName: "chevron.left").opacity(0)
                }
                .padding(.horizontal)
                .padding(.top, 16)

                //  التقويم الكامل
                ScrollView {
                           VStack(spacing: 24) {
                        // أكرر على كل الشهور اللي طلعتها من الـ ViewModel
                        ForEach(vm.months, id: \.self) { monthStart in
                            VStack(alignment: .leading, spacing: 8) {
                                // اسم الشهر (مثلاً "October 2025")
                                Text(vm.monthTitle(for: monthStart))
                                    .foregroundColor(.white)
                                    .font(.headline)
                                    .padding(.leading, 12)
                 .padding(.horizontal, 12)

                                LazyVGrid(columns: columns, spacing: 8) {
                                    // كررت على كل الأيام الخاصة بهذا الشهر
                                    ForEach(vm.daysByMonth[monthStart] ?? [], id: \.id) { day in


                                        if day.date == Date.distantPast {
                                            Color.clear.frame(height: 40)
                                        } else {
                                            // جبت ألوان اليوم حسب حالته من الـ ViewModel
                                            let c = vm.colorInfo(for: day)

                                            // عشان يكتب رقم اليوم داخل دائرة
                                            Text("\(Calendar.current.component(.day, from: day.date))")
                                                .font(.system(size: 14, weight: .semibold))
                                                .frame(width: 36, height: 36)
                                                .background(
                                                    Circle().fill(c.fill) // لون الخلفية (حسب الحالة)
                                                )
                                                .foregroundColor(c.text) // لون النص
                                                .frame(maxWidth: .infinity, minHeight: 40)
                                                .contentShape(Rectangle())
                                                .onTapGesture {
                                                    // نحدّث التاريخ المحدد عشان العنوان فوق يتغير
                                                    vm.selectedDate = day.date
                                                }
                                        }
                                    }
                                }
                                .padding(.horizontal, 12)
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }
}

#Preview {
    CalendarView()
}
