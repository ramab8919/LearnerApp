import SwiftUI

// الصفحة الأولى - شاشة البداية
struct FirstUIView: View {
    @StateObject private var store = ProgressStore.shared
    @State private var selectedPeriod: String = "Week"
    @State private var userGoal: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color("logo").ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Spacer().frame(height: 40)
                    
    //logo
                    ZStack {
                        Circle()
                            .stroke(Color.orange, lineWidth: 1)
                            .frame(width: 109, height: 109)
                        
                        Image(systemName: "flame.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.orange)
                    }
                    .padding(.top, 20)
                    // قسم الترحيب والنصوص
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hello Learner")
                            .font(.title)
                            .bold()
                            .foregroundColor(.white)
                        
                        Text("This app will help you learn everyday!")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 30)
                    .padding(.top, 20)
                    // إدخال الهدف
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn")
                            .foregroundColor(.white)
                            .font(.headline)
                        
                        // نفس شكل حقل الإدخال في EditGoalView
                        TextField("Enter your goal", text: $userGoal)
                            .textFieldStyle(.roundedBorder)
                            .padding(.horizontal, 2)
                    }
                    .padding(.horizontal, 30)
                    .padding(.top, 10)
                    
                    // اختيار المدة (Week / Month / Year)
                    VStack(alignment: .leading, spacing: 10) {
                        Text("I want to learn it in a")
                            .foregroundColor(.white)
                            .bold()
                        
                        HStack(spacing: 12) {
                            ForEach(["Week", "Month", "Year"], id: \.self) { p in
                                Button(action: {
                                    selectedPeriod = p
                                }) {
                                    Text(p)
                                        .fontWeight(.semibold)
                                        .frame(width: 98, height: 48)
                                        .background(selectedPeriod == p ? Color.orange : Color.white.opacity(0.12))
                                        .foregroundColor(.white)
                                        .cornerRadius(1000)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                    // زر البدء
                    NavigationLink(destination: SecondView()) {
                        Text("Start learning")
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .frame(width: 182, height: 48)
                            .background(Color.orange)
                            .cornerRadius(1000)
                    }
                    .buttonStyle(.plain)
                    .padding(.bottom, 40)
                    .simultaneousGesture(TapGesture().onEnded {
                        // استخدم أسماء الخصائص الصحيحة في ProgressStore
                        store.learningGoal = userGoal
                        store.learningPeriod = selectedPeriod
                    })
                }
            }
        }
    }
}

#Preview {
    FirstUIView()
}
