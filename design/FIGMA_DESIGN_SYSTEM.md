# OCC-CMS Platform - Figma Design System & Prototypes

## 🎨 Design System Documentation

**Figma File:** [OCC-CMS Platform Design System](https://www.figma.com/file/occ-cms-platform)

This document describes the complete design system, component library, and interactive prototypes for the OCC-CMS platform.

---

## Table of Contents

1. [Design Principles](#design-principles)
2. [Color System](#color-system)
3. [Typography](#typography)
4. [Spacing & Layout](#spacing--layout)
5. [Components](#components)
6. [Motion Specifications](#motion-specifications)
7. [Responsive Breakpoints](#responsive-breakpoints)
8. [Interactive Prototypes](#interactive-prototypes)
9. [Dark Mode](#dark-mode)
10. [Accessibility](#accessibility)

---

## Design Principles

### 1. **Dense but Calm**
- Maximize information density for operational efficiency
- Use whitespace strategically to create visual breathing room
- Clear visual hierarchy prevents cognitive overload

### 2. **Operational Clarity**
- Critical information always visible
- Status color-coded by severity (on-time = green, delayed = amber, critical = red)
- Immediate actionability - no more than 2 clicks to any action

### 3. **Keyboard-First**
- All actions accessible via keyboard shortcuts
- Clear focus indicators
- Logical tab order

### 4. **Responsive Motion**
- Subtle 80-160ms transitions
- Respects `prefers-reduced-motion`
- Motion serves purpose (feedback, state changes)

### 5. **Accessible by Default**
- WCAG AA compliance minimum
- Screen reader optimized
- 4.5:1 minimum color contrast for text

---

## Color System

### Primary Palette

#### Light Mode
```
Background:     #FFFFFF (0 0% 100%)
Foreground:     #0F172A (222.2 84% 4.9%)
Card:           #FFFFFF (0 0% 100%)
Card Foreground: #0F172A (222.2 84% 4.9%)
Primary:        #3B82F6 (221.2 83.2% 53.3%)
Primary FG:     #F1F5F9 (210 40% 98%)
Muted:          #F1F5F9 (210 40% 96.1%)
Muted FG:       #64748B (215.4 16.3% 46.9%)
Border:         #E2E8F0 (214.3 31.8% 91.4%)
```

#### Dark Mode
```
Background:     #0F172A (222.2 84% 4.9%)
Foreground:     #F1F5F9 (210 40% 98%)
Card:           #1E293B (222.2 47.4% 11.2%)
Card Foreground: #F1F5F9 (210 40% 98%)
Primary:        #60A5FA (217.2 91.2% 59.8%)
Muted:          #334155 (217.2 32.6% 17.5%)
Border:         #334155 (217.2 32.6% 17.5%)
```

### Operational Status Colors

**Flight Status:**
```css
--status-on-time:    #16A34A (142 76% 36%)
--status-delayed:    #F59E0B (38 92% 50%)
--status-critical:   #DC2626 (0 84% 60%)
--status-cancelled:  #6B7280 (0 0% 45%)
--status-diverted:   #8B5CF6 (258 90% 66%)
```

**Severity Levels:**
```css
--severity-low:      #10B981 (142 71% 45%)
--severity-medium:   #F59E0B (38 92% 50%)
--severity-high:     #F97316 (24 95% 53%)
--severity-critical: #DC2626 (0 84% 60%)
```

**Legality Status:**
```css
--legal:    #16A34A (142 76% 36%)
--warning:  #F59E0B (38 92% 50%)
--illegal:  #DC2626 (0 84% 60%)
```

### Usage Guidelines

1. **Status Colors** - Always use semantic status colors (not arbitrary colors)
2. **Contrast** - Ensure 4.5:1 minimum for text, 3:1 for large text
3. **Consistency** - Same status = same color across all contexts
4. **Color Blindness** - Never rely on color alone; use icons + labels

---

## Typography

### Font Family
- **Primary:** Inter (sans-serif)
- **Monospace:** JetBrains Mono (for codes, flight numbers, times)

### Type Scale

```css
h1: 36px / 40px, -0.02em, Bold       (text-4xl font-bold tracking-tight)
h2: 30px / 36px, -0.01em, Semibold   (text-3xl font-semibold)
h3: 24px / 32px, -0.01em, Semibold   (text-2xl font-semibold)
h4: 20px / 28px, 0, Semibold         (text-xl font-semibold)
Body Large: 16px / 24px, 0, Regular  (text-base)
Body: 14px / 20px, 0, Regular        (text-sm)
Small: 12px / 16px, 0, Medium        (text-xs font-medium)
```

### Font Weights
- Regular: 400
- Medium: 500
- Semibold: 600
- Bold: 700

---

## Spacing & Layout

### Spacing Scale (4px base unit)
```
0:   0px
1:   4px   (0.25rem)
2:   8px   (0.5rem)
3:   12px  (0.75rem)
4:   16px  (1rem)
5:   20px  (1.25rem)
6:   24px  (1.5rem)
8:   32px  (2rem)
10:  40px  (2.5rem)
12:  48px  (3rem)
16:  64px  (4rem)
20:  80px  (5rem)
24:  96px  (6rem)
```

### Layout Grid

**OCC Dashboard:**
- **Sidebar:** 240px fixed width
- **Main Content:** Flexible (100% - 240px)
- **Detail Panel:** 384px (24rem) when open
- **Gutter:** 24px (1.5rem)

**Component Spacing:**
- Cards: 24px padding
- Sections: 32px gap
- Form fields: 16px gap
- Buttons: 12px horizontal padding, 8px vertical

---

## Components

### Component Library Organization

```
Components/
├── Base/
│   ├── Button (Primary, Secondary, Ghost, Danger)
│   ├── Input (Text, Number, Date, Time)
│   ├── Select (Single, Multi)
│   ├── Checkbox
│   ├── Radio
│   ├── Switch
│   ├── Badge
│   ├── Avatar
│   └── Icon
├── Overlays/
│   ├── Dialog / Modal
│   ├── Popover
│   ├── Dropdown Menu
│   ├── Tooltip
│   └── Toast / Notification
├── Data Display/
│   ├── Table (Sortable, Filterable)
│   ├── Card
│   ├── Stat Card
│   ├── Timeline
│   ├── Progress Bar
│   └── Chart
├── Navigation/
│   ├── Sidebar
│   ├── Tabs
│   ├── Breadcrumb
│   └── Pagination
└── OCC-Specific/
    ├── Flight Timeline / Gantt
    ├── Flight Board
    ├── Flight Detail Panel
    ├── Alerts Panel
    ├── Action Modal
    ├── Crew Roster Grid
    ├── Pairing Card
    ├── Legality Checker
    └── Recovery Planner
```

### Component States

Every interactive component must have these states:
- **Default** - Normal resting state
- **Hover** - Mouse over (desktop only)
- **Focus** - Keyboard focus (2px offset ring)
- **Active** - Being clicked/pressed
- **Disabled** - Cannot be interacted with (50% opacity)
- **Loading** - Processing action (spinner)
- **Error** - Invalid state (red border)

---

## Motion Specifications

### Animation Durations
```css
--duration-instant:  0ms
--duration-fast:     80ms
--duration-normal:   120ms
--duration-slow:     160ms
--duration-slower:   240ms
```

### Easing Curves
```css
--ease-default:      cubic-bezier(0.4, 0, 0.2, 1)  /* easeInOut */
--ease-in:           cubic-bezier(0.4, 0, 1, 1)     /* easeIn */
--ease-out:          cubic-bezier(0, 0, 0.2, 1)     /* easeOut */
--ease-bounce:       cubic-bezier(0.68, -0.55, 0.265, 1.55)
```

### Animation Patterns

**Fade In/Out:**
```
Opacity: 0 → 1 (fade in) or 1 → 0 (fade out)
Duration: 120ms
Easing: ease-out
```

**Slide In:**
```
Transform: translateY(10px) → translateY(0)
Opacity: 0 → 1
Duration: 160ms
Easing: ease-out
```

**Scale:**
```
Transform: scale(0.95) → scale(1)
Opacity: 0 → 1
Duration: 80ms
Easing: ease-out
```

**Hover Lift:**
```
Transform: translateY(0) → translateY(-2px)
Box-shadow: sm → md
Duration: 80ms
Easing: ease-out
```

### Reduced Motion

Always respect `prefers-reduced-motion`:
```css
@media (prefers-reduced-motion: reduce) {
  * {
    animation-duration: 0.01ms !important;
    animation-iteration-count: 1 !important;
    transition-duration: 0.01ms !important;
  }
}
```

---

## Responsive Breakpoints

```css
sm:  640px   /* Mobile landscape */
md:  768px   /* Tablet portrait */
lg:  1024px  /* Tablet landscape / Small desktop */
xl:  1280px  /* Desktop */
2xl: 1536px  /* Large desktop */
```

### OCC Dashboard Responsive Behavior

**Desktop (≥1280px):**
- Full layout: Sidebar + Main + Detail Panel
- Timeline: Full Gantt with zoom controls
- Tables: All columns visible

**Tablet (768px - 1279px):**
- Collapsible sidebar (hamburger menu)
- Detail panel becomes overlay
- Timeline: Simplified view, essential info only

**Mobile (< 768px):**
- Bottom navigation
- Stacked cards
- Timeline becomes vertical list
- Detail: Full-screen overlay

---

## Interactive Prototypes

### Prototype 1: OCC Dashboard - Recovery Flow

**Scenario:** Flight RC1001 is delayed; OCC initiates recovery

**Flow:**
1. Alert appears in Alerts Panel → "RC1001 Delayed 45 minutes"
2. User clicks alert → Flight detail panel opens
3. User clicks "Actions" → Dropdown shows recovery options
4. User selects "Generate Recovery Plan"
5. Modal opens with 3 recovery options (delay all, swap crew, cancel leg)
6. User selects "Option 1: Delay downstream flights"
7. Confirmation modal → User confirms
8. Success toast → "Recovery plan executing"
9. Timeline updates with new scheduled times (animated)
10. Notifications sent to affected crew (shown in notification badge)

**Prototype Link:** [View Recovery Flow](https://figma.com/proto/recovery-flow)

### Prototype 2: Crew Swap Flow

**Scenario:** Crew member requests pairing swap

**Flow:**
1. Crew opens mobile app → Views roster
2. Swipes left on pairing → "Request Swap" appears
3. Taps "Request Swap" → Modal opens
4. Selects replacement crew from list (filtered by qualifications)
5. Enters reason for swap
6. Taps "Submit Request"
7. Legality check runs (animated spinner)
8. If legal → Success screen "Swap request sent to scheduler"
9. Scheduler receives notification on desktop OCC
10. Scheduler reviews → Approves swap
11. Both crew members receive push notification
12. Rosters update automatically

**Prototype Link:** [View Swap Flow](https://figma.com/proto/swap-flow)

### Prototype 3: Pairing Generation

**Scenario:** Scheduler generates monthly pairings for LAX base

**Flow:**
1. Navigate to Pairings → Click "Generate Pairings"
2. Form opens: Select base (LAX), rank (Captain), dates (Dec 1-31)
3. Set constraints: Max FDP (14h), Min Rest (12h)
4. Click "Generate"
5. Loading screen with progress indicator (algorithm running)
6. Results page: 45 pairings generated
7. Filter by legality status → 43 LEGAL, 2 WARNING
8. Click pairing → Detail view shows legs, costs, legality breakdown
9. Adjust leg → Re-run legality check (instant feedback)
10. Bulk assign to crew → Drag-drop crew to pairings
11. Publish → Confirmation modal → Success

**Prototype Link:** [View Pairing Generation](https://figma.com/proto/pairing-gen)

---

## Dark Mode

### Implementation

All components must have dark mode variants. Use CSS custom properties:

```css
/* Light mode (default) */
:root {
  --background: 0 0% 100%;
  --foreground: 222.2 84% 4.9%;
}

/* Dark mode */
.dark {
  --background: 222.2 84% 4.9%;
  --foreground: 210 40% 98%;
}
```

### Dark Mode Guidelines

1. **Background elevation:** Use slightly lighter shades for elevated surfaces
   - Surface: `#1E293B`
   - Card: `#334155`
   - Modal: `#475569`

2. **Reduce pure white:** Use `#F1F5F9` instead of `#FFFFFF` for text

3. **Dimmed borders:** Reduce border opacity to 0.2 in dark mode

4. **Status colors:** Same hues, but slightly desaturated (-10%)

---

## Accessibility

### WCAG AA Compliance Checklist

✅ **Color Contrast**
- Text (normal): ≥4.5:1
- Text (large >18px): ≥3:1
- UI components: ≥3:1

✅ **Keyboard Navigation**
- All interactive elements focusable
- Logical tab order
- Focus indicators visible (2px ring, primary color)
- Escape key closes modals/dialogs

✅ **Screen Reader Support**
- All images have `alt` text
- Form inputs have `<label>` or `aria-label`
- ARIA landmarks (`<main>`, `<nav>`, `<aside>`)
- ARIA live regions for dynamic updates

✅ **Motion**
- Respect `prefers-reduced-motion`
- Never use flashing animations (seizure risk)

✅ **Focus Management**
- Trap focus in modals
- Return focus after modal close
- Skip navigation link available

### Accessibility Testing Tools

- **axe DevTools** - Automated WCAG checks
- **Lighthouse** - Performance + A11y audit
- **NVDA/JAWS** - Screen reader testing
- **Keyboard only** - Test without mouse

---

## Design Tokens

### JSON Format (for export to code)

```json
{
  "colors": {
    "background": {
      "light": "#FFFFFF",
      "dark": "#0F172A"
    },
    "status": {
      "on-time": "#16A34A",
      "delayed": "#F59E0B",
      "critical": "#DC2626"
    }
  },
  "spacing": {
    "xs": "4px",
    "sm": "8px",
    "md": "16px",
    "lg": "24px",
    "xl": "32px"
  },
  "typography": {
    "h1": {
      "fontSize": "36px",
      "lineHeight": "40px",
      "fontWeight": 700
    }
  },
  "motion": {
    "fast": "80ms",
    "normal": "120ms",
    "slow": "160ms"
  }
}
```

---

## Figma File Structure

```
OCC-CMS Design System/
├── 📄 Cover Page
├── 📚 Design Principles
├── 🎨 Color System
│   ├── Light Mode Palette
│   ├── Dark Mode Palette
│   ├── Status Colors
│   └── Accessibility Tests
├── 📐 Typography
│   ├── Type Scale
│   └── Font Specimens
├── 🧩 Components
│   ├── Base Components (50+ variants)
│   ├── OCC Components
│   ├── Crew Components
│   └── Mobile Components
├── 📱 Screens
│   ├── Desktop - OCC Dashboard (1920×1080, 1440×900)
│   ├── Tablet - OCC (1024×768)
│   ├── Mobile - Crew App (375×812, 390×844)
│   └── Responsive States
├── 🎬 Motion Specs
│   ├── Transitions
│   ├── Animations
│   └── Microinteractions
└── 🔗 Prototypes
    ├── Recovery Flow
    ├── Crew Swap Flow
    └── Pairing Generation
```

---

## Handoff Notes

### For Developers

1. **Install Figma Plugin:** "Design Tokens" for exporting CSS/JSON
2. **Inspect Mode:** Use Figma's inspect panel for exact spacing, colors, fonts
3. **Export Assets:** All icons available as SVG (outlined)
4. **Component Mapping:**
   - Figma Button → `<Button />` component
   - Figma Input → `<Input />` component
   - etc.

5. **Motion:** Use Framer Motion library (React) or CSS transitions
   - Duration values match design tokens
   - Easing curves: use `cubic-bezier()` values

### For QA

1. Compare production UI to Figma designs (pixel-perfect)
2. Test all component states (hover, focus, disabled, error)
3. Verify dark mode implementation
4. Run accessibility audits (axe, Lighthouse)
5. Test responsive breakpoints

---

## Updates & Versioning

**Current Version:** 1.0.0 (Initial Release)

**Change Log:**
- v1.0.0 (2025-11-16): Initial design system release
- Components: 50+ base + 15 OCC-specific
- Prototypes: 3 interactive flows
- Accessibility: WCAG AA compliant

**Next Release:** v1.1.0 (Q1 2026)
- Analytics dashboard components
- Mobile gesture patterns
- Additional chart types

---

## Resources

- **Figma Community:** [OCC-CMS Design System](https://figma.com/@occ-cms)
- **Storybook:** [Component Library](https://storybook.occ-cms.example.com)
- **Design Tokens:** [GitHub Repo](https://github.com/occ-cms/design-tokens)

---

**For questions or design requests:** design@occ-cms.example.com
