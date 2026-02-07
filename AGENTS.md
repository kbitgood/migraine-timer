# Migraine Timer - Agent Guidelines

## Project Overview

Minimal-friction Progressive Web App for tracking migraines. Designed for use during a migraine when screen interaction must be quick, low-stimulus, and forgiving.

## Tech Stack

- Single HTML file (`index.html`) with inline CSS and JavaScript
- No external dependencies (vanilla JS only)
- localStorage persistence
- PWA with service worker for offline support
- Canvas API for chart rendering

## File Structure

```
migraine-timer/
├── index.html          # Complete app (HTML, CSS, JS inline)
├── manifest.json       # PWA manifest
├── sw.js               # Service worker
├── icons/
│   ├── icon-192.png
│   └── icon-512.png
├── README.md
├── docs/
│   ├── ARCHITECTURE.md
│   ├── FEATURES.md
│   └── UI-SPECS.md
└── tasks/
    ├── prd-migraine-timer.md
    └── ralph-tasks.md
```

## Command Reference

There is no build step; the app runs as static files.

### Local dev server

- `python3 -m http.server 8080`
- If you need Bun: `bunx serve .` (avoid Node/npm per Cursor rule)

### Tests

- No unit test framework configured.
- Use the Chrome DevTools MCP workflow for all changes.
- Single test: not applicable (no test runner).

### Lint/format

- No linting or formatting tools configured.
- Keep formatting consistent with `index.html` existing style.

## Cursor Rules

From `.cursor/rules/use-bun-instead-of-node-vite-npm-pnpm.mdc`:

- Default to Bun instead of Node.js.
- Use `bun <file>` instead of `node <file>`.
- Use `bun test` instead of Jest/Vitest.
- Use `bun build <file>` instead of webpack/esbuild.
- Use `bun install`, `bun run <script>`, `bunx <pkg> <command>` instead of npm/yarn/pnpm/npx.
- Bun auto-loads `.env`; do not add dotenv.

## Design Principles (Must Preserve)

1. Very dim dark mode: low contrast colors for migraine sufferers.
2. Large touch targets: minimum 44x44px; main button ~200x200px.
3. Minute-level timer updates: update every 60 seconds, not every second.
4. Single-file app: all CSS/JS inline in `index.html`.

## Code Style Guidelines

### HTML

- Keep semantic structure: buttons, headings, lists.
- Use ARIA labels where interactions are non-obvious.
- Minimize DOM depth; avoid wrappers that add no layout value.
- Ensure touch targets meet 44x44px minimum.

### CSS

- Use CSS custom properties from `docs/UI-SPECS.md` for theming.
- Keep colors dim and low-contrast; avoid bright accents.
- Prefer Flexbox/Grid over absolute positioning.
- Respect safe areas with `env(safe-area-inset-*)`.
- Honor `prefers-reduced-motion` and keep motion minimal.

### JavaScript

- ES6+ only, no transpilation.
- Keep functions small and focused; avoid deep nesting.
- State lives in a central `state` object and triggers UI updates.
- Do not introduce frameworks or external dependencies.
- Use native Date APIs (no date libraries).

### Imports/Modules

- Do not add module bundlers or ES module imports in `index.html`.
- Keep all JS inline in `<script>` at the end of `<body>`.

### Naming

- Use `camelCase` for functions/variables.
- Use `SCREAMING_SNAKE_CASE` for constants when truly constant.
- DOM query results: prefix with `el` or `els` (e.g., `elTimerButton`).

### Error Handling

- Validate user inputs (especially end time after start time).
- Show inline errors in the modal; do not close modal on invalid input.
- Keep error text subtle (muted red) per UI spec.
- localStorage parsing: guard against invalid data and fail safely.

### Data and Persistence

- localStorage keys:
  - `migraine-timer-entries`
  - `migraine-timer-active`
  - `migraine-timer-preferences`
- Data structures:

```javascript
// Migraine Entry
{
  id: "uuid",
  startTime: "ISO-8601",
  endTime: "ISO-8601",
  severity: 1-5 or null,
  notes: "string"
}

// Active Migraine
{
  id: "uuid",
  startTime: "ISO-8601"
}
```

## Testing Requirements (Mandatory)

Every change must be verified using Chrome DevTools MCP tools.

Workflow:
1. Start a local server: `python3 -m http.server 8080`
2. Navigate to `http://localhost:8080`
3. Use `chrome-devtools_take_snapshot` to find elements and confirm UI
4. Use `chrome-devtools_click` / `chrome-devtools_fill` to test interactions
5. Use `chrome-devtools_list_console_messages` to check for errors
6. Verify localStorage via `chrome-devtools_evaluate_script`

## Accessibility

- Maintain visible focus styles for keyboard use.
- Ensure button labels are screen-reader friendly.
- Avoid flashing or frequent motion; no live updates faster than 60s.

## References

- `docs/FEATURES.md`
- `docs/UI-SPECS.md`
- `docs/ARCHITECTURE.md`
