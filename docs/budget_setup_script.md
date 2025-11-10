# SCAN-IT! Onboarding & Budget Setup Flow
## UX Copy Script

---

## Screen 1: Welcome Intro

### Visual Elements
- Large welcome illustration/icon (wallet with sparkles)
- App logo at top

### Copy

**Headline:**
```
Welcome to SCAN-IT!
```

**Subheadline:**
```
Your smart expense tracker
```

**Body Text:**
```
Setting up budgets helps you:
• Get spending insights and alerts
• Track progress toward your goals
• Never overspend again
```

**Primary CTA:**
```
Set Up My Budget
```

**Secondary CTA (Text Link):**
```
Skip for now
```

---

## Screen 2: Budget Setup (Core Task)

### Visual Elements
- Progress indicator (Step 2 of 3)
- Category icons with input fields

### Copy

**Headline:**
```
Set Your Monthly Budget
```

**Subheadline:**
```
How much do you plan to spend this month?
```

**Body Text (Helper):**
```
Don't worry, you can always adjust these later.
```

### Budget Input Fields

**Categories (with default suggestions):**
1. **Dining** - ₱2,500
   - Icon: restaurant
   - Color: Red (#FF6B6B)

2. **Groceries** - ₱5,000
   - Icon: shopping_cart
   - Color: Teal (#4ECDC4)

3. **Transportation** - ₱1,500
   - Icon: directions_car
   - Color: Yellow (#FFD93D)

4. **Utilities** - ₱2,000
   - Icon: lightbulb
   - Color: Mint (#95E1D3)

5. **Other** - ₱1,000
   - Icon: category
   - Color: Purple (#B8B8D1)

**Total Budget Display:**
```
Total Monthly Budget: ₱12,000
```

**Primary CTA:**
```
Continue
```

**Secondary CTA (Text Link):**
```
Skip this step
```

### Input Field States

**Default State:**
- Light background (#D7E2E7)
- Border: 1px solid #0B4EA2
- Placeholder text: "0.00"
- Prefix: "₱"

**Active/Typing State:**
- Border: 2px solid #0B4EA2
- Shadow: 0 0 0 3px rgba(11, 78, 162, 0.1)
- Keyboard type: decimal

**Error State:**
- Border: 2px solid #FF6B6B
- Helper text: "Please enter a valid amount"
- Red tint on icon

**Success State:**
- Border: 1px solid #4ECDC4
- Subtle green checkmark

---

## Screen 3: Confirmation

### Visual Elements
- Success checkmark animation (circular, green)
- Confetti or celebration animation (subtle)

### Copy

**Headline:**
```
You're All Set!
```

**Subheadline:**
```
Your monthly budget of ₱12,000 is ready
```

**Body Text:**
```
Start scanning receipts to track your spending. You'll get alerts when you're close to your budget limits.
```

**Primary CTA:**
```
Start Tracking
```

---

## Navigation Flows

### Primary Flow (Complete Setup)
```
Login → Welcome → Budget Setup → Confirmation → Dashboard
```

### Skip Flow 1 (Skip from Welcome)
```
Login → Welcome → [Skip] → Dashboard
```

### Skip Flow 2 (Skip from Budget Setup)
```
Login → Welcome → Budget Setup → [Skip] → Dashboard
```

### Returning User Flow
```
Login → Dashboard (bypass onboarding entirely)
```

---

## Voice & Tone Guidelines

- **Friendly but professional**: Use conversational language without being overly casual
- **Encouraging**: Frame budget-setting as empowering, not restrictive
- **Clear & concise**: Every word should have a purpose
- **Actionable**: CTAs should be specific and direct
- **Trustworthy**: Use language that builds confidence in data security

---

## Accessibility Requirements

- All CTAs must be minimum 44x44pt tap targets
- Color contrast must meet WCAG AA standards
- Text must be readable at 16px minimum
- Screen readers must properly announce all elements
- Skip links must be easily discoverable
- Keyboard navigation must be logical and complete

---

## Animation Timing

- Welcome screen fade-in: 300ms ease-out
- Budget input focus: 200ms ease-in-out
- Confirmation success: 500ms spring animation
- Screen transitions: 350ms ease-in-out
- Button press: 100ms scale down (0.95)

---

## Copy Length Limits

- Headlines: Maximum 40 characters
- Subheadlines: Maximum 60 characters
- Body text: Maximum 150 characters per paragraph
- Button labels: Maximum 20 characters
- Helper text: Maximum 50 characters

