# Absolut Gotland — Frontend Rewrite Plan (Milestone 1)

## 1. Ground Truths & Scope

- **Event:** Absolut Gotland (`absolutgotland.se`), an annual Swedish student festival (~900–1 100 attendees, held at Kneippbyn on Gotland). UI language is Swedish.
- **Tech stack:** Flutter Web (SDK `>=3.47.0`, Dart `>=3.13.0`) using the official standalone `material_ui` package, `go_router`, `get_it`, and `flutter_widget_from_html_core`.
- **Legacy references (read-only reference, no code reuse beyond HTML copy/assets):**
  - Legacy frontend: `../GotlandFrontend` (AngularDart) + `../FrontendShared`.
  - Legacy backend: `../GotlandBackend` (.NET Framework 4.8 Web API + OWIN monolith, hosted on IIS). API stays unchanged for now; backend rewrite comes later.
- **Overall roadmap:**
  1. **Milestone 1 (current):** Public, read-only user-facing website (CMS-like info site + dynamic news, pricing, and event status). **No authentication, no mutations.**
  2. **Milestone 2 (future):** Logged-in guest experience (booking queue/countdown, registration, day tickets, solo/waitlist, `/min-bokning`).
  3. **Milestone 3 (future):** Administrator experience (`/admin` — bookings, allocations, payments, news post editor, exports).

---

## 2. Backend API Contract (Read-Only, M1)

All legacy Web API responses use **PascalCase** JSON keys and currently allow cross-origin requests (`CorsOptions.AllowAll`). Production API root is `https://absolutgotland.se/api` (legacy local dev: `http://localhost:49265/api`).

| Endpoint | Purpose | Caching | Key fields |
| --- | --- | --- | --- |
| `GET /api/posts/window/{offset}/{limit}` | Paginated news feed posts (legacy page size: 5) | `ETag` (`If-None-Match` → `304`) | `Id`, `Content`, `ContentHtml`, `Created`, `Updated`, `Images` (`List<String>` GUIDs) |
| `GET /api/images/{imageId}` | Binary image for a news post | `Cache-Control: max-age=90d` | Raw bytes + `Content-Type` |
| `GET /api/event/active` | Active event metadata & booking state | `DynamicDataMaxAge` | `Id`, `Name`, `IsActive`, `IsLocked`, `Opening`, `Capacity`, `HasOpened`, `IsOpenAndNotLocked`, `IsInCountdown` |
| `GET /api/cabins/active` | Accommodation categories & per-person pricing | `StaticDataMaxAge` | `No` (0–5), `Name`, `Description`, `Count`, `PricePerPax` |
| `GET /api/cabins/details` | *(Optional)* Per-cabin-type breakdown | `StaticDataMaxAge` | `Id`, `Title`, `No`, `Capacity`, `Count` |
| `GET /api/cabins/capacity` | *(Optional)* Total capacity per cabin class | `StaticDataMaxAge` | Public, does **not** return remaining/claimed count (`ClaimedCapacity` / `PaidCapacity` require `Admin` role) |
| `GET /api/daybookings/types` | *(Optional)* Day ticket pricing | `StaticDataMaxAge` | `Id`, `Title`, `IsMember`, `Price` |
| `GET /api/daybookings/capacity` | *(Optional)* Day ticket count vs. capacity | No cache | `Capacity`, `Count` |

---

## 3. Architectural Decisions & Trade-offs

### Content authoring: HTML assets vs. alternatives
- **Current approach:** Basic `.html` files bundled in `articles/`, rendered via `flutter_widget_from_html_core`.
- **Assessment:** For this project, **keeping HTML for prose articles is a solid choice**:
  - The legacy content is already clean, minimal HTML (`h1`–`h3`, `p`, `strong`, `em`/`i`, `ul`/`ol`/`li`, `a`, `img`, `table`).
  - News posts from `GET /api/posts/window` already return `ContentHtml`, so `HtmlWidget` serves both articles and the news feed with one renderer.
  - Bundling ~8–10 static HTML files as Flutter assets totals only a few dozen KB.
- **Recommended pushback / refinements:**
  - **Use native Flutter widgets (or hybrid) for dynamic/structured pages:** The **Booking/Pricing** table (7 columns, dynamic API prices, checkmarks) and **Program** (schedule + ferry/bus timetables with `colspan="5"`) are awkward inside plain HTML on mobile screens. Render those tables/schedules as Flutter widgets (optionally paired with `HtmlWidget` for surrounding prose).
  - **Avoid inline `style="..."` in articles:** Apply consistent theme typography, colors, borders, and spacing centrally via `customStylesBuilder` / `customWidgetBuilder` on `HtmlWidget`.
  - **Wrap HTML tables for narrow screens:** Ensure any tables kept inside HTML scroll horizontally rather than overflowing or squeezing columns unreadable on phones.
  - **Sanitize/standardize the allowed HTML subset:** Document the supported tags and classes so authoring stays predictable and maintainable.

### Local search indexing (`SearchService`)
- **Drop (or version-key) the 24-hour `SharedPreferences` cache:** Stripping ~8–10 small bundled HTML files in memory takes only a few milliseconds per session. Caching the index in `localStorage` for 24 hours risks serving stale or missing articles after a deploy with negligible performance upside.
- **Parse HTML with `package:html` instead of regex:** `flutter_widget_from_html_core` already depends on `package:html`. The current `RegExp(r'<[^>]*>')` has two concrete bugs found in legacy articles:
  - **Comment leakage:** Outdated commented-out HTML containing tags (e.g. `<!-- <p>...</p> -->` in `about_faq_page.html`) stops matching at the first `>`, leaking hidden text into search results.
  - **Unescaped entities:** Entities like `&quot;` stay raw in snippets instead of decoding to `"`.
- **Fix query matching:** Current `RegExp(query)` treats user input as raw regex (`.`/`*` act as operators and `matchEnd` breaks when match length differs from `query.length`). Use `RegExp.escape(query)` or plain case-insensitive substring/multi-token matching.
- **Index per section (`h1`/`h2`/`h3`), not just first match per article:** Long pages like the FAQ return much better results when users see the matching section heading, multiple matches, and highlighted terms (ideally scrolling to the matched section).
- **Include metadata in search:** Add `title`, `summary`, and optional `keywords`/synonyms (e.g. `"tält"` ↔ `"camping"`, `"båt"` ↔ `"färja"`, `"sjuk"` ↔ `"vård"`) to the article registry, weighting title matches higher than body matches.
- **AI chatbot (deferred):** Client-side section search + Swedish synonyms covers almost all festival queries at zero cost and zero abuse risk. Keep `SearchService` behind a clean interface in case a backend-mediated assistant is ever added later.

### Flutter Web & festival-specific best practices
- **Mobile-first & patchy connectivity:** Attendees actively consult the schedule, map, and medical info at Kneippbyn on phones with congested mobile data. Keep initial payload lean, optimize images (current `img/karta.png` is ~962 KB — provide a lighter thumbnail/WebP alongside a full-res zoomable map), and consider testing WebAssembly (`flutter build web --wasm`).
- **SEO & social link previews:** Because Flutter Web renders to canvas, crawlers and Facebook/Instagram link previews only see `web/index.html`. Populate `lang="sv"`, Swedish `<title>`, `meta description`, and Open Graph (`og:*`) / favicon metadata properly.
- **IIS `Web.config` compatibility:** Legacy `GotlandBackend/Web.config` ignores static files using a fragile extension list (`.js|.css|.html|.ico|.jpg|.png|.gif|.pdf`) without `\.` escaping. Flutter Web also serves `.wasm`, `.mjs`, `.json`, `.bin`, `.otf`/`.ttf`/`.woff2`, `.frag`, and `.webp` — switch the IIS rule to skip existing files (`{REQUEST_FILENAME}` `matchType="IsFile"`) and verify required MIME types (`.wasm`, `.mjs`, `.json`, `.otf`, `.bin`).
- **Accessibility & browser basics:** Ensure deep-linkable URLs, working browser back/forward navigation, selectable text (`SelectionArea`), proper contrast, and clickable `tel:` links (important for SOS/medical numbers) alongside `mailto:` and external `https://` links.
- **Internal link contract:** Current `ArticleWidget` routes every non-external URL to `/article/$url`, which breaks links to top-level pages (e.g. FAQ linking to Booking, or Booking linking to Pricing/Contact). Adopt explicit root-relative links (e.g. `/booking`, `/contact`, `/program`, `/article/rules`).
- **Prepare architecture for M2 & M3:** Keep HTTP calls behind a thin `ApiClient` wrapper so OAuth2/JWT bearer token injection, 401 handling, and error mapping can be plugged in cleanly later without rewriting repositories.
- **State management:** Pick one lightweight, explicit pattern (e.g. `ValueNotifier`/`ChangeNotifier` controllers, or a simple package like `riverpod`/`bloc`) rather than mixing ad-hoc `FutureBuilder` calls directly inside widgets (also note `ArticleWidget` currently recreates its `Future` on every `build()`).

---

## 4. Open Questions

Decide these before or as we reach the corresponding phase:

1. **Booking → Program nav switch condition:** `GET /api/event/active` does **not** return an `IsFullyBooked` flag (legacy frontend manually commented out the `Bokning` link in HTML, and claimed-capacity endpoints require admin auth). Should the switch be driven by `event.IsLocked` (or `event.IsLocked && event.HasOpened`), or a manual config flag?
2. **URL scheme & legacy link compatibility:** Keep existing Swedish URLs (`/allt-om/...`, `/bokning`, `/program`, `/kontakt`, `/priser`, `/sos`) so old bookmarks, emails, social posts, and QR codes keep working, or switch to English slugs with redirects from legacy routes?
3. **Pricing page placement:** Keep Pricing merged inside the Booking page (as described in M1), or also expose `/priser` as a direct route/article (important when Booking is replaced by Program in the main nav)? Should day-ticket prices (`GET /api/daybookings/types`) also be shown?
4. **Booking page CTA during M1:** When the API reports `isInCountdown` or `isOpen` before M2 exists, what should the Booking page show (placeholder message, disabled button, or link to legacy booking flow)?
5. **Program page format:** Static HTML article (quickest to edit) vs. structured JSON/Dart schedule rendered as native Flutter widgets (better mobile UX, day tabs, easier-to-read ferry/bus tables, optional "happening now" highlight)?
6. **Scope of articles to migrate:** Include `healthcare_page.html` (`/sos` — medical hotline & tent hours) in M1? Keep `about_history_page.html` hidden (commented out in legacy site) or revive it?
7. **News feed layout & behavior:** The API supports 0, 1, or multiple images per post (`Images: List<String>`). How should 0-image and multi-image posts render (carousel vs. stacked)? Prefer infinite scroll or an explicit `"Visa äldre nyheter"` button?
8. **Image click-to-zoom UX:** In-app pinch/pan lightbox dialog (`InteractiveViewer`) vs. opening the full image in a new browser tab?
9. **Welcome text on Start page:** Keep as static bundled content (updated with a deploy each year, matching legacy site) or drive from a special/pinned post via API?
10. ~~**Visual design & branding:**~~ **Decided:** Light mode only (no dark mode, no monospace/techy styling). Soft light surfaces with subtle green-tinted bento cards and darkish Absolut Gotland green (`#007A29` / `#009900` seed family) reserved for headers, accents, and primary CTAs. Structure follows a compact top nav + search bar, a short hero (never full-viewport), and a state-aware asymmetric bento grid on `/` surfacing live status, photos, news, pricing/program, map, and SOS. Reuse legacy logo assets from `../GotlandFrontend/web/gfx/` where helpful.
11. **IIS cutover strategy:** Will M1 deploy alongside the legacy `/admin` and `/rindi` sub-apps in the same IIS root (`Web.config` already has rewrite rules for both)?

---

## 5. Milestone 1 Build Checklist

### Phase 0 — Foundation & WIP Cleanup
- [x] Fix async DI startup race: `await serviceLocator.allReady()` (with `WidgetsFlutterBinding.ensureInitialized()`) before `runApp`, or remove `SharedPreferencesWithCache` if search caching moves in-memory.
- [x] Fix `AppScaffold` navigation issues:
  - Align navigation destinations with `GoRouter` branch count (prevents `RangeError` on taps).
  - Replace `_isWeb()` platform check with pure responsive breakpoints (`< 720 px` mobile shell, `>= 720 px` desktop header) so narrow desktop windows and tablets behave cleanly.
  - Replace the `NavigationBar`-inside-`AppBar` hack (hardcoded `200.0` left margin) with a clean sticky desktop top bar (`max-width: 1120 px`): AG brand mark on the left, hierarchical nav links in the center, and compact **Sök** trigger + primary phase-aware CTA on the right; mobile uses a slim top bar (brand + search) paired with a thumb-friendly bottom `NavigationBar`.
- [x] Refine `GotlandTheme`: fix cramped `heightFactor: 0.9` / `letterSpacingDelta: -0.5` on global `TextTheme`, implement the light-mode soft-green + dark AG green palette (rounded `16–20 px` bento cards with subtle tinted fills and borders, zero dark mode / monospace), and define shared layout width constants (`1120 px` max bento/shell width, `820 px` max prose width).
- [ ] Add build-time API configuration via `--dart-define=API_ROOT=...` (defaulting to production or relative `/api` path, overridable for local dev).
- [ ] Add `http` dependency (and `package:html` as an explicit direct dependency if used by `SearchService`, plus `intl` if needed for Swedish date/SEK formatting).
- [ ] Choose and document lightweight state management approach (plus avoid triggering `Future` creation inside `build()`).
- [x] Update `web/index.html` and `web/manifest.json` (`lang="sv"`, Swedish `<title>`, description, Open Graph tags, icons, favicon, splash/loading indicator).
- [ ] Set up branding assets (logo, favicon, optimized festival map thumbnail + full-res image).

### Phase 1 — Backend API Layer & Models (Read-Only)
- [ ] Implement base `ApiClient` (base URL, timeouts, HTTP status handling, typed exceptions, ready for future auth headers in M2).
- [ ] Define immutable Dart models with PascalCase JSON parsing (`fromJson`):
  - `Event` (`Id`, `Name`, `IsActive`, `IsLocked`, `Opening`, `Capacity`, `HasOpened`, `IsOpenAndNotLocked`, `IsInCountdown`)
  - `CabinClass` (`No`, `Name`, `Description`, `Count`, `PricePerPax`)
  - `Post` (`Id`, `Content`, `ContentHtml`, `Created`, `Updated`, `Images`)
  - *(Optional, pending open question)* `DayBookingType`, `CabinClassDetail`, `DayBookingCapacity`
- [ ] Implement repositories registered in `service_locator.dart`:
  - `EventRepository`: `getActiveEvent()`, `getActiveCabinClasses()` (+ optional cabin details / day booking types).
  - `PostRepository`: `getWindow(offset, limit)` (respecting browser/ETag caching) and `imageUrl(imageId)`.
- [ ] Add shared Swedish formatters (SEK currency without unnecessary decimals, `0` → `'?'` fallback like legacy site, relative post timestamps `"för X min sedan"`, full date-time strings).
- [ ] Write unit tests for model parsing (PascalCase keys, nullable `Opening`, empty `Images` list) and error handling.

### Phase 2 — Routing & Dynamic Navigation Shell
- [ ] Define full route table in `lib/router.dart` (finalizing slug language & redirects from legacy URLs):
  - `/` — Start page
  - `/about` (or `/allt-om`) — About hub & search
  - `/article/:articleId` (or `/allt-om/:articleId`) — Article page (remove broken empty `articleId: ''` landing)
  - `/booking` (or `/bokning`) — Booking & pricing page (always reachable by direct URL even when hidden from nav)
  - `/program` (or `/allt-om/program`) — Program page (always reachable from About and by direct URL)
  - `/contact` (or `/kontakt`) — Contact page
  - *(Optional)* `/sos` — Healthcare / emergency page
  - *(Optional)* `/priser` — Dedicated route or redirect to Booking/Pricing
  - `errorBuilder` — Friendly Swedish 404 page with navigation back to Start / About.
- [ ] Fetch active `Event` state in an app-level controller and dynamically swap the primary nav slot between **Bokning** and **Program** when closed/fully booked (handle loading & API-error fallback gracefully so the nav never flickers awkwardly or crashes).
- [ ] Update browser document `<title>` per active route/article.
- [ ] Verify responsive shell across mobile (< 600 px), tablet (600–1024 px), and desktop (> 1024 px).

### Phase 3 — Content System, HTML Renderer & Image Viewer
- [ ] Expand `Article` model & `ArticleRepository` metadata (`id`, `title`, `summary`, `icon`, `isFeatured`, `keywords`, `asset`, `showInIndex`).
- [ ] Refactor `ArticleWidget`:
  - Cache the loaded HTML `Future` in `initState` / `didUpdateWidget` (instead of re-fetching on every `build()`).
  - Add proper error state UI (not just infinite `CircularProgressIndicator` if loading fails).
  - Centralize tag styling via `customStylesBuilder` to match `GotlandTheme`.
  - Support horizontal scrolling for wide HTML `<table>` elements on narrow screens.
  - Handle link routing properly: `http://`, `https://`, `mailto:`, `tel:` via `url_launcher`; root-relative paths (`/booking`, `/article/...`, etc.) via `go_router`.
  - Handle image taps safely (guard empty `sources`, handle both `asset:` and network URLs).
- [ ] Implement click-to-zoom image viewer (`InteractiveViewer` modal lightbox with close button, caption/alt text, and optional "open original" action).
- [ ] Document the supported HTML tag subset (e.g. inside `articles/README.md` or comments) and strip legacy inline Angular bindings (`[routerLink]`).
- [ ] Migrate, proofread, and update legacy HTML articles (see Section 6 inventory) — replace outdated dates/links and check for HTML comments/entities.

### Phase 4 — Local Search
- [ ] Refactor `SearchService`:
  - Keep search index in memory per session (remove stale-prone 24h `SharedPreferences` cache, or version-key it).
  - Parse HTML using `package:html` DOM text extraction (eliminates leaked HTML comments and decodes HTML entities like `&quot;`).
  - Escape user queries (`RegExp.escape`) and support case-insensitive multi-word queries + Swedish diacritics handling if helpful.
  - Index by section heading (`h1`/`h2`/`h3`) alongside article `title`, `summary`, and `keywords`, ranking title/keyword matches above body matches.
  - Return multiple matches per article/section with accurate snippet offsets and highlighted match spans.
- [ ] Build search UI (embedded prominently on the About page, and/or accessible via a dedicated route/query param like `/about?q=...`):
  - Debounced search input + clear button.
  - Result cards showing article title, section heading, highlighted extract, and tap-to-navigate (ideally scrolling to the matched heading).
  - Helpful empty states (before typing, and "inga träffar" with links to featured articles / Contact).
- [ ] *(Optional)* Decide whether Contact / Program / Pricing copy should also be indexed so users searching `"pris"`, `"buss"`, `"färja"`, or `"mejla"` find them.
- [ ] Write unit tests for `SearchService` (comments ignored, entities decoded, regex chars like `.`, `*`, `[` don't crash or wildcard, ranking, Swedish chars `åäö`).

### Phase 5 — Public Pages
- [ ] **Start page (`/`):**
  - **Compact hero (never full-bleed 100vh):** Concise title, dates/location (`Kneippbyn • Gotland`), short welcome line, and live event-phase badge so the bento grid starts immediately above/near the fold.
  - **State-aware asymmetric Bento Grid** (capped at ~5–7 purposeful tiles, collapsing cleanly to priority-ordered single column on `< 600 px`):
    - Primary wide status/action card driven by `GET /api/event/active` (Countdown → Boka stuga → Schema & Färja on-site).
    - Event atmosphere photo card(s) (real Kneippbyn/AG photos inside tiles rather than a full-screen blocker).
    - Dynamic preview cards linking directly to **Stugpriser** (live min/max SEK from API) or **Program / Nästa på schemat**, **Karta (Kneippbyn)**, and **SOS & Sjukvård** (1-tap `tel:` link).
  - **News Feed** section below the bento grid:
    - Card layout with post image(s) (16:9 / natural aspect ratio with loading skeleton & tap-to-zoom), rendered `ContentHtml`, relative timestamp with full date tooltip.
    - Handle 0-image, 1-image, and multi-image posts cleanly.
    - Pagination via `GET /api/posts/window/{offset}/{limit}` (`"Visa äldre nyheter"` button or infinite scroll).
    - Graceful loading, empty, and offline/API-error states with retry button.
- [ ] **About page (`/about` / `/allt-om`) & Article views:**
  - Brief intro text about Absolut Gotland.
  - Search bar & live search results.
  - Featured / top-linked articles (e.g. Hur bokningen går till, Program, Regler, Vanliga frågor, Karta, SOS/Vård).
  - Full list of remaining articles (e.g. Integritetspolicy, Kontakt).
  - Embedded clickable/zoomable map of Kneippbyn.
  - Clean article detail page with breadcrumb / back-to-About navigation and optional table of contents for long articles (FAQ, Program).
- [ ] **Booking page (`/booking` / `/bokning`):**
  - Load `Event` + `CabinClass` list in parallel with loading/error states and retry.
  - Status banner/section for each event state:
    - Not yet ready (`!isInCountdown && !hasOpened && !isLocked`)
    - Countdown (`isInCountdown` — show opening date/time)
    - Open (`isOpenAndNotLocked`)
    - Closed/locked (`isLocked` — mention waitlist, day tickets, camping alternatives, link to Program & Contact)
  - M1 placeholder/info where the M2 booking entry form will live.
  - Responsive **Pricing table** (categories 0–5, dynamic SEK price & description from API, feature indicators: Säng, Badrum, Kök, Städning, Bäddar). Use card layout or horizontal scroll on narrow mobile screens.
  - *(Optional)* Day ticket pricing (`GET /api/daybookings/types`).
  - Static accommodation explanation, travel info, link to `"Hur bokningen går till"`, and zoomable area map.
- [ ] **Program page (`/program`):**
  - Thu–Sun festival schedule + ferry departures + shuttle/Visby bus timetables (native responsive widgets or well-styled scrollable HTML tables).
  - Accessible both from the About page and directly from the primary nav when the event is locked/fully booked.
- [ ] **Contact page (`/contact` / `/kontakt`):**
  - Contact channels (`info@absolutgotland.se`, Facebook, Instagram).
  - Info & links for Gotlands studentkår Rindi, Sjöslagsgruppen (and Sjöslaget), and Kneippbyn.
  - Site attribution & GitHub open-source link.
- [ ] **SOS / Healthcare page (`/sos`)** *(if included in M1)*:
  - Prominent emergency/on-call numbers as clickable `tel:` links (`076-110 75 57`, `112`), medical tent hours, what they help with, and zoomable map.

### Phase 6 — Polish, Testing & Deployment
- [ ] Verify visual layout and usability at mobile (~375 px), tablet (~768 px), and desktop (1280+ px) widths in Chrome, Firefox, and Safari (including iOS/Android mobile web).
- [ ] Verify offline/API-down resilience (news feed and booking show clear Swedish retry messages; static articles & search still work offline once loaded).
- [ ] Audit image sizes (`karta.png` currently ~962 KB; consider WebP + thumbnail) and Flutter Web release bundle size.
- [ ] Run `flutter analyze` (0 issues) and `flutter test` (unit + basic widget/router tests).
- [ ] Update & test IIS `Web.config` rewrite rules (`IsFile` exclusion + MIME types for `.wasm`, `.mjs`, `.json`, `.bin`, `.otf`/`.ttf`/`.woff2`) while keeping `/api/*`, `/.well-known/*`, `/admin/*`, and `/rindi/*` working.
- [ ] Smoke-test production build (`flutter build web`) served through IIS with direct deep links and hard browser refreshes on nested routes.

---

## 6. Legacy Content Migration Inventory

Source directory: `../GotlandFrontend/lib/content/`

| Legacy file | Topic | M1 destination | Status |
| --- | --- | --- | --- |
| `about_booking_page.html` | Hur bokningen går till | `articles/booking.html` | Migrated (check internal link `pricing`, image zoom) |
| `about_rules_page.html` | Regler på AG | `articles/rules.html` | Migrated |
| `about_start_page.html` | Allt om AG overview | About hub page | Pending |
| `about_program_page.html` | Program, ferry & bus tables | Program page / article | Pending (contains 3 tables incl. `colspan="5"`) |
| `about_faq_page.html` | Vanliga frågor | `articles/faq.html` | Pending (contains HTML comments, `&quot;`, `[routerLink]`) |
| `about_privacy_page.html` | Integritetspolicy (GDPR) | `articles/privacy.html` | Pending |
| `healthcare_page.html` | Om någon behöver vård (`/sos`) | `articles/healthcare.html` or page | Pending (add `tel:` links) |
| `about_history_page.html` | Historik | TBD (hidden in legacy) | Pending decision |
| `pricing_page.html` | Priser & boendekategorier | Booking page (+ optional `/priser`) | Pending (hybrid dynamic table + prose) |
| `contact_page.html` | Kontakt & arrangörer | Contact page | Pending |
| `start_page.html` | Welcome copy + news feed | Start page | Pending |

---

## 7. Future Milestones (Out of Scope for M1)

- **Milestone 2 — Guest Booking & Self-Service:** OAuth2/JWT login (`/api/token`), booking candidate form & live countdown queue, solo/waitlist booking (`/stroplats`), day-ticket booking (`/dagbiljett`), logged-in `/min-bokning` portal.
- **Milestone 3 — Admin & Backend Rewrite:** Admin portal (`/admin` — dashboard, bookings, pax, cabin allocations, day bookings, payments, news post & image CRUD, exports, event lock toggle), followed by modernizing `GotlandBackend`.
