
I built the main parts of the app myself, including:
 FirstUIView – the welcome screen where the user enters their learning goal and selects how long they want to learn it (Week, Month, or Year).
 SecondView – the main screen that shows progress, streaks, and the user’s goal (like “Learning Swift”).
 EditGoalView – a page to edit the learning goal and reset progress if needed.
 Freeze feature – allows users to freeze a day without losing their streak.
 Custom design – with an orange flame logo, rounded buttons, and a clean modern UI built fully in SwiftUI.
The app uses MVVM architecture and a shared ProgressStore to manage all user data (goal, period, learned and frozen days).
