# AI Design Prompt — Personal Finance Management App (Flutter + Supabase)

## 1. Project Overview
**App Name:** Catatan Keuangan Pribadi (Personal Finance Management)
**Type:** Single-user, private, cross-device sync via Supabase
**Platforms:** Android (APK native) + iOS (Flutter Web / PWA via Vercel/Cloudflare) — 100% Free Tier
**Core Focus:** Fast transaction entry, real-time wallet balances, monthly cashflow reports

---

## 2. Tech Stack & Design Constraints
- **Flutter 3.50.1** + Dart 3.14.0
- **material_ui: ^1.1.0** (Material 3, NOT `package:flutter/material.dart`)
- **Supabase** (PostgreSQL, Auth, RLS, Views, RPC)
- **intl: ^0.20.3** → Indonesian locale (`id_ID`), Rupiah format (`Rp`)
- **Mobile-first** responsive (works on web too)
- **Touch targets ≥ 48dp**, contrast ≥ 4.5:1, accessibility labels

---

## 3. Data Models (Already Implemented)

### Wallet
- `id`, `user_id`, `name`, `type` (cash/bank/ewallet), `initial_balance`, `created_at`, `updated_at`

### WalletBalance (View)
- `id`, `user_id`, `name`, `type`, `initial_balance`, `current_balance` (computed: initial + income + transfer_in - expense - transfer_out)

### Category
- `id`, `user_id`, `name`, `type` (income/expense), `icon`, `created_at`

### TransactionItem
- `id`, `user_id`, `wallet_id`, `target_wallet_id?`, `category_id?`, `type` (income/expense/transfer), `amount` (>0), `note?`, `transaction_date`, `created_at`, `updated_at`
- **Transfer rule:** `type='transfer'` → `target_wallet_id` required & ≠ `wallet_id`; otherwise `target_wallet_id` = null

### MonthlySummary (RPC)
- Input: `p_year`, `p_month`
- Output: `total_income`, `total_expense`, `net_cashflow` (ignores 'transfer')

---

## 4. Services Available (Ready to Use)
- `WalletService`: `getAll()`, `getBalances()`, `create()`, `update()`, `delete()`
- `CategoryService`: `getAll()`, `getByType(income|expense)`, `create()`, `update()`, `delete()`
- `TransactionService`: `getAll({filters})`, `create()`, `update()`, `delete()`, `getMonthlySummary(year, month)`

---

## 5. Screens to Design (Phase 3)

### A. DashboardScreen (Home after login)
**Data needed:**
- Total combined balance = sum of all `WalletBalance.currentBalance`
- List of wallet cards (name, type icon, current balance, color by type)
- Monthly summary cards: Income (green), Expense (red), Net (blue/black)
- Quick action buttons: + Pemasukan, + Pengeluaran, ↔ Transfer

**Layout:** Single column scroll, wallet cards horizontal or vertical, summary cards row of 3.

### B. QuickAddTransactionScreen (Bottom sheet or full screen)
**Tabs/Mode:** Pemasukan | Pengeluaran | Transfer
**Fields per mode:**
- **Income/Expense:** Wallet (dropdown), Category (dropdown filtered by type), Amount (number pad), Note (optional), Date (default today)
- **Transfer:** From Wallet, To Wallet (different), Amount, Note, Date
**Validation:** Amount > 0, wallets differ for transfer, category matches type
**Submit:** Call `TransactionService.create()` → show SnackBar success/error → close/navigate back

### C. TransactionHistoryScreen
**Features:**
- Filter bar: Month picker (default current), Wallet filter (all/wallet), Category filter, Type filter
- List: Date, Wallet badge, Category icon+name, Type badge (income/expense/transfer), Amount (color: green/red), Note
- Swipe/long-press → Edit / Delete
- Pull-to-refresh
- Empty state illustration

### D. MasterDataScreen (Tabs: Dompet | Kategori)
**Dompet tab:**
- List: name, type badge, initial balance, current balance (from view)
- FAB → Add/Edit Wallet dialog (name, type, initial_balance)
- Delete with confirmation (blocked if transactions exist due to FK RESTRICT)

**Kategori tab:**
- Segmented: Income / Expense
- List: name, icon, type
- FAB → Add/Edit Category dialog (name, type, icon picker)
- Delete with confirmation

---

## 6. Existing UI Foundation (Do Not Redesign)
- **AppTheme** (`lib/utils/app_theme.dart`): Material 3, seed `#1E40AF` (blue), accent `#059669` (green), 48dp min button height
- **Formatters** (`lib/utils/formatters.dart`): `formatRupiah()`, `formatIndonesianDate()`, `showAppSnackBar()`
- **LoginScreen**: Email/password form, validation, SnackBar feedback, loading state
- **HomeScreen**: Placeholder with `_AuthGate` routing

---

## 7. User Flows

```
Login → Dashboard
  ├─ FAB/Quick Actions → QuickAddTransaction → (success) → Dashboard (refresh)
  ├─ Wallet Card Tap → TransactionHistory (filtered by wallet)
  ├─ Summary Card Tap → TransactionHistory (filtered by type)
  ├─ Menu → MasterData (Dompet/Kategori CRUD)
  └─ Profile/Logout
```

---

## 8. Design Style Preferences
- **Clean, minimal, finance-app feel** — trustworthy, not playful
- **Color coding:** Income = green (`#059669`), Expense = red (`#DC2626`), Transfer = blue (`#2563EB`), Neutral = gray
- **Wallet type icons:** Cash 💵, Bank 🏦, E-wallet 📱 (Material Icons)
- **Category icons:** Use Material Icons, user picks from grid
- **Typography:** Roboto/Inter, clear hierarchy (headline, title, body, label)
- **Spacing:** 8dp grid, 16dp screen padding, 12dp card padding
- **Dark mode:** Support via `material_ui` ColorScheme (auto from seed)

---

## 9. Accessibility & Polish
- Semantic labels on all icon buttons
- Sufficient contrast in both light/dark
- Loading states (CircularProgressIndicator) on all async actions
- Error SnackBar with action (Retry) where applicable
- Confirmation dialogs for destructive actions (delete)
- Keyboard types: `TextInputType.number` for amount, `TextInputType.text` for note
- Date picker: `showDatePicker` with `initialDate: DateTime.now()`

---

## 10. Deliverables Expected from AI Designer
1. **DashboardScreen** widget code (Flutter + material_ui)
2. **QuickAddTransactionScreen** widget code (3 modes)
3. **TransactionHistoryScreen** widget code (with filter bar)
4. **MasterDataScreen** widget code (2 tabs, dialogs)
5. **Reusable widgets:** WalletCard, TransactionTile, SummaryCard, FilterChips
6. **Color/Icon specs** for wallet types & categories
7. **Responsive notes** (mobile vs web width breakpoints)

---

## 11. Prompt for Image Generation (if needed)
> "Clean modern fintech mobile app UI, Material 3 design, Indonesian Rupiah currency. Dashboard with wallet balance cards (blue/green/teal), monthly summary cards (income green, expense red, net blue), quick action buttons. Transaction list with color-coded amounts, category icons, swipe actions. Master data CRUD dialogs. Light and dark mode. High contrast, 48dp touch targets. Professional, trustworthy, minimal."

---

## 12. Files to Reference (Already in Repo)
- `lib/utils/app_theme.dart` — theme definition
- `lib/utils/formatters.dart` — formatting helpers
- `lib/services/*.dart` — service APIs
- `lib/models/*.dart` — data models
- `supabase/schema.sql` — DB schema for field types/constraints

---

**Use this prompt with any AI designer (v0, Galileo, Uizard, Figma AI, or code-gen) to generate Phase 3 UI screens that plug directly into the existing Flutter + Supabase codebase.**