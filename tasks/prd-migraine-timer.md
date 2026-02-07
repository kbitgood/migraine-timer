# PRD: Migraine Timer

## Introduction

A minimal-friction web app for tracking migraines. The app is designed for use during a migraine when screen interaction should be as quick and painless as possible. The core interaction is a single button tap to start/stop tracking, with a very dim dark mode interface optimized for migraine sufferers.

The app will be built as a standard web page first, with PWA functionality added at the very end.

## Goals

- Enable one-tap migraine tracking with zero friction during a migraine
- Provide comprehensive migraine data visualization (calendar, charts, table)
- Allow data export for sharing with doctors or personal analysis
- Minimize visual stimulation with very dim, low-contrast dark theme
- (Final step) Support offline-first functionality as an installable PWA

## User Stories

### US-001: Basic HTML Structure and CSS Theme
**Description:** As a developer, I need the basic HTML structure with the very dim dark theme so I have a foundation to build on.

**Acceptance Criteria:**
- [ ] Create `index.html` with HTML5 structure and viewport meta
- [ ] Define CSS custom properties for all colors per UI-SPECS.md
- [ ] Background is nearly black (#0d0d0d)
- [ ] Text is dim gray (#8a8a8a), not white
- [ ] All colors are low-contrast and muted
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-002: App Layout with Bottom Navigation
**Description:** As a user, I want to switch between Timer and Data views so I can track migraines or view history.

**Acceptance Criteria:**
- [ ] Fixed bottom navigation bar with Timer and Data tabs
- [ ] Tab icons and labels visible
- [ ] Active tab has visual indicator
- [ ] Tapping tab switches view instantly (no page reload)
- [ ] Safe area insets respected for notched phones
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-003: Main Timer Button and State Management
**Description:** As a user, I want a large obvious button so I can start tracking a migraine with one tap.

**Acceptance Criteria:**
- [ ] Circular button, 200x200px
- [ ] Light gray color (#3a3a3a) when inactive
- [ ] Shows "Start" text
- [ ] Centered on screen above history area
- [ ] Touch target exceeds 44x44px minimum
- [ ] State object initialized with entries, activeMigraine, preferences
- [ ] State loads from localStorage on page load
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-004: Start and Stop Migraine Tracking
**Description:** As a user, I want to tap the button to start/stop tracking so my migraine timing is recorded.

**Acceptance Criteria:**
- [ ] Tapping Start button records current timestamp
- [ ] Active migraine stored in localStorage (`migraine-timer-active`)
- [ ] Button changes to active state (dark gray, shows "Stop")
- [ ] UUID generated for the migraine entry
- [ ] Tapping Stop records end timestamp
- [ ] Timer display shows elapsed time in "Xh Ym" format
- [ ] Timer updates every 60 seconds (not every second)
- [ ] Timer persists if page is refreshed during active migraine
- [ ] Verify localStorage using chrome-devtools_evaluate_script

---

### US-005: Edit Modal UI
**Description:** As a user, I want a modal to edit migraine details so I can add severity, notes, or adjust times.

**Acceptance Criteria:**
- [ ] Modal slides up from bottom
- [ ] Semi-transparent backdrop
- [ ] Close button (X) in top right
- [ ] Start date/time picker (native datetime-local)
- [ ] End date/time picker (native datetime-local)
- [ ] Severity selector (1-5 tappable buttons, 44x44px each)
- [ ] Notes textarea
- [ ] Save and Cancel buttons
- [ ] Delete button (only shown for existing entries)
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-006: End Migraine Flow with Modal
**Description:** As a user, I want the edit modal to open when I stop a migraine so I can optionally add details.

**Acceptance Criteria:**
- [ ] Tapping Stop opens edit modal with entry pre-filled
- [ ] Start and end times pre-populated
- [ ] Severity optional (can save without selecting)
- [ ] Notes optional
- [ ] Saving adds entry to localStorage entries array
- [ ] Active migraine cleared after save
- [ ] Button returns to inactive state
- [ ] Validation: end time must be after start time
- [ ] Error shown inline if validation fails
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-007: Recent History List
**Description:** As a user, I want to see my 3 most recent migraines below the timer so I have quick context.

**Acceptance Criteria:**
- [ ] Shows 3 most recent entries below timer
- [ ] Each row shows: Date, Start Time, Duration, Severity (dots), Edit button
- [ ] Format matches table view exactly
- [ ] "Show More" button at bottom navigates to Data view
- [ ] Empty state when no entries: "No migraines recorded yet"
- [ ] Tapping row or edit button opens edit modal with that entry
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-008: Swipe to Delete
**Description:** As a user, I want to swipe left on an entry to delete it.

**Acceptance Criteria:**
- [ ] Swipe left reveals delete button (80px wide, muted red)
- [ ] Swipe springs back if not completed past threshold
- [ ] Tapping delete shows confirmation dialog
- [ ] Dialog has Cancel and Delete buttons
- [ ] Confirming deletes entry from localStorage
- [ ] List updates immediately after deletion
- [ ] Works in both history list and table view
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-009: Data View - Table Tab
**Description:** As a user, I want to see all my migraines in a table so I can review my history.

**Acceptance Criteria:**
- [ ] Data view has 3 sub-tabs: Table, Calendar, Chart
- [ ] Tab switching shows/hides content sections
- [ ] Table shows all entries, most recent first
- [ ] Columns: Date, Start Time, Duration, Severity, Edit
- [ ] Same row format as recent history
- [ ] Scrollable for many entries
- [ ] Empty state when no entries
- [ ] Swipe to delete works in table
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-010: Calendar Tab - Grid and Highlighting
**Description:** As a user, I want a calendar view to see migraine patterns by date.

**Acceptance Criteria:**
- [ ] Monthly calendar grid (7 columns, up to 6 rows)
- [ ] Header with month/year and left/right navigation arrows
- [ ] Weekday headers: Su Mo Tu We Th Fr Sa
- [ ] Days with migraines highlighted with intensity colors
- [ ] 4 intensity levels based on relative migraine time that day
- [ ] Intensity is relative to the visible month's max
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-011: Calendar Navigation and Day Tap
**Description:** As a user, I want to navigate months and tap days to see details.

**Acceptance Criteria:**
- [ ] Left/right arrow buttons change month
- [ ] Swipe left/right gesture changes month
- [ ] Month/year header updates
- [ ] Highlights recalculate for new month's data
- [ ] Tapping highlighted day shows popup with that day's entries
- [ ] Each entry in popup tappable to open edit modal
- [ ] Popup closes when tapping outside
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-012: Chart Tab - Bar Chart
**Description:** As a user, I want to see weekly migraine trends in a bar chart.

**Acceptance Criteria:**
- [ ] Canvas element for chart rendering
- [ ] High DPI support (devicePixelRatio)
- [ ] Horizontal bar chart with 8 bars (8 weeks)
- [ ] Week labels on left (e.g., "Jan 8-14")
- [ ] Bar length proportional to value
- [ ] Value displayed at end of each bar
- [ ] Most recent week at top
- [ ] Toggle buttons: "Duration" and "Count"
- [ ] Duration mode shows total hours per week
- [ ] Count mode shows number of migraines per week
- [ ] Toggle preference saved in localStorage
- [ ] Empty state when no data
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-013: Export CSV
**Description:** As a user, I want to export my data as CSV so I can share with my doctor.

**Acceptance Criteria:**
- [ ] Export button in Data view
- [ ] Downloads CSV file to device
- [ ] Filename: `migraine-data-YYYY-MM-DD.csv`
- [ ] Columns: id, date, day_of_week, week_number, start_time, end_time, start_datetime_iso, end_datetime_iso, duration_minutes, duration_formatted, severity, notes
- [ ] Notes with special characters properly escaped
- [ ] All entries included
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-014: Open in Google Sheets
**Description:** As a user, I want to open my data directly in Google Sheets for easy sharing.

**Acceptance Criteria:**
- [ ] "Open in Google Sheets" button
- [ ] Opens new tab with Google Sheets
- [ ] Data is populated in the sheet (or copied to clipboard with instructions for large datasets)
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-015: Import CSV
**Description:** As a user, I want to import a CSV backup so I can restore my data.

**Acceptance Criteria:**
- [ ] Import button opens file picker
- [ ] Accepts .csv files
- [ ] Parses exported CSV format
- [ ] Validates required fields (start_datetime_iso, end_datetime_iso)
- [ ] Prompts: "Replace all data or merge?"
- [ ] Replace clears existing, imports new
- [ ] Merge adds new entries, skips duplicates (by start+end time)
- [ ] Error message if format invalid
- [ ] UI refreshes after successful import
- [ ] Verify in browser using chrome-devtools MCP tools

---

### US-016: Edge Cases and Polish
**Description:** As a user, I need the app to handle edge cases gracefully.

**Acceptance Criteria:**
- [ ] Migraine spanning midnight shows correctly (single entry, both days highlighted in calendar)
- [ ] Very long migraines display correctly (24h+, 48h+)
- [ ] Active migraine resumes after page refresh
- [ ] All empty states show appropriate messages
- [ ] No console errors during normal use
- [ ] All touch targets are 44px+
- [ ] Verify all edge cases using chrome-devtools MCP tools

---

### US-017: PWA Setup (Final Step)
**Description:** As a user, I want to install the app on my phone and use it offline.

**Acceptance Criteria:**
- [ ] Create `manifest.json` with app name, icons, theme colors
- [ ] Create `sw.js` service worker with cache-first strategy
- [ ] Create PWA icons (192x192 and 512x512) with head silhouette design
- [ ] Register service worker in index.html
- [ ] App installs successfully via "Add to Home Screen"
- [ ] App works fully offline after first load
- [ ] Note: PWA testing may require manual verification outside of chrome-devtools MCP

## Functional Requirements

- FR-1: Single HTML file with inline CSS and JavaScript
- FR-2: No external dependencies (no CDNs, no npm packages)
- FR-3: All data stored in localStorage
- FR-4: Timer updates every 60 seconds, not every second
- FR-5: Very dim dark mode with colors per UI-SPECS.md
- FR-6: All touch targets minimum 44x44px
- FR-7: Main button 200x200px circular
- FR-8: Severity scale 1-5, optional
- FR-9: CSV export includes calculated metadata fields
- FR-10: Calendar shows 4 intensity levels based on relative migraine time
- FR-11: Bar chart shows 8 weeks of data
- FR-12: Swipe-to-delete with confirmation dialog
- FR-13: Edit modal used for both new and existing entries
- FR-14: PWA with service worker for offline support (implemented last)

## Non-Goals

- No cloud sync or backend
- No user accounts or authentication
- No push notifications
- No medication tracking
- No weather correlation
- No desktop-optimized layout (phone only)
- No high-contrast accessibility mode (intentionally low contrast)

## Design Considerations

- Reference: `docs/UI-SPECS.md` for complete color palette and component specs
- Reference: `docs/FEATURES.md` for detailed interaction patterns
- Use CSS custom properties for all colors
- Modal slides up from bottom (mobile pattern)
- Bottom navigation with icons and labels

## Technical Considerations

- Use ES6+ JavaScript (no transpilation needed)
- Chart rendered with Canvas API
- UUID generation using crypto.randomUUID() or fallback
- Native datetime-local inputs for time picking
- Service worker uses cache-first strategy (added last)
- Safe area insets for notched phones

## Success Metrics

- App loads in under 1 second
- One tap to start migraine, one tap to stop
- All data persists across page refreshes
- Export/import allows data migration between devices
- (After PWA) Works fully offline after first visit

## Open Questions

- None - all requirements gathered through user interviews
