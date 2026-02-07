# Ralph Tasks: Migraine Timer

A minimal-friction web app for tracking migraines with one-tap start/stop, history, calendar, charts, and CSV export. PWA functionality added at the very end.

---

## Task Dependency Graph

```
P0-1 (HTML Structure + CSS Theme)
    └── P0-2 (App Layout + Bottom Nav)
            └── P0-3 (Timer Button + State Management)
                    └── P0-4 (Start/Stop + Timer Display)
                            └── P0-5 (Edit Modal UI)
                                    └── P0-6 (End Migraine Flow)
                                            └── P0-7 (Recent History List)
                                                    └── P0-8 (Swipe to Delete)
                                                            └── P0-9 (Data View - Table Tab)
                                                                    └── P0-10 (Calendar Tab - Grid)
                                                                            └── P0-11 (Calendar Navigation + Day Tap)
                                                                                    └── P0-12 (Chart Tab - Bar Chart)
                                                                                            └── P0-13 (Export CSV)
                                                                                                    └── P0-14 (Google Sheets + Import CSV)
                                                                                                            └── P0-15 (Edge Cases + Polish)
                                                                                                                    └── P0-16 (PWA Setup - Final)
```

---

## Tasks

### P0-1: HTML Structure and CSS Theme

Create the basic HTML structure with the very dim dark theme foundation.

**What to do:**
- Create `index.html` with HTML5 doctype, lang="en", viewport meta tag
- Add `<style>` section in `<head>` with CSS reset (box-sizing, margin, padding)
- Define all CSS custom properties in `:root` from UI-SPECS.md:
  - `--bg-primary: #0d0d0d` (nearly black background)
  - `--bg-secondary: #1a1a1a` (cards, elevated surfaces)
  - `--bg-tertiary: #252525` (subtle differentiation)
  - `--text-primary: #8a8a8a` (main text - dim gray)
  - `--text-secondary: #5a5a5a` (secondary text)
  - `--text-disabled: #3a3a3a` (disabled state)
  - `--button-inactive: #3a3a3a` (start button)
  - `--button-active: #252525` (stop button)
  - `--button-text: #7a7a7a`
  - Accent colors for calendar: `--accent-1` through `--accent-4`
  - `--delete-color: #4a2a2a` (muted red)
  - Spacing: `--space-1` through `--space-12`
  - Font sizes: `--text-xs` through `--text-2xl`
- Set body styles: background `--bg-primary`, color `--text-primary`, system font stack
- Add empty `<script>` section at end of body for JavaScript
- Start a local server: `python3 -m http.server 8080`

**Files to create:**
- index.html

**Acceptance criteria:**
- HTML file loads without errors at http://localhost:8080
- Page has nearly black background (#0d0d0d)
- All CSS variables defined in :root
- No console errors
- **TEST:** Use `chrome-devtools_navigate_page` to load http://localhost:8080
- **TEST:** Use `chrome-devtools_take_snapshot` to verify page renders
- **TEST:** Use `chrome-devtools_evaluate_script` with `getComputedStyle(document.body).backgroundColor` to verify dark background
- **TEST:** Use `chrome-devtools_list_console_messages` to verify no errors

**Depends on:** Nothing

---

### P0-2: App Layout with Bottom Navigation

Create the app shell with fixed bottom navigation to switch between Timer and Data views.

**What to do:**
- Add main container div that fills viewport height minus nav
- Create Timer view section (id="timer-view") - visible by default
- Create Data view section (id="data-view") - hidden by default
- Add fixed bottom navigation bar:
  - Height: 60px + safe-area-inset-bottom
  - Two equal-width tabs: Timer and Data
  - Use simple unicode icons: ⏱ for Timer, 📊 for Data
  - Style with --bg-primary background, --bg-tertiary border-top
- Add CSS for tab styling:
  - --text-secondary for inactive tabs
  - --text-primary for active tab with 2px underline
  - Flexbox for equal spacing
- Add JavaScript for view switching:
  - Click handlers on tabs
  - Toggle visibility of views
  - Update active tab indicator
  - Store current view in state object

**Files to modify:**
- index.html

**Acceptance criteria:**
- Bottom nav fixed at bottom of screen
- Two tabs visible with icons: "⏱ Timer" and "📊 Data"
- Tapping Timer shows timer view, hides data view
- Tapping Data shows data view, hides timer view
- Active tab has underline indicator
- Content area scrollable, nav stays fixed
- **TEST:** Use `chrome-devtools_take_snapshot` to verify nav and both view containers exist
- **TEST:** Use `chrome-devtools_click` on Data tab
- **TEST:** Use `chrome-devtools_take_snapshot` to verify data-view is visible
- **TEST:** Use `chrome-devtools_click` on Timer tab
- **TEST:** Use `chrome-devtools_take_snapshot` to verify timer-view is visible

**Depends on:** P0-1

---

### P0-3: Timer Button and State Management

Create the main timer button and implement core state management with localStorage.

**What to do:**
- Create state management:
  ```javascript
  const state = {
    entries: [],
    activeMigraine: null,
    preferences: { chartMode: 'duration' },
    currentView: 'timer'
  };
  ```
- Add functions:
  - `generateUUID()` - use crypto.randomUUID() with fallback
  - `loadState()` - load from localStorage keys on page load
  - `saveEntries()` - save entries array to `migraine-timer-entries`
  - `saveActiveMigraine()` - save to `migraine-timer-active`
  - `savePreferences()` - save to `migraine-timer-preferences`
- Create timer button in timer-view:
  - Circular, 200x200px
  - Centered horizontally
  - Margin from top for comfortable reach
  - Class for inactive state: --button-inactive background, "Start" text
  - Class for active state: --button-active background, "Stop" text
  - Font size: --text-2xl
- Style button with border-radius: 50%, no border
- Call loadState() on DOMContentLoaded
- Update button appearance based on state.activeMigraine

**Files to modify:**
- index.html

**Acceptance criteria:**
- Button is 200x200px and circular
- Button centered in timer view
- Button shows "Start" with light gray background when no active migraine
- State loads from localStorage on page load
- generateUUID() returns valid UUID string
- **TEST:** Use `chrome-devtools_take_snapshot` to find button element
- **TEST:** Use `chrome-devtools_evaluate_script` with `document.querySelector('.timer-button').offsetWidth` to verify 200px
- **TEST:** Use `chrome-devtools_evaluate_script` to verify state object exists

**Depends on:** P0-2

---

### P0-4: Start/Stop Migraine and Timer Display

Implement starting and stopping migraine tracking with elapsed time display.

**What to do:**
- Add timer display element below button:
  - Hidden when no active migraine
  - Shows elapsed time in "Xh Ym" format
  - Font size: --text-xl
  - Color: --text-secondary
- Add `formatDuration(ms)` function:
  - Takes milliseconds, returns "Xh Ym" string
  - Handle 0 → "0h 0m"
  - Handle 24h+ correctly
- Add `startMigraine()` function:
  - Create activeMigraine: { id: uuid, startTime: new Date().toISOString() }
  - Save to localStorage
  - Update button to active state
  - Start timer interval
  - Show timer display
- Add `updateTimerDisplay()` function:
  - Calculate elapsed from activeMigraine.startTime
  - Update display text
- Add `stopMigraine()` function:
  - Record endTime
  - Clear timer interval
  - Will open modal (implemented in P0-6)
- Start 60-second interval when migraine active
- On page load, if activeMigraine exists:
  - Resume timer display immediately
  - Start interval
- Add click handler to button that calls start or stop based on state

**Files to modify:**
- index.html

**Acceptance criteria:**
- Clicking Start creates activeMigraine in localStorage
- Button changes to "Stop" with dark gray background
- Timer display appears showing "0h 0m" initially
- Timer updates every 60 seconds
- Page refresh during active migraine: timer resumes correctly
- formatDuration handles 24h+ durations
- **TEST:** Use `chrome-devtools_click` on Start button
- **TEST:** Use `chrome-devtools_take_snapshot` to verify button now says "Stop"
- **TEST:** Use `chrome-devtools_evaluate_script` with `localStorage.getItem('migraine-timer-active')` to verify not null
- **TEST:** Use `chrome-devtools_take_snapshot` to verify timer display shows "0h 0m"
- **TEST:** Use `chrome-devtools_navigate_page` with type="reload"
- **TEST:** Use `chrome-devtools_take_snapshot` to verify timer still shows and button says "Stop"

**Depends on:** P0-3

---

### P0-5: Edit Modal UI

Create the edit modal component for viewing and editing migraine details.

**What to do:**
- Create modal HTML structure:
  - Backdrop div (fixed, full screen, semi-transparent black)
  - Modal container (fixed bottom, slides up, --bg-secondary, rounded top corners)
  - Close button (X) in top right corner, 44x44px touch target
  - Form inside modal with padding
- Add form fields:
  - Label + datetime-local input for "Start Time"
  - Label + datetime-local input for "End Time"
  - Label + 5 severity buttons (1-5) in a row
  - Label + textarea for "Notes"
  - Error message div (hidden by default, for validation)
- Style severity buttons:
  - 44x44px each, --bg-tertiary background
  - Gap between buttons
  - Selected state: --accent-2 background
- Add action buttons at bottom:
  - Delete button (left, --delete-color) - hidden by default
  - Cancel button (--bg-tertiary)
  - Save button (--bg-tertiary)
- Add modal functions:
  - `openModal(entry)` - show modal, populate fields if entry provided
  - `closeModal()` - hide modal, clear form
  - Store currently editing entry in state
- Severity selection:
  - Clicking number selects it (fill background)
  - Clicking again deselects (back to default)
- Modal hidden by default (display: none on backdrop)

**Files to modify:**
- index.html

**Acceptance criteria:**
- Modal structure exists but is hidden
- openModal() shows modal with backdrop
- closeModal() hides modal
- All form fields present and styled
- Severity buttons are 44x44px
- Close button closes modal
- Cancel button closes modal
- Delete button hidden when no entry passed to openModal
- Delete button visible when editing existing entry
- **TEST:** Use `chrome-devtools_evaluate_script` to call `openModal()`
- **TEST:** Use `chrome-devtools_take_snapshot` to verify modal visible with all fields
- **TEST:** Use `chrome-devtools_click` on a severity button
- **TEST:** Use `chrome-devtools_take_snapshot` to verify button shows selected state
- **TEST:** Use `chrome-devtools_click` on close button
- **TEST:** Use `chrome-devtools_take_snapshot` to verify modal hidden

**Depends on:** P0-4

---

### P0-6: End Migraine Flow with Modal

Implement stopping a migraine, opening the modal, and saving entries.

**What to do:**
- Modify `stopMigraine()` to:
  - Calculate endTime as current timestamp
  - Create entry object: { id, startTime, endTime, severity: null, notes: '' }
  - Store as state.editingEntry
  - Open modal with this entry
- Add `saveEntry()` function:
  - Get values from form (start, end, severity, notes)
  - Validate: end must be after start
  - If invalid, show error message, don't close modal
  - If valid:
    - If this is new entry (from stopping migraine): add to entries array
    - If editing existing: update in entries array
    - Save entries to localStorage
    - Clear activeMigraine if was new entry
    - Close modal
    - Re-render history list (P0-7)
- Wire up Save button to saveEntry()
- Add validation error display:
  - Error div shows "End time must be after start time"
  - Error clears when user changes times
- Populate form fields in openModal():
  - Convert ISO strings to datetime-local format
  - Set severity buttons based on entry.severity
  - Set notes textarea

**Files to modify:**
- index.html

**Acceptance criteria:**
- Clicking Stop (when migraine active) opens modal
- Modal shows start and end times pre-filled
- Changing severity updates selection
- Save with valid times: adds entry to localStorage, clears activeMigraine
- Save with invalid times: shows error, modal stays open
- After save: button shows "Start" again
- **TEST:** First start a migraine with `chrome-devtools_click`
- **TEST:** Use `chrome-devtools_click` on Stop button
- **TEST:** Use `chrome-devtools_take_snapshot` to verify modal opened with times
- **TEST:** Use `chrome-devtools_click` on Save button
- **TEST:** Use `chrome-devtools_evaluate_script` with `localStorage.getItem('migraine-timer-entries')` to verify entry saved
- **TEST:** Use `chrome-devtools_evaluate_script` with `localStorage.getItem('migraine-timer-active')` to verify null
- **TEST:** Use `chrome-devtools_take_snapshot` to verify button shows "Start"

**Depends on:** P0-5

---

### P0-7: Recent History List

Display the 3 most recent migraine entries below the timer button.

**What to do:**
- Add history container div below timer display in timer-view
- Create `renderHistoryList()` function:
  - Get entries sorted by startTime descending
  - Take first 3
  - Generate HTML for each row
- Each row shows:
  - Date: format as "Jan 15" using formatDate()
  - Start Time: format as "2:30 PM" using formatTime()
  - Duration: use formatDuration()
  - Severity: dots ●●●○○ using renderSeverityDots()
  - Edit button: pencil icon or "✎"
- Add helper functions:
  - `formatDate(isoString)` → "Jan 15"
  - `formatTime(isoString)` → "2:30 PM"
  - `renderSeverityDots(severity)` → "●●○○○" (filled up to severity, empty rest)
- Style rows:
  - --bg-secondary background
  - Padding for touch comfort
  - Border-bottom separator
  - Row height at least 56px
- Add "Show More" button at bottom:
  - Only visible if entries.length > 0
  - Clicking switches to Data view (Table tab)
- Empty state:
  - If no entries, show "No migraines recorded yet"
- Add click handler on rows:
  - Clicking row opens modal with that entry
- Call renderHistoryList() after any entry changes

**Files to modify:**
- index.html

**Acceptance criteria:**
- History area shows below timer
- Displays 3 most recent entries max
- Each row has: date, time, duration, severity dots, edit button
- Empty state shows when no entries
- "Show More" visible when entries exist
- Clicking "Show More" switches to Data view
- Clicking row opens edit modal with that entry's data
- **TEST:** Use `chrome-devtools_evaluate_script` to add 5 test entries to localStorage
- **TEST:** Use `chrome-devtools_navigate_page` with reload
- **TEST:** Use `chrome-devtools_take_snapshot` to verify 3 entries shown
- **TEST:** Use `chrome-devtools_click` on first row
- **TEST:** Use `chrome-devtools_take_snapshot` to verify modal shows with correct data
- **TEST:** Use `chrome-devtools_click` on Cancel to close modal
- **TEST:** Use `chrome-devtools_click` on "Show More"
- **TEST:** Use `chrome-devtools_take_snapshot` to verify Data view is active

**Depends on:** P0-6

---

### P0-8: Swipe to Delete

Implement swipe-to-delete gesture for history and table entries.

**What to do:**
- Add swipe detection to entry rows:
  - Track touchstart, touchmove, touchend
  - Calculate horizontal delta
  - If delta < -80px (swiped left enough), reveal delete button
  - If released before threshold, spring back
- Create delete button:
  - 80px wide, --delete-color background
  - "Delete" text centered
  - Position: absolute right, hidden by default
  - Revealed by translating row content left
- Add CSS transition for smooth animation
- Create `showConfirmDialog(message, onConfirm)` function:
  - Similar to modal: backdrop + centered dialog
  - Title: "Delete Entry?"
  - Message: "This will permanently remove this migraine record."
  - Buttons: Cancel (closes) and Delete (calls onConfirm)
- Add `deleteEntry(id)` function:
  - Filter entry out of entries array
  - Save to localStorage
  - Re-render affected lists
- Wire delete button click to show confirmation
- Confirmation Delete button calls deleteEntry()

**Files to modify:**
- index.html

**Acceptance criteria:**
- Swiping left on row reveals red delete button
- Not completing swipe springs back
- Tapping delete shows confirmation dialog
- Canceling closes dialog, row springs back
- Confirming deletes entry from localStorage
- History list updates after deletion
- **TEST:** Use `chrome-devtools_evaluate_script` to add a test entry
- **TEST:** Use `chrome-devtools_navigate_page` with reload
- **TEST:** For swipe simulation, use evaluate_script to manually set transform or call internal function
- **TEST:** Use `chrome-devtools_click` on delete button (make visible first via JS if needed)
- **TEST:** Use `chrome-devtools_take_snapshot` to verify confirmation dialog
- **TEST:** Use `chrome-devtools_click` on confirm Delete button
- **TEST:** Use `chrome-devtools_evaluate_script` to verify entry removed from localStorage

**Depends on:** P0-7

---

### P0-9: Data View - Table Tab

Create the Data view with tab navigation and full table of entries.

**What to do:**
- Add sub-tab bar in data-view:
  - Three tabs: Table, Calendar, Chart
  - Style similar to bottom nav but smaller
  - Active tab indicator
- Create tab content containers (show/hide based on active tab)
- Implement Table tab content:
  - Scrollable container
  - Reuse row rendering from history list
  - Show ALL entries (not just 3)
  - Sort by startTime descending
  - Same columns: Date, Start Time, Duration, Severity, Edit
- Add tab switching logic:
  - Store active sub-tab in state
  - Show/hide content accordingly
- Swipe-to-delete works here too (reuse from P0-8)
- Click row opens edit modal (reuse from P0-7)
- Empty state: "No migraines recorded"

**Files to modify:**
- index.html

**Acceptance criteria:**
- Data view has 3 sub-tabs: Table, Calendar, Chart
- Tab switching works
- Table tab shows all entries
- Sorted most recent first
- Same format as history (date, start, duration, severity, edit)
- Clicking row opens modal
- Swipe to delete works
- Empty state when no entries
- **TEST:** Use `chrome-devtools_click` to navigate to Data view
- **TEST:** Use `chrome-devtools_take_snapshot` to verify 3 sub-tabs visible
- **TEST:** Use `chrome-devtools_click` on Calendar tab then Table tab
- **TEST:** Use `chrome-devtools_take_snapshot` to verify table content

**Depends on:** P0-8

---

### P0-10: Calendar Tab - Grid and Highlighting

Create the monthly calendar grid with migraine day highlighting.

**What to do:**
- Create Calendar tab content:
  - Header row: left arrow, "Month Year", right arrow
  - Weekday header row: Su Mo Tu We Th Fr Sa
  - 6 rows x 7 columns grid for days
- Store current viewing month in state: { year, month }
- Create `renderCalendar()` function:
  - Calculate first day of month (what weekday)
  - Calculate days in month
  - Generate day cells with correct offset
  - Empty cells for days outside month
- Calculate migraine intensity per day:
  - Get all entries for visible month
  - For each day, sum total migraine minutes
  - Find max value in month
  - Assign intensity 1-4: 0-25%, 25-50%, 50-75%, 75-100% of max
  - Apply background color: --accent-1 through --accent-4
- Style calendar:
  - Day cells equal width (1/7 of container)
  - Day cell height: 48px for touch target
  - Grid gap for visual separation
  - Today's date could have subtle ring/border

**Files to modify:**
- index.html

**Acceptance criteria:**
- Calendar tab shows monthly grid
- Header shows current month and year
- Days arranged correctly for the month
- Days with migraines are highlighted
- Intensity varies (4 levels) based on relative migraine time
- Days without migraines: default background
- **TEST:** Use `chrome-devtools_evaluate_script` to add test entries on various days of current month
- **TEST:** Use `chrome-devtools_click` to navigate to Calendar tab
- **TEST:** Use `chrome-devtools_take_snapshot` to verify calendar grid exists
- **TEST:** Verify highlighted days match test data days

**Depends on:** P0-9

---

### P0-11: Calendar Navigation and Day Tap

Add month navigation and day tap interaction.

**What to do:**
- Add click handlers to arrow buttons:
  - Left arrow: go to previous month
  - Right arrow: go to next month
  - Update state.calendarMonth
  - Re-render calendar
- Add swipe gesture for month navigation:
  - Swipe left → next month
  - Swipe right → previous month
  - Reuse touch detection pattern from swipe-to-delete
- Add day tap handler:
  - Create popup/panel for day details
  - Position near tapped day or fixed at bottom
  - List all migraines that STARTED on that day
  - Each entry shows time and duration
  - Tapping entry opens edit modal
- Popup close:
  - Tap outside popup closes it
  - Or include close button
- Handle non-highlighted days:
  - Either do nothing or show "No migraines this day"

**Files to modify:**
- index.html

**Acceptance criteria:**
- Arrow buttons change displayed month
- Swipe gestures change month
- Month/year header updates
- Highlights recalculate for new month
- Tapping highlighted day shows popup with entries
- Each entry in popup tappable to edit
- Popup closes when tapping outside
- **TEST:** Use `chrome-devtools_click` on right arrow
- **TEST:** Use `chrome-devtools_take_snapshot` to verify month changed
- **TEST:** Use `chrome-devtools_click` on left arrow to go back
- **TEST:** Use `chrome-devtools_click` on a highlighted day
- **TEST:** Use `chrome-devtools_take_snapshot` to verify popup with entries

**Depends on:** P0-10

---

### P0-12: Chart Tab - Bar Chart

Create the 8-week bar chart with duration/count toggle.

**What to do:**
- Create Chart tab content:
  - Canvas element for drawing
  - Toggle buttons below: "Duration" and "Count"
- Handle high DPI:
  - Set canvas width/height based on container
  - Scale by devicePixelRatio
  - Set CSS width/height to logical size
- Calculate weekly data:
  - Get current date
  - Calculate start of each of the last 8 weeks (Monday start or Sunday)
  - For each week, sum duration OR count entries
- Create `renderChart()` function:
  - Clear canvas
  - Draw horizontal bars:
    - Y position based on week index (most recent at top)
    - Bar width proportional to value / max value
    - Label on left: "Jan 8-14" format
    - Value on right: "12.5h" or "5"
  - Use --accent-2 for bar color
  - Use --text-secondary for labels
- Toggle buttons:
  - Style as pill buttons
  - Active one has different background
  - Click changes state.preferences.chartMode
  - Save to localStorage
  - Re-render chart
- Empty state: "No data to display"

**Files to modify:**
- index.html

**Acceptance criteria:**
- Canvas renders 8 horizontal bars
- Week labels on left (date ranges)
- Bar lengths proportional to values
- Duration mode shows hours (e.g., "12.5h")
- Count mode shows integers (e.g., "5")
- Toggle switches between modes
- Preference saved to localStorage
- Empty state shown when no data
- **TEST:** Use `chrome-devtools_evaluate_script` to add entries across multiple weeks
- **TEST:** Use `chrome-devtools_click` to navigate to Chart tab
- **TEST:** Use `chrome-devtools_take_snapshot` to verify canvas and toggles exist
- **TEST:** Use `chrome-devtools_click` on Count toggle
- **TEST:** Use `chrome-devtools_take_snapshot` to verify it's now selected
- **TEST:** Use `chrome-devtools_evaluate_script` to check localStorage preferences

**Depends on:** P0-11

---

### P0-13: Export CSV

Implement CSV export functionality.

**What to do:**
- Add Export/Import section below tabs in Data view:
  - "Export CSV" button
  - "Open in Google Sheets" button (P0-14)
  - "Import CSV" button (P0-14)
- Create `generateCSV()` function:
  - Headers: id, date, day_of_week, week_number, start_time, end_time, start_datetime_iso, end_datetime_iso, duration_minutes, duration_formatted, severity, notes
  - For each entry, format all fields:
    - date: "2024-01-15"
    - day_of_week: "Monday"
    - week_number: ISO week number
    - start_time, end_time: "14:30", "18:45"
    - duration_minutes: integer
    - duration_formatted: "4h 15m"
    - severity: number or empty
    - notes: escape quotes/commas properly
- Create `downloadCSV()` function:
  - Generate CSV string
  - Create Blob with type "text/csv"
  - Create download link
  - Set filename: `migraine-data-YYYY-MM-DD.csv`
  - Programmatically click link
  - Revoke blob URL after
- Wire Export button to downloadCSV()

**Files to modify:**
- index.html

**Acceptance criteria:**
- Export CSV button visible in Data view
- Clicking downloads a .csv file
- Filename includes current date
- CSV has all required columns
- Data formatted correctly
- Notes with commas/quotes escaped properly
- Empty severity shows empty value, not "null"
- **TEST:** Use `chrome-devtools_evaluate_script` to add entries with various data including notes with commas
- **TEST:** Use `chrome-devtools_click` on Export CSV button
- **TEST:** Verify download initiated (may need to check via evaluate_script for blob creation)

**Depends on:** P0-12

---

### P0-14: Google Sheets and Import CSV

Implement Google Sheets opening and CSV import.

**What to do:**
- Add "Open in Google Sheets" button:
  - Generate CSV data
  - For small datasets: encode in URL and open sheets
  - For large datasets: copy to clipboard with alert/instructions
  - `https://docs.google.com/spreadsheets/create` with data parameter or clipboard
- Add "Import CSV" button:
  - Create hidden file input (accept=".csv")
  - Button click triggers file input click
- Add file change handler:
  - Read file with FileReader
  - Parse CSV text
- Create `parseCSV(text)` function:
  - Split by lines, then by comma (handle quoted values)
  - Map to entry objects
  - Required: start_datetime_iso, end_datetime_iso
  - Optional: id (generate if missing), severity, notes
- Validate parsed entries:
  - Valid ISO dates
  - End after start
- Show confirmation dialog:
  - "How would you like to import?"
  - "Replace All" - clear existing, add imported
  - "Merge" - add imported, skip duplicates (same start+end time)
  - "Cancel"
- On import success:
  - Save to localStorage
  - Re-render all views
  - Show success message
- On import error:
  - Show error dialog with details

**Files to modify:**
- index.html

**Acceptance criteria:**
- Google Sheets button opens sheets or copies to clipboard
- Import button opens file picker for .csv
- Parses exported format correctly
- Shows Replace/Merge/Cancel dialog
- Replace clears and imports
- Merge adds new, skips duplicates
- Invalid file shows error message
- UI refreshes after successful import
- **TEST:** Use `chrome-devtools_click` on Google Sheets button
- **TEST:** Verify new tab opens or clipboard action
- **TEST:** For import: use evaluate_script to simulate file input and test parse function

**Depends on:** P0-13

---

### P0-15: Edge Cases and Polish

Handle edge cases and final polish.

**What to do:**
- Test and fix midnight-spanning migraines:
  - Entry with startTime on day 1, endTime on day 2
  - Calendar should highlight both days
  - Calculate proportion of time in each day for intensity
- Test and fix long migraines:
  - 24h+, 48h+, 72h+ durations
  - Timer display handles correctly
  - Duration formatting handles correctly
- Test active migraine persistence:
  - Start migraine, close tab, reopen
  - Timer should resume from stored startTime
- Verify all empty states:
  - History list: "No migraines recorded yet"
  - Table: "No migraines recorded"
  - Calendar: normal calendar, no highlights
  - Chart: "No data to display"
- Check all touch targets are 44px+:
  - Audit all buttons, rows, tabs
  - Increase sizes if needed
- Check for console errors:
  - Walk through entire app
  - Fix any errors that appear
- Memory leak check:
  - Ensure intervals are cleared appropriately
  - No listeners piling up

**Files to modify:**
- index.html

**Acceptance criteria:**
- Midnight-spanning migraine: both days highlighted in calendar
- 48h migraine displays as "48h 0m"
- Page refresh resumes active migraine correctly
- All empty states display proper messages
- All touch targets 44px minimum
- No console errors during normal usage
- **TEST:** Use `chrome-devtools_evaluate_script` to create edge case entries (midnight span, long duration)
- **TEST:** Use `chrome-devtools_navigate_page` to reload
- **TEST:** Verify displays correctly via `chrome-devtools_take_snapshot`
- **TEST:** Use `chrome-devtools_list_console_messages` to verify no errors

**Depends on:** P0-14

---

### P0-16: PWA Setup (Final Step)

Add Progressive Web App functionality for offline use and installation.

**What to do:**
- Create `manifest.json`:
  - name: "Migraine Timer"
  - short_name: "Migraine"
  - start_url: "/"
  - display: "standalone"
  - background_color: "#0d0d0d"
  - theme_color: "#0d0d0d"
  - icons array referencing icon files
- Create `sw.js` service worker:
  - Cache name with version
  - Install event: cache index.html, manifest.json, icons
  - Fetch event: cache-first strategy
  - Return cached response or fetch from network
- Create icons directory with PNG files:
  - 192x192 and 512x512
  - Simple head silhouette design on dark background
  - Can generate programmatically with canvas or use simple shapes
- Update index.html:
  - Add link to manifest
  - Add apple-touch-icon link
  - Add theme-color meta tag (already added in P0-1)
  - Add service worker registration script
- Test PWA functionality:
  - Install prompt appears
  - App works offline

**Files to create:**
- manifest.json
- sw.js
- icons/icon-192.png
- icons/icon-512.png

**Files to modify:**
- index.html

**Acceptance criteria:**
- manifest.json valid and linked
- Service worker registers successfully
- Icons display correctly
- App can be installed (Add to Home Screen)
- After install, app works fully offline
- **NOTE:** PWA testing with Chrome DevTools MCP may be limited
- **TEST:** Use `chrome-devtools_navigate_page` to load app
- **TEST:** Use `chrome-devtools_list_console_messages` to check for registration success
- **TEST:** Manual testing may be needed for full PWA verification

**Depends on:** P0-15

---
