import SwiftUI

// هذي الصفحة مسؤولة عن تعديل القول وتصفير التقدم
struct EditGoalView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var store = ProgressStore.shared

    // ننسخ القيم الحالية عشان المستخدم يقدر يعدلها
    @State private var newGoal: String = ""
    @State private var newPeriod: String = ""
    @State private var showConfirmation = false

    var body: some View {
        VStack(spacing: 25) {
            
            Text("Edit Goal")
                .font(.title2)
                .bold()
                .padding(.top)
            
            // حقل تعديل الهدف
            VStack(alignment: .leading, spacing: 8) {
                Text("Your Goal")
                    .font(.headline)
                TextField("Enter new goal", text: $newGoal)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal)
            
            // اختيار المدة الجديدة
            VStack(alignment: .leading, spacing: 8) {
                Text("Learning Period")
                    .font(.headline)
                
                HStack(spacing: 12) {
                    ForEach(["Week", "Month", "Year"], id: \.self) { p in
                        Button(action: { newPeriod = p }) {
                            Text(p)
                                .fontWeight(.semibold)
                                .frame(width: 98, height: 48)
                                .background(newPeriod == p ? Color.orange : Color.gray.opacity(0.15))
                                .foregroundColor(.white)
                                .cornerRadius(1000)
                        }
                    }
                }
            }
            .padding(.horizontal)

            Spacer()

            // زر التحديث والتصفير
            Button(action: {
                store.learningGoal = newGoal
                store.learningPeriod = newPeriod
                store.resetAllProgress()
                showConfirmation = true
            }) {
                Text("Update & reset progress")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(width: 260, height: 48)
                    .background(Color.orange)
                    .cornerRadius(1000)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 40)
            .alert("Goal updated successfully!", isPresented: $showConfirmation) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Your goal and progress have been updated.")
            }
        }
        .onAppear {
            // نعبّي الحقول بالقيم الحالية من ProgressStore
            newGoal = store.learningGoal
            newPeriod = store.learningPeriod
        }
        .padding()
        .background(Color.black.ignoresSafeArea())
        .foregroundColor(.white)
    }
}

#Preview {
    EditGoalView()
}
