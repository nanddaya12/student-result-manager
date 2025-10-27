# UI Improvements TODO

## 1. Update Dependencies
- Add google_fonts, flutter_svg, flutter_animate to pubspec.yaml

## 2. Create Custom Theme
- Create lib/core/theme.dart with custom ThemeData, dark mode support, and google_fonts

## 3. Restructure App Navigation
- Update lib/app.dart to include bottom navigation bar for Home, Assignments, Timetable
- Change from route-based to stateful navigation with IndexedStack

## 4. Enhance Home Page
- Redesign lib/features/home/home_page.dart with Cards, icons, animations

## 5. Improve Login Page
- Update lib/features/auth/login_page.dart with better form validation, icons, styling

## 6. Upgrade Assignments Page
- Enhance lib/features/assignments/assignments_page.dart with cards, better dialog

## 7. Style Timetable Page
- Improve lib/features/timetable/timetable_page.dart with grid or better layout

## 8. Testing and Analysis
- Run flutter pub get
- Test on emulator/device
- Run flutter analyze and fix issues
