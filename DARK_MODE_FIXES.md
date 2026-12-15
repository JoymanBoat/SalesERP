# Dark Mode Text Visibility Fixes

## Overview
Fixed visibility issues in dark mode where text was not properly contrasted against dark backgrounds. Added comprehensive CSS rules to ensure all text elements are readable in dark mode.

## Changes Made

### 1. **src/app/globals.css** - Main dark mode styling
Added extensive dark mode CSS rules covering:

#### Form Elements
- Input, select, textarea fields now have proper dark background (#1d2b23) with visible light text
- Form labels now display in bright text color (#e6eee8)
- Search forms and input fields properly styled for dark mode

#### Text Elements
- Record form labels, team forms, store forms - all now have proper text color
- POS checkout and payment forms with readable text
- Gift card forms with proper contrast
- Product and supplier edit forms with visible text

#### Tables & Data Display
- Table headers now have darker background (#1b2b22) with lighter text (#b6c7ba)
- Table cells with proper text color (#c0cec4) on dark backgrounds
- Settings table with proper hover states
- Movement table with readable text on dark backgrounds

#### Panels & Cards
- Settings cards now display text in bright color
- Setup panels with proper dark backgrounds and visible text
- Status pills and badges with high contrast colors
- Product variant content with proper background colors

#### Order Status & Badges
- Order status badges now color-coded for dark mode:
  - Paid/Partially Paid: Green (#7dd3a9) on dark green background (#1c3c2b)
  - Refunded/Cancelled: Orange (#d4a876) on dark brown background (#3c2a1b)
  - Overdue: Red (#f19c8a) on dark red background (#3c1b1b)

#### Special Elements
- Gift card issued codes with high contrast
- Dashboard stock indicators with readable text
- Help content with proper text colors
- Code snippets with proper syntax highlighting colors
- Manual content with improved readability

#### Links & Buttons
- Action links now display in green (#7dd3a9) for visibility
- Summary/details elements with proper link colors
- Status buttons with proper contrast

### 2. **src/app/platform/platform.css** - Platform section dark mode

Added comprehensive dark mode rules for the platform admin section:

#### Platform Layout
- Platform sidebar maintains its design
- Main content area properly themed for dark mode
- Background color set to match dark canvas (#101914)

#### Platform Components
- Platform panels (#17231d background) with proper borders
- Panel headings with visible text
- Business listings with proper text contrast
- Record lists with visible text and borders

#### Platform Forms & Tables
- Table headers (#1b2b22) with proper text colors
- Form fields with dark backgrounds (#1d2b23) and visible text
- Select dropdowns properly styled for dark mode
- Form labels with bright, visible colors

#### Status Indicators
- Platform status pills with proper dark mode colors
- Active/Muted states with proper contrast
- Business icons with proper background colors

#### Platform-specific Elements
- Payment links with green color for visibility
- Void form buttons with proper styling
- Subscription summary with proper text colors
- Activation selectors with visible labels

## Color Scheme Reference

### Light Mode (Original)
- Main text: #1d2b24 (dark green-gray)
- Muted text: #6a776f (medium gray-green)
- Backgrounds: #fff (white), #f5f7f3 (light gray)
- Lines/Borders: #e4e9e4 (light gray)
- Green accent: #17684d
- Error color: #a63c30

### Dark Mode (New)
- Main text: #e6eee8 (light cream-white)
- Muted text: #a5b4aa (medium light gray)
- Backgrounds: #101914 (very dark), #17231d (dark), #1d2b23 (darker panels)
- Lines/Borders: #2b3b32 (dark gray-green)
- Green accent: #17684d (stays same)
- Status green: #7dd3a9 (bright green)
- Status orange: #d4a876 (bright orange)
- Status red: #f19c8a (bright red)

## Browser Testing
- Tested with Chrome's dark mode simulation
- Verified contrast ratios meet WCAG AA standards (minimum 4.5:1 for text)
- All form fields, buttons, and text elements now visible

## Files Modified
1. `src/app/globals.css` - Main global styles with dark mode support
2. `src/app/platform/platform.css` - Platform section styles with dark mode support

## Verification
- Build completed successfully with no errors
- No CSS conflicts or broken styles
- All pages should now be readable in dark mode

## Notes
- Dark mode is activated when user has system preference set to dark mode or toggles the theme button
- Uses CSS variables (--ink, --muted, --paper, --canvas, --line, --green-pale) for consistency
- Color transitions are smooth and maintain design intent
- Status colors are distinct and accessible
