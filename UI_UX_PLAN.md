# KaamSetu UI/UX Overhaul — Plan

Branch: `ui-ux-improvement` · Scope: **presentation layer only** (Flutter `oops/` + React `admin/`).
**Hard rule: `backend/` and `ai-service/` are never touched.** No changes to API calls, models, services, state or business logic.

---

## 1. Audit — why it feels "cliché"

Measured on the current code:

| Finding | Number | Meaning |
|---|---|---|
| Hard-coded `Color(0x…)` in Flutter screens | **4,150** (only 108 distinct) | `AppColors` exists but is bypassed (344 uses) |
| Inline `TextStyle(` vs `textTheme` | **2,037 vs 15** | No type system in practice; 23 different font sizes |
| Top colour | `#2563EB` ×949, then slate `#0F172A/#64748B/#E2E8F0` | Whole app = Tailwind blue + slate + white cards = the "template" look |
| Admin hard-coded `[#hex]` classes | **4,090** (74 distinct) | Same problem on web |
| `Inter` font | **Not bundled** in either app | Flutter falls back to Roboto, web to system font — the "designed" type never renders |
| `Hero` / `CachedNetworkImage` | **0 / 0** | No shared-element transitions; images flicker and re-download |
| `Image.network` | 15 | No placeholders / fade-in / error states |
| Border radii | 22 distinct values | No consistent shape language |
| Admin dashboard | 4 identical stat cards, gradient icon-in-tinted-square, `font-black` + UPPERCASE tracking labels | The classic AI-template dashboard |

**Root cause:** the design system is defined but not enforced. Fixing it at the token level re-skins ~everything at once; per-screen work then only handles layout/hierarchy.

---

## 2. Design direction (what "professional" means here)

Borrowed principles, not copied pixels:

- **Airbnb** — photography/illustration-led cards, big rounded media, generous whitespace, one primary action per screen, sticky bottom CTA bar, bottom sheets for pickers, warm (not cold-blue) neutrals, soft layered shadows.
- **Urban Company / Swiggy / Zomato** — category grid with illustration tiles, trust cues (rating chip, verified badge, ETA), clear price breakdown, step-based booking with progress.
- **Linear / Stripe / Vercel dashboards** — calm neutral palette, hairline borders instead of heavy shadows, tabular numerals, status *dots* instead of rainbow pills, dense-but-readable tables, `⌘K` command palette, one accent colour used sparingly.
- **Apple HIG** — real hierarchy via size/weight not colour, 8-pt grid, motion that explains (not decorates).

**Anti-cliché rules** (applied everywhere):
1. No gradient-icon-in-coloured-square tiles. 2. No rows of identical stat cards — lead with one hero metric + sparkline. 3. No UPPERCASE-tracked micro-labels / `font-black`. 4. Blue is not the default for everything — accent only on primary actions & active state. 5. Max 2 border radii (12 controls / 20 cards) + pill. 6. Spinners → skeletons. 7. Every list has designed empty + error states.

### Proposed identity (tokens → swappable in one file)
- **Canvas:** warm off-white `#FAF8F5`, surfaces `#FFFFFF`, ink `#16130F`, muted `#6B645C`, hairline `#ECE7E0`.
- **Accent (brand):** confident **terracotta/saffron-red** (e.g. `#E8512F`) — warm, distinctive, Indian-market-friendly, not the default blue. Success green / warning amber / error red kept semantic.
- **Type:** one bundled family (Plus Jakarta Sans or Inter), 6-step scale (Display 28 / Title 20 / Section 17 / Body 15 / Caption 13 / Micro 11), tabular figures for money.
- **Shape:** radius 12 (inputs/buttons), 20 (cards/sheets), pill (chips). Shadow: 2 levels only.
- **Motion:** 150–250 ms ease-out; Hero on card→detail; fade-in images; staggered list entrance; press-scale on buttons.

---

## 3. Phases

### Phase 0 — Safety net (no visual change)
- Baseline: `flutter analyze` count, `npm run build` result, screenshot of key admin pages.
- Guardrail check run after every phase: `git diff --stat -- backend ai-service` must be **empty**; no edits in `**/services/`, `**/models/`, `api_endpoints.dart`.
- Commit per phase so any phase can be reverted alone.

### Phase 1 — Foundations (both apps) — *biggest leverage*
1. **Bundle the font** (Flutter `fonts:` in pubspec; admin via `@fontsource`/local files). Set `fontFamily` on `ThemeData` so inline `TextStyle`s inherit it automatically.
2. **Expand tokens**: `AppColors` (new palette + semantic aliases), `AppDimensions`, `AppRadius`, `AppShadows`, `AppMotion`, typed `AppText` scale. Admin: CSS variables + Tailwind `@theme` tokens.
3. **Mechanical codemod** (script, reviewed diff): map the ~12 dominant literals (`0xFF2563EB`→`AppColors.primary`, slate greys→neutral tokens, etc.) and the admin `[#hex]` classes → token classes. After this, changing the palette = editing one file.
4. **ThemeData rebuild**: buttons, inputs, chips, cards, app bar, bottom nav, sheets, dialogs, snackbars, page transitions (Cupertino-style slide / fade-through).
5. Dark-theme parity check.

### Phase 2 — Shared component library
- **Flutter** (`lib/shared/`): `AppButton` (primary/secondary/ghost, loading, press-scale), `AppTextField`, `AppChip`, `AppCard`, `SectionHeader`, `RatingChip`, `PriceRow`, `StickyCtaBar`, `AppBottomSheet`, `NetworkImageX` (cached, fade-in, placeholder — replaces `Image.network`), shimmer `Skeleton*`, redesigned empty/error states, bottom nav. Existing `service_card / worker_card / booking_card` redesigned in place (same constructors → no call-site churn).
- **Admin**: `StatCard` → `Metric` (hero + sparkline), `DataTable` (sticky header, row hover, density toggle, column menu, bulk bar), `StatusDot/Badge`, `PageHeader`, `FilterBar`, `Drawer` (detail side-panel), `Tabs`, `CommandPalette (⌘K)`, `Toast`, skeletons.

### Phase 3 — Customer app, by journey priority
1. Splash → onboarding → auth/OTP (first impression)
2. **Home** (1,054-line screen): search-first header, location chip, hero banner, category grid with illustration tiles, "Popular near you" cards, recently viewed, trust strip
3. Category → service list → service detail (Hero, sticky CTA, FAQ accordion, reviews summary)
4. **Inspection booking (₹99) + normal booking** — stepper, address/time pickers as sheets, clear price breakdown, payment summary
5. Quotation review/approval, payment, success state (celebration motion)
6. Bookings list + live tracking + chat
7. Profile, wallet, refer & earn, notifications, support, settings

### Phase 4 — Worker app
Dashboard (today's earnings hero + next job), job cards & job detail, quotation form, earnings/wallet, verification progress, performance.

### Phase 5 — Admin dashboard
Shell (slim sidebar + breadcrumb topbar + ⌘K) → Dashboard (hero metric, sparklines, "needs attention" queue instead of 4 equal cards) → Workers / Customers / Jobs / Payments tables & detail drawers → Verification, Complaints, Pricing, Analytics, Reports → Login page.

### Phase 6 — QA & polish
`flutter analyze` (no new warnings), `flutter test`, `npm run build`; contrast (WCAG AA) pass; text-scale 1.3× & small-screen overflow pass; admin visual check in Chrome (1440 / 1024 / 390); before/after screenshots; final guardrail diff.

---

## 4. Risks & how they're handled
- **Scale** (≈210 Flutter screens, 72 admin files): foundations + codemod first so every screen improves; hand-redesign the highest-traffic ~25 screens, rest inherit.
- **No visual runtime for Flutter without backend/device**: verify via `flutter analyze`, widget previews/goldens for new components; admin verified in browser. Will flag anything I couldn't see.
- **Regressions**: UI-only edits, per-phase commits, guardrail diff check.
- **Mobbin MCP** isn't authenticated yet — references come from first-principles knowledge of those products; can plug Mobbin in later for pattern checks.

## 5. Decisions needed from you
1. Brand accent: terracotta/saffron (recommended) vs keep blue vs other.
2. Order: start with Phase 1 foundations (recommended), or go straight to a specific screen.
