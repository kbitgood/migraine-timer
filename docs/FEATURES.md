# Features Specification

## 1. Timer View (Main Screen)

### 1.1 Main Timer Button

**Purpose**: Start or stop migraine tracking with a single tap.

**States**:
- **Inactive** (no migraine): Light gray color, shows "Start"
- **Active** (migraine in progress): Dark gray color, shows "Stop"

**Behavior**:
- Tap when inactive: Starts tracking, records current time as start time
- Tap when active: Ends tracking, opens edit modal with entry details

**Size**: Large, easy to tap - approximately 200x200px touch target

### 1.2 Timer Display

**When inactive**: Hidden or shows "No active migraine"

**When active**: Shows elapsed time in format "Xh Ym"
- Updates every 60 seconds (not every second to reduce visual noise)
- Example: "0h 5m", "1h 30m", "12h 45m"

**Persistence**: If app is closed and reopened during active migraine, timer resumes from stored start time.

### 1.3 Recent History

**Display**: 3 most recent migraine entries, identical format to full table

**Columns**:
| Date | Start Time | Duration | Severity | Edit |
|------|------------|----------|----------|------|
| Jan 15 | 2:30 PM | 4h 15m | ●●●○○ | ✎ |

**Interactions**:
- Tap row or edit button: Opens edit modal
- Swipe left: Reveals delete button (with confirmation)

**"Show More" button**: At bottom, navigates to Data view (Table tab)

---

## 2. Edit Modal

**Used for**: 
- Editing existing entries (from history or table)
- Completing a new entry (when ending a migraine)

### 2.1 Fields

| Field | Input Type | Required | Notes |
|-------|------------|----------|-------|
| Start Date/Time | Native datetime-local picker | Yes | Pre-filled |
| End Date/Time | Native datetime-local picker | Yes | Pre-filled |
| Severity | 5 tappable options (1-5) | No | Visual circles |
| Notes | Textarea | No | Multi-line, expandable |

### 2.2 Severity Display

```
How severe? (optional)

○ ○ ○ ○ ○
1 2 3 4 5
```

- Tapping a number fills all circles up to that number
- Tapping again on same number deselects (sets to null)

### 2.3 Actions

- **Save**: Saves changes, closes modal
- **Cancel**: Discards changes, closes modal
- **Delete**: Only shown when editing existing entry, requires confirmation

### 2.4 Validation

- End time must be after start time
- If validation fails, show inline error message
- Do not close modal until valid

---

## 3. Data View

Accessed via bottom navigation. Contains 3 sub-tabs.

### 3.1 Table Tab

**Purpose**: Full list of all migraine entries

**Columns** (same as Recent History):
| Date | Start Time | Duration | Severity | Edit |
|------|------------|----------|----------|------|

**Sorting**: Most recent first (by start time)

**Interactions**: Same as Recent History (tap to edit, swipe to delete)

**Empty state**: "No migraines recorded yet"

### 3.2 Calendar Tab

**Purpose**: Visual overview of migraine frequency by day

**Display**: Traditional monthly calendar grid
- Header: "< January 2024 >" with navigation arrows
- Days: Su Mo Tu We Th Fr Sa
- Dates: 1-31 in grid

**Navigation**:
- Left/right arrows to change month
- Swipe left/right gesture support

**Day Highlighting**:
- No migraines: Default background (dark)
- Has migraines: Highlighted with intensity based on total migraine time that day
  - Level 1 (low): Subtle highlight
  - Level 2: Light highlight  
  - Level 3: Medium highlight
  - Level 4 (high): Strong highlight
- Intensity is relative to the visible month's data

**Tap Interaction**:
- Tapping a highlighted day shows a popup/panel with that day's entries
- Each entry in popup can be tapped to open edit modal

### 3.3 Chart Tab

**Purpose**: Weekly trends over 8 weeks

**Display**: Horizontal bar chart
- Y-axis: Week labels (e.g., "Jan 8-14", "Jan 15-21")
- X-axis: Value (hours or count)
- 8 bars, one per week

**Toggle**: Button to switch between:
- **Duration mode**: Total hours of migraine per week
- **Count mode**: Number of migraine episodes per week

**Visual**:
- Bars are horizontal, extending left to right
- Most recent week at top
- Muted color for bars (consistent with dark theme)

---

## 4. Export/Import

Located in Data view, below the tab content.

### 4.1 Export Button

**Label**: "Export CSV"

**Action**: Downloads a CSV file to the device

**Filename**: `migraine-data-YYYY-MM-DD.csv`

**CSV Columns**:
```
id,date,day_of_week,week_number,start_time,end_time,start_datetime_iso,end_datetime_iso,duration_minutes,duration_formatted,severity,notes
```

**Example Row**:
```
abc123,2024-01-15,Monday,3,14:30,18:45,2024-01-15T14:30:00.000Z,2024-01-15T18:45:00.000Z,255,4h 15m,3,"Had aura"
```

### 4.2 Open in Google Sheets

**Label**: "Open in Google Sheets"

**Action**: Opens a new browser tab with Google Sheets containing the data

**Implementation**: Uses URL scheme
```
https://docs.google.com/spreadsheets/create
```
with data in URL or via clipboard prompt.

**Note**: For large datasets, may prompt user to use CSV export instead.

### 4.3 Import Button

**Label**: "Import CSV"

**Action**: Opens file picker for CSV file

**Behavior**:
- Parses CSV file
- Validates format matches export format
- On success: Prompts "Replace all data or merge?"
  - Replace: Clears existing, imports new
  - Merge: Adds entries with new IDs, skips exact duplicates
- On failure: Shows error message with details

**Required columns for import**: `start_datetime_iso`, `end_datetime_iso`
**Optional columns**: `severity`, `notes`

---

## 5. Bottom Navigation

**Layout**: Fixed at bottom of screen

```
┌─────────────────┬─────────────────┐
│   🕐 Timer      │     📊 Data     │
└─────────────────┴─────────────────┘
```

**Active indicator**: Subtle underline or color change on active tab

**Behavior**: Instant switch between views, no page reload

---

## 6. Delete Confirmation

**Trigger**: Completing swipe-to-delete, or tapping Delete in edit modal

**Dialog**:
```
┌────────────────────────────────────┐
│         Delete Entry?              │
│                                    │
│  This will permanently remove      │
│  this migraine record.             │
│                                    │
│     [Cancel]        [Delete]       │
└────────────────────────────────────┘
```

**Delete button**: Visually distinct (could be subtle red or different shade)

---

## 7. PWA Features

### 7.1 Install Prompt

- Browser-native "Add to Home Screen" functionality
- App appears as standalone app when launched from home screen
- No browser chrome visible

### 7.2 Offline Support

- App works fully offline after first load
- All features available without internet
- Export to Google Sheets requires internet (but CSV download works offline)

### 7.3 App Icon

- Head silhouette design
- Two sizes: 192x192 and 512x512
- Dark background consistent with app theme

---

## 8. Edge Cases

### 8.1 Migraine Spanning Midnight
- Single entry with start on day 1, end on day 2
- Calendar shows highlight on both days (proportional to time in each)
- Table shows single row with duration spanning both

### 8.2 Very Long Migraine
- Timer continues counting indefinitely
- Display handles "24h 0m", "48h 30m", etc.

### 8.3 App Closed During Migraine
- Active migraine stored in localStorage
- On reopen: Timer resumes automatically
- Elapsed time calculated from stored start time

### 8.4 No Data
- Table: "No migraines recorded yet"
- Calendar: Normal calendar, no highlights
- Chart: Empty chart with "No data" message

### 8.5 Data Corruption
- On load, validate localStorage data structure
- If invalid, prompt user: "Data appears corrupted. Reset?"
- Option to export raw JSON for recovery attempt
