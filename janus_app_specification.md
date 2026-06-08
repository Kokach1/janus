# Janus App - Comprehensive Build Specification

This document synthesizes the core requirements, design aesthetics, UI/UX configurations, and technical stacks derived from the initial project definition and provided HTML/Tailwind mockups. Use this markdown file as a master reference or prompt to generate the Flutter codebase for Janus.

---

## 1. Project Overview
* **App Name:** Janus
* **App Type:** Mobile Application (Offline-first)
* **Target Audience:** College Students
* **Core Purpose:** Smart timetable and leave tracking app with daily widgets, period-wise attendance, and analytical reporting.

### 1.1 Technical Stack
* **Frontend:** Flutter
* **Backend:** None (100% on-device)
* **Database/Local Storage:** Hive or SQLite (Room-equivalent for Flutter)
* **OS Support:** Android (Primary focus)
* **Native Components:** Android Home Screen App Widget (via HomeWidget or similar Flutter plugin)

---

## 2. Global Design System & Theming
The app utilizes a dark, modern, "Cyber-Brutalist" & glassmorphism aesthetic tailored for students.

### 2.1 Color Palette
* **Background/Surface:** `#121212`, `#141218`, `#0F0D13`
* **Primary (Accents):** `#CFBCFF`, `#6750a4`, `#e9ddff`
* **Violet Core (Highlights/Glows):** `#CE3FFF`
* **Mint Core (Success/Attendance):** `#00FFA3`, `#10B981`
* **Danger/Error (Missed/Absent):** `#EF4444`, `#FFB4AB`
* **Surface Containers (Cards/Panels):** `#211f24`, `#2b292f`
* **Glassmorphism Effect:** `rgba(86, 23, 102, 0.15)` with `backdrop-filter: blur(16px)` and subtle white inner glow borders `rgba(255, 255, 255, 0.08)`.

### 2.2 Typography
* **Headlines (`h1`, `h2`, `h3`):** *Clash Display* (Weights: 500, 600)
* **Numbers, Displays, Labels:** *Space Grotesk* (Weights: 400, 500)
* **Body Text (`lg`, `md`, `sm`):** *Manrope* or *Satoshi* (Weights: 400, 500, 600)

### 2.3 Component Styling
* **Icons:** Material Symbols Outlined (Rounded)
* **Buttons/Cards:** Highly rounded corners (`24px` for large panels, `12px/16px` for standard cards). Active scale animations (`scale 0.95` on tap).
* **Effects:** Heavy use of inset shadows, violet/mint drop shadows for glowing aesthetics.

---

## 3. Core Features Breakdown

### 3.1 Timetable Management
* **Working Days:** Monday to Friday.
* **Periods:** 6 predefined periods (09:00 - 16:00).
* **Functionality:** 
  * "Weekly Rhythm" drag-and-drop builder to assign courses.
  * Options to copy, edit, or reset timetables.
* **UI Representation:** 2D scrollable grid with days on the X-axis and time on the Y-axis. Drag-and-drop slots. A horizontal line indicating the current real-time progress.

### 3.2 Subject Management
* **Data Fields:** Subject Name, Teacher Name (optional), Color Code, Short Name.
* **Functionality:** Add, Edit, Delete, select from dropdown while building the timetable.

### 3.3 Leave & Attendance Tracker
* **Leave Types:** General Leave, Duty Leave.
* **Logic Flow:** 
  1. Select a Date (Horizontal scrolling pill selector).
  2. Choose Leave Type (Segmented control).
  3. Show the timetable for that specific date.
  4. User selectively check/unchecks missed or excused periods.
  5. Add optional notes & Save entry.

### 3.4 Reports & Analytics
* **Total Attendance:** Represented by a massive glowing gauge chart (e.g., Target vs Actual %).
* **Stats:** Count for classes attended vs classes missed.
* **Subject Breakdown:** Linear progress bars mapped by subject evaluating isolated attendance percentages.
* **Recent Logs:** History listing recent absences, duty leaves, or present stats chronologically.

---

## 4. Screen-by-Screen UI Specification

### 4.1 Loading / Splash Screen
* **Visuals:** Huge glowing purple blurred orb behind a central logo.
* **Text:** "power to see the past and the future" with loading animated bar.

### 4.2 Home Dashboard
* **Top App Bar:** "Janus" logo with user avatar.
* **Hero Section:** Large glowing glass-panel button saying "Mark Leave".
* **Quick Stats:** "Pending Tasks" and "Days Streak".
* **Leave Management Mini-Calendar:** A unified month view demonstrating which days have active leaves visually marked with purple circles.
* **Bottom Navigation:** Fixed glass-panel with Dashboard, Timetable, Tasks, Reports. 

### 4.3 Mark Leave Screen
* **Date Selection:** Horizontal scroll of day pills (e.g., MON 12, TUE 13). Active day is colored in Violet.
* **Leave Type Selector:** Segmented toggle for General Leave vs. Duty Leave.
* **Class Selection List:** Daily schedule is pulled up. Each class acts as a checklist item. Selected items light up with bright "Mint" checks.
* **Submit:** Fixed bottom sticky button spanning the screen width.

### 4.4 Timetable Editor (Weekly Rhythm)
* **Header:** Week paginator (e.g., Oct 24 - 30).
* **Grid:** X-axis header for Mon-Sun, Y-axis marks hours (08:00... 14:00+).
* **Blocks:** Timetable periods are absolute positioned blocks within the grid allowing dragging indicating timespan and subject info.
* **FAB:** Floating Action Button (bottom right) to spawn the subject addition or editing modal.

### 4.5 Reports & Analytics
* **Gauge Chart Hero:** Shows overarching attendance percentage.
* **Cards:** Counters for "Classes Attended" & "Classes Missed".
* **Subject Breakdown:** Multi-colored linear progress tracks assessing class performance against a minimum requirement threshold.
* **Leave History Filter:** Chips to parse logs via (All, General Leave, Duty Leave).

### 4.6 Android App Widget (Home Screen)
* **Dimensions:** 4x2 standard layout support.
* **UI Structure:** Glass panel featuring a horizontal timeline.
* **Current Marker:** A real-time vertical line showing current progression through the schedule.
* **Blocks:** Displays Past Classes (dimmed), Current Class (highlighted with room number), and Future Classes mapped across the timeline grid.

---

## 5. Development Strategy (For AI/Engineers)
1. **Setup Flutter:** Initialize routing, state management (Provider/Riverpod), and local database (Hive) config.
2. **Implement Design System:** Create central `theme.dart`, adding Google Fonts (Manrope, Space Grotesk, Clash Display) and hex colors. Configure custom glassmorphic container widgets to be heavily reused.
3. **Database Layer:** Build Hive models for `Subject`, `TimetableSession`, `LeaveEntry`.
4. **Build Screens:** Incrementally map the layouts (Dashboard -> Mark Leave -> Timetable Setup -> Analytics).
5. **Widget Deployment:** Use `home_widget` package to build the layout in native Android XML or compose to match the UI spec, syncing data natively via platform channels on app background intervals.
