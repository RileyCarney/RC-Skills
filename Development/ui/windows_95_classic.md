---
name: windows-95-classic-ui
description: Design and build authentic Windows 95 Classic (Style 072) user interfaces, dashboards, and web applications with 16-color system tokens, 2px 3D beveled borders, desktop window chrome, and crisp stepped telemetry charts.
---

# Windows 95 Classic UI (`Style 072`)

## 1. Core Presentation Philosophy
The **Windows 95 Classic** aesthetic prioritizes tactile mechanical clarity, rigid spatial containment, and zero visual ambiguity. Every interactive surface communicates its state through simulated top-left light sources and 2-pixel 3D bevels rather than soft drop shadows, blurs, or gradients.

- **Desktop Canvas:** Iconic teal (`#008080`) backdrop that frames floating or maximized application windows.
- **Window Chrome:** Battleship-gray (`#c0c0c0`) surfaces with crisp `0px` border radii, navy (`#000080`) active title bars, underlined menu accelerators (`File`, `Edit`, `View`), and bottom recessed status bars.
- **Data Density:** Medium-to-high. Data lives inside **sunken inset wells** (`#ffffff` or `#000000` for telemetry) separated by etched dividers.
- **When to Use:** Retro-themed tools, classic enterprise nostalgia, high-clarity utilitarian dashboards, and distraction-free diagnostic monitors.

---

## 2. Design Tokens (CSS Variables)

```css
:root {
  /* Core 16-Color System Palette */
  --w95-desktop:      #008080; /* Iconic Teal */
  --w95-surface:      #c0c0c0; /* Battleship Gray */
  --w95-surface-well: #ffffff; /* Sunken Content Well */
  --w95-text:         #000000; /* Primary Ink */
  --w95-text-muted:   #404040; /* Secondary Labels */
  --w95-text-disabled:#808080; /* Embossed Disabled Text */

  /* Active Chrome & Accents */
  --w95-title-active: #000080; /* Classic Navy Title Bar */
  --w95-title-idle:   #808080; /* Inactive Title Bar */
  --w95-title-text:   #ffffff;
  --w95-accent-ok:    #008000; /* System Green */
  --w95-accent-warn:  #808000; /* Olive Warning */
  --w95-accent-err:   #ff0000; /* Alert Red */

  /* 3D Bevel Edge Colors */
  --w95-bevel-hi:     #ffffff; /* Outer Top/Left Highlight */
  --w95-bevel-light:  #dfdfdf; /* Inner Top/Left Highlight */
  --w95-bevel-shadow: #808080; /* Inner Bottom/Right Shadow */
  --w95-bevel-dark:   #000000; /* Outer Bottom/Right Shadow */

  /* Typography */
  --w95-font-ui:   "MS Sans Serif", "Tahoma", "Inter", sans-serif;
  --w95-font-mono: "Fixedsys", "JetBrains Mono", "Courier New", monospace;
  --w95-radius:    0px;
}
```

---

## 3. 3D Bevel & Border Recipes

Never use `border-radius` or `box-shadow` blur. Depth is strictly encoded using nested 1px/2px solid borders:

```css
/* Raised Window / Panel */
.w95-raised {
  background: var(--w95-surface);
  border-top: 2px solid var(--w95-bevel-hi);
  border-left: 2px solid var(--w95-bevel-hi);
  border-right: 2px solid var(--w95-bevel-shadow);
  border-bottom: 2px solid var(--w95-bevel-shadow);
  box-shadow: 1px 1px 0 var(--w95-bevel-dark);
}

/* Sunken Data Well / Input / Chart Container */
.w95-sunken {
  background: var(--w95-surface-well);
  border-top: 2px solid var(--w95-bevel-shadow);
  border-left: 2px solid var(--w95-bevel-shadow);
  border-right: 2px solid var(--w95-bevel-hi);
  border-bottom: 2px solid var(--w95-bevel-hi);
}

/* Tactile Button */
.w95-btn {
  background: var(--w95-surface);
  color: var(--w95-text);
  font-family: var(--w95-font-ui);
  font-size: 12px;
  padding: 4px 12px;
  border-top: 2px solid var(--w95-bevel-hi);
  border-left: 2px solid var(--w95-bevel-hi);
  border-right: 2px solid var(--w95-bevel-dark);
  border-bottom: 2px solid var(--w95-bevel-dark);
  cursor: pointer;
}

.w95-btn:active {
  border-top: 2px solid var(--w95-bevel-dark);
  border-left: 2px solid var(--w95-bevel-dark);
  border-right: 2px solid var(--w95-bevel-hi);
  border-bottom: 2px solid var(--w95-bevel-hi);
  padding: 5px 11px 3px 13px; /* 1px physical press shift */
}

.w95-btn:focus-visible {
  outline: 1px dotted #000000;
  outline-offset: -4px;
}
```

---

## 4. Structural Window Anatomy

Every primary dashboard or view should be enclosed in a standard application window:

1. **Title Bar:** Solid `#000080` background, bold white text (`13px`), left app icon/square (`■`), right-aligned window controls (`[ _ ]`, `[ □ ]`, `[ X ]`).
2. **Menu Bar:** Gray strip directly beneath the title bar with underlined accelerator keys (`<u>F</u>ile`, `<u>E</u>dit`, `<u>V</u>iew`, `<u>H</u>elp`) and a 1px bottom divider.
3. **Client Area:** `14px` gray padding containing:
   - **KPI Strip:** Grid of `.w95-sunken` inset boxes with `tabular-nums` figures, muted `11px` labels, and navy/green deltas.
   - **Primary Split:** Two-column layout pairing a sunken chart well with a crisp, border-divided data table.
4. **Status Bar:** Bottom strip separated by a 1px top border, split into recessed panes (e.g., `Ready | 1,024 Nodes Connected` on the left, `MEM: 640K OK` on the right).

---

## 5. Charting & Data Visualization Rules

- **Container:** Always wrap SVG charts inside a `.w95-sunken` well (`#ffffff` for classic office/spreadsheet look, or `#000000` with `#00ff00`/`#ffff00` gridlines for Task Manager telemetry).
- **Line Style:** Prefer **stepped** or crisp polyline paths (`stroke-width: 1.5` to `2`). Avoid smooth Bezier curves, area gradients, and drop-shadow glows.
- **Gridlines:** Thin `1px` solid or dashed lines in `#c0c0c0` (on white) or `#008000` (on black).
- **Typography:** Use `font-variant-numeric: tabular-nums` for all axis ticks, KPIs, and table columns.

---

## 6. Strict Do's and Don'ts

| Do | Don't |
| :--- | :--- |
| Keep `border-radius: 0px` everywhere. | Never use rounded corners, pills, or circular avatars. |
| Use hard 2px beveled borders for hierarchy. | Never use `backdrop-filter: blur()`, glassmorphism, or soft `box-shadow`. |
| Shift button text `1px` down-right on `:active`. | Never use smooth CSS spring animations or hover lift transforms. |
| Use the 16-color system palette (`#008080`, `#c0c0c0`, `#000080`, `#008000`). | Never introduce pastel gradients or modern neon glow effects. |