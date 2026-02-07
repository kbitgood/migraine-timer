# Migraine Timer

A minimal, friction-free Progressive Web App (PWA) for tracking migraines. Designed for use during a migraine when screen interaction should be as quick and painless as possible.

## Purpose

This app helps migraine sufferers:
- **Track migraine timing** with a single button tap to start/stop
- **Record migraine data** including duration, severity, and notes
- **Analyze patterns** through calendar views and weekly charts
- **Export data** for sharing with doctors or personal records

## Key Design Principles

1. **Minimal friction** - One tap to start tracking, one tap to stop
2. **Low visual strain** - Very dim dark mode interface with muted colors
3. **Offline-first** - Works entirely offline, all data stored locally
4. **Mobile-optimized** - Designed specifically for phone use
5. **No backend required** - Single HTML file with localStorage

## Features

### Timer View (Main Screen)
- Large, easy-to-tap button to start/stop migraine tracking
- Live timer display (updates every minute, not seconds)
- 3 most recent entries displayed below the button
- Swipe-to-delete on history entries
- Tap entry to edit details

### Data View
- **Table**: All migraine entries with date, start time, duration, severity
- **Calendar**: Monthly view with intensity-based highlighting
- **Chart**: 8-week bar graph showing totals (toggle duration/count)
- **Export/Import**: CSV export, direct open in Google Sheets, CSV import

## Tech Stack

- Single HTML file with inline CSS and JavaScript
- No external dependencies (chart drawn with Canvas API)
- PWA with service worker for offline functionality
- localStorage for data persistence

## Installation

The app can be:
1. Hosted on any static file server (GitHub Pages, Netlify, etc.)
2. Installed as a PWA on mobile devices via "Add to Home Screen"

## File Structure

```
migraine-timer/
├── index.html          # Complete app (HTML, CSS, JS inline)
├── manifest.json       # PWA manifest
├── sw.js              # Service worker for offline support
├── icons/             # PWA icons
│   ├── icon-192.png
│   └── icon-512.png
├── README.md
└── docs/
    ├── ARCHITECTURE.md # Technical architecture
    ├── FEATURES.md     # Detailed feature specifications
    └── UI-SPECS.md     # UI/UX specifications
```

## Data Format

Migraine entries are stored as JSON in localStorage with this structure:

```json
{
  "id": "uuid",
  "startTime": "2024-01-15T14:30:00.000Z",
  "endTime": "2024-01-15T18:45:00.000Z",
  "severity": 3,
  "notes": "Optional notes"
}
```

CSV export includes additional calculated fields:
- Day of week
- Week number
- Duration in minutes
- Duration formatted (e.g., "4h 15m")

## License

MIT
