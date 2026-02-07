# Architecture

## Overview

Migraine Timer is a client-side only Progressive Web App built as a single HTML file with inline CSS and JavaScript. There is no backend server - all data is stored in the browser's localStorage.

## Technology Choices

### Single HTML File Approach
- **Rationale**: Maximum simplicity, easy to host anywhere, no build step
- **Trade-off**: Larger single file, but acceptable for app size
- All CSS in `<style>` tags in `<head>`
- All JavaScript in `<script>` tags at end of `<body>`

### No External Dependencies
- **Chart rendering**: Canvas API (no Chart.js, D3, etc.)
- **Date handling**: Native JavaScript Date
- **UI components**: Vanilla HTML/CSS
- **Rationale**: Faster load times, offline reliability, no CDN dependencies

### localStorage for Persistence
- **Key**: `migraine-timer-entries` - Array of migraine entry objects
- **Key**: `migraine-timer-active` - Currently active migraine (if any)
- **Key**: `migraine-timer-preferences` - User preferences (chart toggle state)
- **Limitation**: ~5MB storage limit (sufficient for years of data)

## Application State

### Data Structures

```typescript
interface MigraineEntry {
  id: string;              // UUID v4
  startTime: string;       // ISO 8601 timestamp
  endTime: string;         // ISO 8601 timestamp
  severity: number | null; // 1-5 scale, null if not set
  notes: string;           // Free text, empty string if none
}

interface ActiveMigraine {
  id: string;              // UUID v4
  startTime: string;       // ISO 8601 timestamp
}

interface Preferences {
  chartMode: 'duration' | 'count';  // What the bar chart shows
}
```

### State Management

Simple module pattern with state object:

```javascript
const state = {
  entries: [],           // All completed migraines
  activeMigraine: null,  // Currently tracking migraine or null
  preferences: {},       // User preferences
  currentView: 'timer',  // 'timer' or 'data'
  editingEntry: null,    // Entry being edited in modal
};
```

State changes trigger:
1. localStorage update (for persistence)
2. UI re-render (for affected components only)

## Component Structure

### Views (mutually exclusive)

```
App
├── TimerView
│   ├── TimerButton
│   ├── TimerDisplay (shows elapsed time when active)
│   └── RecentHistory (3 entries, swipe-to-delete)
│
├── DataView
│   ├── DataTabs (Table | Calendar | Chart)
│   ├── TableView (all entries)
│   ├── CalendarView (monthly, navigable)
│   ├── ChartView (8-week bar chart)
│   └── ExportImportPanel
│
└── EditModal (shared, used for new and existing entries)
```

### Bottom Navigation

```
[Timer Icon] Timer    |    Data [Chart Icon]
```

## Key Algorithms

### Timer Display Update
- Uses `setInterval` at 60-second intervals
- Calculates elapsed time from stored `startTime`
- Displays as "Xh Ym" format
- Interval cleared when migraine ends

### Calendar Intensity Calculation
- For each day, count total migraine minutes
- Normalize across the visible month to find max
- Assign intensity level (1-4) based on relative amount
- Days with 0 migraines: no highlight
- Days with migraines: 4 intensity levels for visual distinction

### Weekly Chart Calculation
- Get dates for past 8 weeks (56 days)
- Group entries by ISO week number
- Sum either total duration or count per week
- Draw bar heights proportional to max value

### CSV Export Format

```csv
id,date,day_of_week,start_time,end_time,duration_minutes,duration_formatted,severity,notes
abc123,2024-01-15,Monday,14:30,18:45,255,4h 15m,3,"Had aura beforehand"
```

### Google Sheets Direct Open

Uses the Google Sheets URL scheme:
```
https://docs.google.com/spreadsheets/d/create?title=Migraine%20Data&content=<csv-data>
```

Note: This opens a new sheet with the data. For large datasets, CSV download + manual upload may be more reliable.

## PWA Implementation

### manifest.json
```json
{
  "name": "Migraine Timer",
  "short_name": "Migraine",
  "start_url": "/",
  "display": "standalone",
  "background_color": "#1a1a1a",
  "theme_color": "#1a1a1a",
  "icons": [...]
}
```

### Service Worker (sw.js)
- Caches index.html, manifest.json, icons on install
- Serves from cache first, network fallback
- Enables full offline functionality

## File Responsibilities

### index.html
- Complete HTML structure
- All CSS styles (inline in `<style>`)
- All JavaScript (inline in `<script>`)
- PWA meta tags and manifest link

### manifest.json
- PWA configuration
- App name, icons, colors
- Display mode (standalone)

### sw.js
- Service worker for offline caching
- Cache versioning for updates

### icons/
- icon-192.png: Required for PWA
- icon-512.png: Splash screen / high-res

## Performance Considerations

1. **Initial Load**: Single file, no external requests, very fast
2. **Rendering**: Direct DOM manipulation, no virtual DOM overhead
3. **Storage**: localStorage is synchronous but fast for small data
4. **Timer Updates**: 60-second interval, minimal CPU usage
5. **Chart Drawing**: Canvas API, hardware accelerated

## Security Considerations

1. **No sensitive data transmitted**: All data stays on device
2. **No authentication needed**: Personal use only
3. **localStorage isolation**: Data isolated by origin
4. **CSP**: Can add Content-Security-Policy if hosted

## Browser Compatibility

Target: Modern mobile browsers (iOS Safari, Chrome for Android)
- ES6+ JavaScript (no transpilation)
- CSS Grid and Flexbox
- localStorage API
- Service Worker API
- Native date/time input types

## Future Considerations (Out of Scope)

- Cloud sync (would require backend)
- Multi-device support (would require backend)
- Push notifications (complex PWA feature)
- Medication tracking (feature creep)
- Weather correlation (API dependency)
