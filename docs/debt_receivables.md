# Product Requirements Document (PRD)
## Money Manager — Debt & Receivables Feature

**Version:** 1.0  
**Status:** Proposed  
**Feature:** Debt & Receivables

## 1. Overview

### 1.1 Background

Managing personal finances does not only involve tracking income and expenses but also keeping track of debts and receivables.

Users may lend money to others or borrow money from someone. Without proper tracking, it can become difficult to remember outstanding amounts, payment history, and repayment status.

The Debt & Receivables feature provides a dedicated space for users to manage borrowed and lent money independently from their primary financial records.

### 1.2 Objectives

- Allow users to track personal debts and receivables.
- Help users monitor outstanding balances.
- Record repayments and payment history.
- Provide a clear overview of borrowed and lent money.
- Keep debt and receivable records completely separate from the main financial balance.

## 2. Feature Description

### 2.1 Debt (Hutang)

Debt represents money that the user borrows from another person or entity.

Users can:
- Add a new debt record.
- Specify the lender's name.
- Set the borrowed amount.
- Add a description or note.
- Set an optional due date.
- Record partial or full repayments.
- View outstanding debt balances.
- Mark a debt as fully paid.

### 2.2 Receivables (Piutang)

Receivables represent money that the user lends to another person or entity.

Users can:
- Add a new receivable record.
- Specify the borrower's name.
- Set the lent amount.
- Add a description or note.
- Set an optional due date.
- Record partial or full repayments.
- View outstanding receivable balances.
- Mark a receivable as fully collected.

## 3. Core Business Rules

### 3.1 Financial Separation

Debt and receivable activities must not affect the user's primary financial balance.

This means:

1. Creating a debt record must not increase the main balance.
2. Creating a receivable record must not decrease the main balance.
3. Recording a debt repayment must not affect the main balance.
4. Recording a receivable collection must not affect the main balance.
5. Debt and receivable transactions must remain separate from regular income and expense transactions.
6. All debt and receivable calculations must be handled independently.

**Important:** This feature is strictly for tracking purposes and must not automatically create income or expense transactions.

### 3.2 Outstanding Balance Calculation

**Debt:**

Outstanding Debt = Original Amount − Total Repayments

**Receivables:**

Outstanding Receivable = Original Amount − Total Collections

Example:

| Item | Amount |
|---|---:|
| Original Debt | Rp1,000,000 |
| Total Repayments | Rp400,000 |
| Outstanding Debt | Rp600,000 |

### 3.3 Payment Status

Each record should have one of the following statuses:

| Status | Description |
|---|---|
| Unpaid | No repayment or collection has been recorded. |
| Partially Paid | Some amount has been repaid or collected. |
| Paid | The full amount has been repaid or collected. |
| Overdue | The due date has passed and an outstanding balance remains. |

Overdue status should take priority over Unpaid or Partially Paid when the due date has passed.

## 4. Functional Requirements

| ID | Requirement | Priority |
|---|---|---|
| FR-01 | Users can create debt records. | High |
| FR-02 | Users can create receivable records. | High |
| FR-03 | Users can edit existing records. | High |
| FR-04 | Users can delete existing records. | High |
| FR-05 | Users can record partial repayments and collections. | High |
| FR-06 | The system automatically calculates outstanding balances. | High |
| FR-07 | The system automatically updates payment statuses. | High |
| FR-08 | Users can view debt and receivable histories. | Medium |
| FR-09 | Users can view individual record details. | High |
| FR-10 | Users can filter records by payment status. | Medium |
| FR-11 | Users can view total outstanding debts and receivables. | High |

## 5. UI/UX Requirements

### 5.1 Design System Consistency

The Debt & Receivables feature must strictly follow the existing Money Manager design system.

All UI components must maintain consistency with the application's existing visual language and design patterns.

The following aspects must follow the existing design system:

- **Spacing:** Consistent padding, margins, gaps, and spacing.
- **Typography:** Existing font family, font sizes, font weights, and line heights.
- **Colors:** Existing color palette and semantic color usage.
- **Components:** Reuse existing cards, buttons, inputs, badges, and other shared components.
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

### 5.3 Main Overview

The main Debt & Receivables page should display:

- Total outstanding debt.
- Total outstanding receivables.
- Number of active debt records.
- Number of active receivable records.
- A list of recent records.

Users should be able to distinguish between debt and receivables easily.

### 5.4 Record Management

Each record should display:

- Person's name.
- Original amount.
- Outstanding amount.
- Due date, if available.
- Payment status.

Users should be able to access record details and manage repayments or collections.

### 5.5 Record Details

The detail page should contain:

- Person's name.
- Original amount.
- Total amount paid or collected.
- Remaining balance.
- Description or note.
- Creation date.
- Due date.
- Payment history.
- Current payment status.

## 6. Payment Management

### 6.1 Partial Payments

Users should be able to record multiple repayments or collections until the outstanding balance reaches zero.

Example:

Original debt: Rp1,000,000

| Payment | Amount | Remaining |
|---|---:|---:|
| Initial | Rp0 | Rp1,000,000 |
| Payment 1 | Rp200,000 | Rp800,000 |
| Payment 2 | Rp300,000 | Rp500,000 |
| Payment 3 | Rp500,000 | Rp0 |

### 6.2 Payment Validation

- Payment amounts must be greater than zero.
- Payment amounts must not exceed the outstanding balance.
- A fully paid record cannot receive additional payments.
- Payment history must reflect all recorded repayments or collections.

## 7. Acceptance Criteria

- [ ] Users can create, edit, and delete debt records.
- [ ] Users can create, edit, and delete receivable records.
- [ ] Users can record partial repayments and collections.
- [ ] Outstanding balances are calculated correctly.
- [ ] Payment statuses update automatically.
- [ ] Users can view payment history.
- [ ] Overdue records are identified correctly.
- [ ] Total debts and receivables are displayed separately.
- [ ] No debt or receivable activity affects the main financial balance.
- [ ] No automatic income or expense transaction is created.
- [ ] The feature follows the existing Money Manager design system.
- [ ] The feature works consistently across supported screen sizes.

## 8. Out of Scope

The following features are excluded from the initial release:

- Automatic payment processing.
- Bank account integration.
- Automatic income and expense synchronization.
- Interest rate calculations.
- Late payment penalties.
- Automatic payment reminders.
- External debt collection services.

## 9. Implementation Priority

| Phase | Scope |
|---|---|
| Phase 1 | Debt and receivable creation and management. |
| Phase 2 | Partial payments, balance calculations, and payment statuses. |
| Phase 3 | Overview dashboard, history, and filtering. |

**End of Document**