# UI/UX Specifications

## Design Philosophy

This app is designed for someone experiencing a migraine. Every design decision prioritizes:

1. **Minimal visual stimulation** - Very dim, low contrast
2. **Large touch targets** - Easy to tap with impaired vision/coordination
3. **Instant action** - One tap to start, one tap to stop
4. **No cognitive load** - Obvious interface, no learning curve

---

## Color Palette

### Background Colors
```css
--bg-primary: #0d0d0d;      /* Main background - nearly black */
--bg-secondary: #1a1a1a;    /* Cards, elevated surfaces */
--bg-tertiary: #252525;     /* Subtle differentiation */
```

### Text Colors
```css
--text-primary: #8a8a8a;    /* Main text - dim gray, not white */
--text-secondary: #5a5a5a;  /* Secondary/muted text */
--text-disabled: #3a3a3a;   /* Disabled state */
```

### Interactive Colors
```css
--button-inactive: #3a3a3a; /* Start button - light gray */
--button-active: #252525;   /* Stop button - dark gray */
--button-text: #7a7a7a;     /* Button text */
```

### Accent Colors (used sparingly)
```css
--accent-low: #2a2a35;      /* Calendar highlight level 1 */
--accent-medium: #3a3a50;   /* Calendar highlight level 2 */
--accent-high: #4a4a65;     /* Calendar highlight level 3 */
--accent-max: #5a5a7a;      /* Calendar highlight level 4 */

--severity-1: #2a3a2a;      /* Severity 1 - muted green */
--severity-2: #3a4a3a;      /* Severity 2 */
--severity-3: #4a4a3a;      /* Severity 3 - muted yellow */
--severity-4: #5a4a3a;      /* Severity 4 */
--severity-5: #5a3a3a;      /* Severity 5 - muted red */

--delete-color: #4a2a2a;    /* Delete button - very muted red */
```

---

## Typography

### Font Stack
```css
font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
```

### Font Sizes
```css
--text-xs: 0.75rem;    /* 12px - timestamps, labels */
--text-sm: 0.875rem;   /* 14px - secondary text */
--text-base: 1rem;     /* 16px - body text */
--text-lg: 1.25rem;    /* 20px - headings */
--text-xl: 1.5rem;     /* 24px - timer display */
--text-2xl: 2rem;      /* 32px - button text */
```

### Font Weights
```css
--font-normal: 400;
--font-medium: 500;
```

---

## Spacing

Using 4px base unit:
```css
--space-1: 0.25rem;   /* 4px */
--space-2: 0.5rem;    /* 8px */
--space-3: 0.75rem;   /* 12px */
--space-4: 1rem;      /* 16px */
--space-5: 1.25rem;   /* 20px */
--space-6: 1.5rem;    /* 24px */
--space-8: 2rem;      /* 32px */
--space-10: 2.5rem;   /* 40px */
--space-12: 3rem;     /* 48px */
```

---

## Layout

### Screen Structure
```
┌────────────────────────────────────┐
│           Status Bar (OS)          │ (not controlled by app)
├────────────────────────────────────┤
│                                    │
│                                    │
│          Main Content Area         │
│          (scrollable)              │
│                                    │
│                                    │
├────────────────────────────────────┤
│         Bottom Navigation          │ (fixed, 60px height)
└────────────────────────────────────┘
```

### Safe Areas
```css
padding-top: env(safe-area-inset-top);
padding-bottom: env(safe-area-inset-bottom);
padding-left: env(safe-area-inset-left);
padding-right: env(safe-area-inset-right);
```

---

## Components

### Main Timer Button

```
┌────────────────────────────────────┐
│                                    │
│                                    │
│        ┌──────────────────┐        │
│        │                  │        │
│        │                  │        │
│        │      START       │        │
│        │                  │        │
│        │                  │        │
│        └──────────────────┘        │
│                                    │
│             0h 5m                  │  (only when active)
│                                    │
└────────────────────────────────────┘
```

**Specifications**:
- Size: 200px x 200px (touch target meets 44px minimum by far)
- Border-radius: 50% (circular)
- Background: `--button-inactive` or `--button-active`
- Text: `--button-text`, `--text-2xl`, centered
- Shadow: None (keep flat for dim appearance)

### History Entry Row

```
┌────────────────────────────────────────────────────────┐
│ Jan 15  │  2:30 PM  │  4h 15m  │  ●●●○○  │    ✎      │
└────────────────────────────────────────────────────────┘
```

**Specifications**:
- Height: 56px (comfortable touch target for swipe)
- Background: `--bg-secondary`
- Border-bottom: 1px solid `--bg-tertiary`
- Columns: flex layout with defined widths

### Severity Indicator (Read-only)

```
●●●○○   (severity 3 of 5)
```

**Specifications**:
- Filled circle: Current severity color
- Empty circle: `--text-disabled`
- Circle size: 8px diameter
- Gap between circles: 4px

### Severity Selector (Editable)

```
┌─────────────────────────────────────┐
│    Severity (optional)              │
│                                     │
│    ①   ②   ③   ④   ⑤              │
│                                     │
└─────────────────────────────────────┘
```

**Specifications**:
- Number buttons: 44px x 44px touch target
- Gap: 12px between buttons
- Selected state: Background color change, subtle
- Unselected state: `--bg-tertiary` background

### Modal

```
┌────────────────────────────────────────┐
│                                   ✕    │
│                                        │
│  Start Time                            │
│  ┌──────────────────────────────────┐  │
│  │ 2024-01-15  14:30                │  │
│  └──────────────────────────────────┘  │
│                                        │
│  End Time                              │
│  ┌──────────────────────────────────┐  │
│  │ 2024-01-15  18:45                │  │
│  └──────────────────────────────────┘  │
│                                        │
│  Severity (optional)                   │
│  ①   ②   ③   ④   ⑤                   │
│                                        │
│  Notes                                 │
│  ┌──────────────────────────────────┐  │
│  │                                  │  │
│  │                                  │  │
│  └──────────────────────────────────┘  │
│                                        │
│  ┌──────────┐        ┌──────────┐     │
│  │  Delete  │        │   Save   │     │
│  └──────────┘        └──────────┘     │
│                                        │
└────────────────────────────────────────┘
```

**Specifications**:
- Background: `--bg-secondary`
- Border-radius: 12px (top corners only, full screen on mobile)
- Slides up from bottom
- Backdrop: Semi-transparent black overlay
- Max-height: 90vh (scrollable if needed)
- Padding: `--space-6` all sides

### Bottom Navigation

```
┌───────────────────┬───────────────────┐
│                   │                   │
│    🕐  Timer      │    📊  Data       │
│    ───────        │                   │
└───────────────────┴───────────────────┘
```

**Specifications**:
- Height: 60px + safe-area-inset-bottom
- Background: `--bg-primary`
- Border-top: 1px solid `--bg-tertiary`
- Icons: 24px, `--text-secondary`
- Text: `--text-sm`, below icon
- Active indicator: 2px underline, `--text-primary`

### Calendar Grid

```
┌────────────────────────────────────────┐
│     <      January 2024      >         │
├────────────────────────────────────────┤
│  Su   Mo   Tu   We   Th   Fr   Sa      │
├────────────────────────────────────────┤
│       1    2    3    4    5    6       │
│  7    8    9   [10]  11   12   13      │
│  14  [15]  16   17   18  [19]  20      │
│  21   22   23   24   25   26   27      │
│  28   29   30   31                     │
└────────────────────────────────────────┘
```

**Specifications**:
- Day cell: Equal width (1/7 of container)
- Day cell height: 48px (touch target)
- Highlighted days: Background color from accent palette
- Navigation arrows: 44px touch target
- Swipe: Horizontal swipe changes month

### Bar Chart

```
┌────────────────────────────────────────┐
│  Jan 29 - Feb 4   ████████████  12.5h  │
│  Jan 22 - Jan 28  ██████         6.0h  │
│  Jan 15 - Jan 21  ████████████████ 16h │
│  Jan 8 - Jan 14   ████           4.0h  │
│  ...                                   │
└────────────────────────────────────────┘

  [Duration ●]  [Count ○]    <- Toggle
```

**Specifications**:
- Bar height: 32px
- Gap between bars: 8px
- Bar color: `--accent-medium`
- Label on left: Week range, `--text-secondary`
- Value on right: Hours or count, `--text-secondary`
- Toggle buttons: Same as severity selector style

---

## Animations

### Principles
- Keep animations subtle and brief
- Respect `prefers-reduced-motion`
- No animations during active migraine tracking (static display)

### Transitions
```css
--transition-fast: 150ms ease-out;
--transition-normal: 250ms ease-out;
```

### Modal Entry
- Slide up from bottom
- Backdrop fades in
- Duration: 250ms

### View Switch
- Instant (no transition between Timer/Data views)
- Reduces visual motion

### Swipe to Delete
- Row slides left revealing delete button
- Delete button: 80px wide, `--delete-color` background
- Spring back if not completed

---

## Touch Targets

All interactive elements meet minimum 44x44px touch target:

| Element | Size |
|---------|------|
| Main timer button | 200x200px |
| History row (whole row tappable) | Full width x 56px |
| Edit button in row | 44x44px |
| Severity number | 44x44px |
| Calendar day | ~50x48px |
| Navigation arrows | 44x44px |
| Bottom nav tab | 50% width x 60px |
| Modal close button | 44x44px |

---

## Responsive Behavior

### Width Handling
- Min-width: 320px (iPhone SE)
- Max-width: 100% (no max, fills screen)
- Content max-width: 500px (centered on larger screens)

### Height Handling
- Timer view: Centers button vertically above history
- Data view: Scrollable content area
- Modal: Scrollable if content exceeds viewport

---

## Accessibility

### Focus States
- Visible focus ring for keyboard navigation
- Focus ring color: `--text-primary`
- Focus ring offset: 2px

### Screen Reader
- Semantic HTML (buttons, headings, lists)
- ARIA labels where needed
- Live regions for timer updates

### Color Contrast
- Intentionally low contrast for migraine users
- Not WCAG compliant (by design for this use case)
- Consider adding high-contrast mode in future

---

## Empty States

### No Recent History (Timer View)
```
┌────────────────────────────────────┐
│                                    │
│       No migraines recorded        │
│                                    │
│    Tap the button above when       │
│    a migraine starts               │
│                                    │
└────────────────────────────────────┘
```

### No Data (Table View)
```
No migraines recorded yet
```

### No Data (Chart View)
```
No data to display
Record migraines to see weekly trends
```

---

## Error States

### Validation Error (Modal)
```
┌──────────────────────────────────┐
│ End Time                         │
│ ┌────────────────────────────┐   │
│ │ 2024-01-15  10:30          │   │
│ └────────────────────────────┘   │
│ ⚠ End time must be after start   │
└──────────────────────────────────┘
```

- Error text: Muted red, `--text-sm`
- Input border: Subtle red tint

### Import Error
```
┌────────────────────────────────────┐
│         Import Failed              │
│                                    │
│  Could not parse CSV file.         │
│  Please ensure the file matches    │
│  the export format.                │
│                                    │
│            [OK]                    │
└────────────────────────────────────┘
```

---

## Loading States

Generally not needed (all operations are local and fast).

If import takes time:
```
Importing...
```
Simple text, no spinner (less visual noise).
