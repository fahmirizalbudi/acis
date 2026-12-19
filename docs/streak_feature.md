# Product Requirements Document (PRD)
## Money Manager — Streak Feature

**Version:** 1.0  
**Status:** Proposed  
**Feature:** Daily Streak

## 1. Overview

### 1.1 Background

Managing personal finances requires consistency in recording daily income and expenses. However, users may sometimes forget to record their transactions.

The Streak feature aims to encourage users to maintain consistent financial tracking habits by rewarding consecutive days of recording transactions.

### 1.2 Objectives

- Encourage users to record transactions daily.
- Build consistent financial management habits.
- Increase user engagement and retention.
- Motivate users through streak milestones.

## 2. Feature Description

### 2.1 Streak Concept

A streak represents the number of consecutive days a user successfully records at least one valid transaction.

A streak increases when the user records at least one income or expense transaction within a calendar day.

**Example:**

| Day | Activity | Streak |
|---|---|---:|
| Monday | Record a transaction | 1 |
| Tuesday | Record a transaction | 2 |
| Wednesday | Record a transaction | 3 |
| Thursday | No activity | 0 |
| Friday | Record a transaction | 1 |

### 2.2 Qualifying Activities

Activities that count toward a streak:

- Adding an income transaction.
- Adding an expense transaction.

Activities that do not count:

- Opening the application.
- Viewing the dashboard.
- Editing existing transactions.
- Viewing transaction history.

## 3. Business Rules

1. Users must record at least one valid transaction per day.
2. Multiple transactions on the same day count as only one streak day.
3. A streak increases once per calendar day.
4. Missing one calendar day breaks the current streak.
5. The next valid transaction starts a new streak at 1.
6. Current streak and longest streak are tracked separately.
7. Streak calculations follow the user's local timezone.

## 4. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR-01 | Display the user's current streak. | High |
| FR-02 | Automatically increase the streak after a valid daily transaction. | High |
| FR-03 | Reset the streak when a user misses a day. | High |
| FR-04 | Display the user's longest streak. | Medium |
| FR-05 | Display a weekly and monthly streak calendar. | Medium |
| FR-06 | Show achievements when users reach specific milestones. | Medium |

## 5. UI/UX Requirements

### 5.1 Design System Consistency

The Streak feature must strictly follow the existing Money Manager design system.

All UI components must maintain consistency with the application's existing visual language and design patterns.

The following aspects must follow the existing design system:

- **Spacing:** Consistent padding, margins, gaps, and spacing.
- **Typography:** Existing font family, font sizes, font weights, and line heights.
- **Colors:** Existing color palette and semantic color usage.
- **Components:** Reuse existing cards, buttons, badges, and other shared components.
- **Borders:** Follow existing border styles, widths, and corner radii.
- **Layout:** Maintain consistent alignment, positioning, and responsive behavior.
- **Icons:** Use the existing icon library and sizing conventions.
- **Interactions:** Follow existing hover, active, pressed, and disabled states.

### 5.2 Implementation Guidelines

1. Reuse existing design tokens and shared components.
2. Do not introduce unnecessary new visual styles.
3. Maintain consistent padding, margins, and typography across all screens.
4. Avoid hardcoded styling values when existing design tokens are available.
5. Ensure the feature integrates naturally into the existing application interface.
6. Do not modify unrelated UI components or existing application layouts.

### 5.3 Dashboard Streak Card

Display a streak card on the main dashboard containing:

- Current streak count.
- Streak icon.
- Weekly activity overview.
- Longest streak.
- Today's activity status.

### 5.4 Streak Details

Provide a dedicated section or page displaying:

- Current streak.
- Longest streak.
- Total active days.
- Monthly activity calendar.
- Completed milestones.

## 6. Streak Milestones

Display achievements when users reach the following milestones:

| Milestone | Achievement |
|---|---|
| 3 Days | Getting Started |
| 7 Days | One Week Strong |
| 14 Days | Consistent Saver |
| 30 Days | Financial Discipline |
| 60 Days | Money Master |
| 100 Days | Financial Legend |
| 365 Days | Year of Discipline |

Each milestone should only be awarded once.

## 7. Acceptance Criteria

- [ ] Streak starts at 1 after the first valid transaction.
- [ ] Streak increases only once per calendar day.
- [ ] Multiple transactions in one day count as one streak day.
- [ ] Opening the application does not increase the streak.
- [ ] Missing one day breaks the current streak.
- [ ] Longest streak updates when a new record is achieved.
- [ ] Weekly and monthly activity calendars display correctly.
- [ ] Milestone achievements appear when reached.
- [ ] The feature follows the existing Money Manager design system.
- [ ] The feature works consistently across supported screen sizes.

## 8. Out of Scope

The following features are excluded from the initial release:

- Streak Freeze.
- User leaderboards.
- Friend streak competitions.
- Monetary or points-based rewards.
- Notifications and reminders.
- Penalties for broken streaks.

## 9. Implementation Priority

| Phase | Scope |
|---|---|
| Phase 1 | Core streak calculation and tracking. |
| Phase 2 | Dashboard streak card and activity calendar. |
| Phase 3 | Milestone achievements. |

**End of Document**