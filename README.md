# Flodo Tasks - Track B

A polished, fully-functional Task Management App built with Flutter, focusing on clean UI/UX and solid local state management. Built for the Flodo AI take-home assignment.

## Features Included
- **Core Track**: Track B (The Mobile Specialist). No backend. Uses Hive for blazing-fast local persistent storage.
- **Stretch Goal**: Debounced Autocomplete Search. Features a 300ms debounce when typing and highlights the matched text natively in the list UI.
- **Bonus UI**: Clean Material 3 design, nice typography (Google Fonts - Inter), Draft State functionality on the Create screen (preserves what you type if you swipe back/cancel).
- **Simulated Delays**: 2-second delays on Create/Update with explicit disabled Save buttons and loading spinners, ensuring a completely un-frozen UI.
- **Blocked State**: Visually distinct (greyed-out) tasks when they are blocked by a separate, uncompleted task.

## Setup Instructions
1. Ensure you have Flutter installed (tested on Flutter 3.x+).
2. Clone or open the project folder `flodo_tasks`.
3. Run `flutter pub get` to fetch dependencies.
4. Run `dart run build_runner build -d` to generate the local storage Hive adapters if they are missing (already included in the repo).
5. Run the app on an Android/iOS emulator or just natively on Windows `flutter run -d windows`.

## AI Usage Report
I utilized Antigravity AI pair programmer for this project. 
- **Helpful AI Usage**: AI significantly fast-tracked the boilerplate by generating the `Hive` data models, `provider` setup, and the Debounce logic all in a few passes. The most helpful prompts were structuring the `ListView` UI logic for the Blocked State out of the box.
- **Hallucinations**: There were no major hallucinations, although the initial search highlight logic needed a small tweak to correctly format the split TextSpans when searching for lowercase letters in uppercase titles. This was quickly resolved by adding `toLowerCase` checks.

## Demo Video
*(Insert Google Drive link here)*
