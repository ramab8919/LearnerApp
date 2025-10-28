import SwiftUI
import Combine

struct SecondView: View {
    @StateObject private var viewModel = SecondViewModel()
    @StateObject private var store = ProgressStore.shared  // ربطنا ProgressStore هنا
    
    var body: some View {
        VStack(spacing: 25) {
            
            //  - الأزرار اللي فوق
            HStack {
                Spacer()
                
                // زر الكالندر
                Button(action: {
                    viewModel.showCalendar = true
                }) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                            .frame(width: 44, height: 44)
                            .shadow(color: .black.opacity(0.6), radius: 3, x: 1, y: 1)
                        
                        Image(systemName: "calendar")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.white)
                    }
                }
                
                // مسافة بين الزرين
                Button(action: {
                    viewModel.showEditGoal = true
                }) {
                    ZStack {
                        Circle()
                            .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                            .frame(width: 44, height: 44)
                            .shadow(color: .black.opacity(0.6), radius: 3, x: 1, y: 1)
                        
                        Image(systemName: "square.and.pencil")
                            .font(.system(size: 18, weight: .regular))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal)
            VStack(spacing: 15) {
                HStack {
                    Text(viewModel.monthTitle())
                        .font(.title3.bold())
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                //  صف الأيام
                HStack(spacing: 10) {
                    ForEach(viewModel.days, id: \.date) { day in
                        VStack(spacing: 5) {
                            Text(day.weekday.uppercased())
                                .font(.caption2)
                                .foregroundColor(.gray)
                            Text("\(day.dayNumber)")
                                .font(.headline.bold())
                                .frame(width: 36, height: 36)
                                .background(viewModel.circleColor(for: day))
                                .clipShape(Circle())
                                .foregroundColor(.white)
                        }
                        .onTapGesture {
                            viewModel.selectedDay = day
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom, 10)
                
                Divider().background(Color.white.opacity(0.2))
                
                // MARK: - قسم الإحصائيات
                VStack(alignment: .leading, spacing: 15) {
                    //  هنا صار يجيب القول اللي دخله المستخدم من FirstUIView
                    Text("Learning \(store.learningGoal)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(.horizontal)
                    
                    HStack(spacing: 15) {
                        //  الأولى (Days Learned)
                        HStack {
                            Image(systemName: "flame.fill").foregroundColor(.white)
                            VStack(alignment: .leading, spacing: 2)
                            
                        {
                                Text("\(viewModel.learnedCount)").font(.title3.bold()).foregroundColor(.white)
                                Text(viewModel.learnedCount == 1 ? "Day Learned" : "Days Learned")
                                    .font(.caption).foregroundColor(.white.opacity(0.8))
                            }
                        }
                        .frame(width:160, height: 69)
                        
                        .background(Color(red: 0.33, green: 0.22, blue: 0.17))
                        .clipShape(RoundedRectangle(cornerRadius: 43))
                        
                        //  الثانية (Days Freezed)
                        HStack {
                            Image(systemName: "cube.fill").foregroundColor(.white)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(viewModel.frozenCount)").font(.title3.bold()).foregroundColor(.white)
                                Text(viewModel.frozenCount == 1 ? "Day Freezed" : "Days Freezed")
                                    .font(.caption).foregroundColor(.white.opacity(0.8))
                            }
                        }
                        .frame(width:160, height: 69)
                        .background(Color(red: 0.12, green: 0.25, blue: 0.30))
                        .clipShape(RoundedRectangle(cornerRadius: 43))
                    }
                    .padding(.horizontal)
                }
                .padding(.bottom, 15)
            }
            .background(Color(red: 0.12, green: 0.12, blue: 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .padding(.horizontal)
            
            Spacer()
            
            // الدائرة الكبيرة (مع لمعة على الأطراف حسب الحالة)
            Button(action: {
                viewModel.logLearned(for: viewModel.selectedDay ?? CalendarDay(date: Date()))
            }) {
                ZStack {
                    // خلفية الدائرة
                    Circle()
                        .fill(viewModel.isFrozenToday
                              ? Color("freezbtn")
                              : (viewModel.isLearnedToday
                                 ? Color(red: 0.22, green: 0.12, blue: 0.05)
                                 : .orange))
                        .frame(width: 240, height: 240)
                        // حافة فيها لمعة خفيفة فقط من فوق يسار وتحت يمين
                        .overlay(
                            Circle()
                                .stroke(
                                    AngularGradient(
                                        gradient: Gradient(stops: [
                                            .init(color: viewModel.isFrozenToday ? Color.cyan.opacity(0.8) : Color.white.opacity(0.6), location: 0.05),
                                            .init(color: .clear, location: 0.25),
                                            .init(color: .clear, location: 0.75),
                                            .init(color: viewModel.isFrozenToday ? Color.cyan.opacity(0.4) : Color.white.opacity(0.3), location: 0.95)
                                        ]),
                                        center: .center
                                    ),
                                    lineWidth: 2
                                )
                        )

                    // النص داخل الدائرة
                    if viewModel.isFrozenToday {
                        Text("Day\nFreezed")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .foregroundColor(Color.cyan)
                    } else if viewModel.isLearnedToday {
                        Text("Learned\nToday")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                    } else {
                        Text("Log as\nLearned")
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                    }
                }
            }
            .disabled(viewModel.isLearnedToday || viewModel.isFrozenToday)
            .opacity(viewModel.isLearnedToday || viewModel.isFrozenToday ? 0.7 : 1)
            
            // : - زر الفريز (مع نفس ستايل اللمعة)
            Button(action: {
                viewModel.logFrozen(for: viewModel.selectedDay ?? CalendarDay(date: Date()))
            }) {
                Text(viewModel.isFrozenToday ? "Freezed Today" : "Log as Freezed")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(width: 274, height: 48)
                    .background(
                        viewModel.isFrozenToday
                        ? Color("freezbtn")
                        : Color(red: 0.18, green: 0.45, blue: 0.54)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 1000))
            }
            .disabled(viewModel.isFrozenToday)
            .opacity(viewModel.isFrozenToday ? 0.7 : 1)
            .padding(.horizontal, 40)
             
            Text("1 out of two freezes are used")
                .font(.caption)
                .foregroundColor(.white.opacity(0.6))
            
            Spacer()
        }
        .background(Color.black.ignoresSafeArea())
        .onAppear {
            viewModel.generateWeek(for: Date())
            viewModel.refreshTodayFlags()
        }
        // التنقل للصفحات الجديدة
        .sheet(isPresented: $viewModel.showCalendar) {
            CalendarView()
        }
        .sheet(isPresented: $viewModel.showEditGoal) {
            EditGoalView()
        }
    }
}

#Preview {
    SecondView()
}
