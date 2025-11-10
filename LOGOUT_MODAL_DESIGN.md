# Logout Confirmation Modal - Design Documentation

## Overview
Professional logout confirmation modal replacing the basic settings dialog to prevent accidental logouts and enhance user experience.

## Design Features

### Visual Hierarchy
1. **Icon Header**: Circular logout icon in brand colors with subtle background
2. **Clear Headline**: Bold "Log Out" title with optimal typography
3. **Descriptive Text**: Two-tier messaging explaining the action consequences
4. **Button Hierarchy**: Visually distinct primary and secondary actions

### Design Specifications

#### Layout
- **Max Width**: 340px
- **Border Radius**: 20px (rounded corners)
- **Shadow**: Soft shadow (0, 8) with 24px blur for depth
- **Background**: Pure white (#FFFFFF)

#### Header Section
- **Background**: Light gray with transparency (AppColors.background @ 30% opacity)
- **Padding**: 32px vertical, 24px horizontal
- **Icon Container**: 64x64px circle with 10% opacity brand color background
- **Icon**: 32px logout icon in primary brand color

#### Content Section
- **Title**: 24px, weight 700, -0.5 letter spacing
- **Primary Text**: 16px, weight 400, 60% opacity, 1.5 line height
- **Secondary Text**: 14px, weight 400, 45% opacity, 1.4 line height
- **Padding**: 24px horizontal

#### Action Buttons
- **Height**: 50px
- **Border Radius**: 12px
- **Spacing**: 12px between buttons
- **Primary (Log Out)**: Filled button, brand primary color, white text, weight 600
- **Secondary (Cancel)**: Outlined button, 1.5px border, brand primary color, weight 600

### Color Palette (from AppColors)
- **Primary**: #0B4EA2 (brand blue)
- **Background**: #E8EBE8 (light gray)
- **Text Dark**: #000000
- **Text Light**: #000000 @ 60% & 45% opacity
- **White**: #FFFFFF

### Typography
- **Font Family**: Roboto (system-wide)
- **Title**: 24px / 700 weight
- **Body**: 16px / 400 weight
- **Caption**: 14px / 400 weight
- **Button**: 16px / 600 weight

## User Experience Improvements

### Before (Old Design)
- ❌ Settings dialog with immediate logout on tap
- ❌ No confirmation step
- ❌ Easy to accidentally logout
- ❌ Basic AlertDialog appearance
- ❌ Unclear consequences

### After (New Design)
- ✅ Dedicated logout confirmation modal
- ✅ Clear two-step confirmation process
- ✅ Prevents accidental logouts
- ✅ Professional, modern aesthetic
- ✅ Clear messaging about consequences
- ✅ Visually distinct primary/secondary actions
- ✅ Tap outside to dismiss (barrierDismissible: true)
- ✅ Smooth animations and transitions

## Implementation

### Location
`lib/widgets/logout_confirmation_dialog.dart`

### Usage
```dart
final shouldLogout = await LogoutConfirmationDialog.show(context);
if (shouldLogout) {
  // Perform logout
}
```

### Integration
Updated in `lib/screens/dashboard_screen.dart`:
- Settings icon replaced with logout icon
- Tooltip updated to "Logout"
- Direct logout confirmation on tap
- Maintains all safety checks (context.mounted)

## Accessibility
- Clear, readable text at all sizes
- High contrast ratios for readability
- Descriptive tooltips and labels
- Dismissible via barrier tap or Cancel button
- Focus management for keyboard navigation

## Brand Alignment
✅ Consistent with Material Design 3
✅ Uses brand color palette throughout
✅ Matches existing button styles (12px radius)
✅ Maintains consistent spacing (8px, 12px, 16px, 24px grid)
✅ Typography aligned with app-wide Roboto font
✅ Shadow and elevation patterns consistent
✅ Icon style matches app conventions

