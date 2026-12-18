# PanganKita Flutter From-Scratch Implementation Plan

**Status:** Local Flutter prototype imported from the user-supplied ZIP.
This is not a continuation of the retired six development phases.

## Current application baseline

The Flutter app includes splash/welcome, local login and registration forms,
demo OTP verification (code `5102`), simulated password recovery, and a static
food feed with local search, category filters, and read-only product pages. Named
routes live in `app/app_routes.dart`; widgets own their local interaction state.
The supplied images and licensed Geist fonts are bundled assets. Satoshi is
downloaded during setup; text roles follow `docs/DESIGN.md`.

Product cards open `/products/<id>` using the selected local fixture. The detail
page owns temporary favorites, selected reference add-ons, and a bounded 1-10
quantity preview. Adding an item opens `/cart` with that selection. Home also
opens the cart. The app owns one in-memory `DemoCart` for the session; it is
neither persisted nor connected to inventory. Different add-on configurations
remain separate lines. All price arithmetic uses integer rupiah.

The cart supports quantity changes, individual removal, clearing, merchant
groups, illustrative pickup labels, and a zero demo service fee. Notes are a
local input exercise and are not sent or retained after leaving the page.
The `/checkout` page reads the same session cart and shows merchant pickup
labels, a sample pickup person, item details, a QRIS display example, and the
integer-rupiah payment summary. Its acknowledgement checkbox only enables
navigation to a payment preview; it never submits, reserves, charges, or clears items.
The pickup agreement links to an explanatory demo dialog, not a real service
policy. Checkout displays the user-supplied QRIS logo, not a scannable payment
code. The artwork came from Zonalogo; the contributor confirmed permission to
include it in the public repository. Independent rights verification was not
performed.
Empty carts cannot continue. Payment/profile/location actions remain demo
feedback rather than integrations. The review card, add-ons,
location, prices, and pickup clocks remain explicitly illustrative. There is
no actual ordering, reservation, payment, or merchant verification.

After the checkout acknowledgement, the demo button opens `/checkout/status`.
This page follows the middle panel of the payment design while explicitly
showing that no payment or order exists. The QR, countdown, and order ID areas
display "belum tersedia" placeholders. No scannable code, live countdown,
pickup code, or completed-order claim is presented. Back navigation leaves
the cart intact; the Home action returns to discovery without creating state.

These are demonstration flows: no server accounts, SMS/email, persisted
passwords, live location, orders, reservations, or payments are implemented.
The Home bottom navigation opens `/orders`, a preview of the supplied active
orders screen. Its two sample cards are clearly labeled as examples; pickup
codes remain unavailable. The completed tab follows the supplied screenshot
with two labeled sample cards and unavailable pickup/review history; the
canceled tab follows its supplied screenshot with one labeled sample card,
an unavailable cancellation reason, and a return-to-discovery action. Order search,
merchant chat and completed/canceled order details give unavailable feedback. Checkout does not
add entries to these tabs because it creates no order.
The active card's Detail Pesanan button opens `/orders/detail` with its selected
example product. Status, pickup code, payment method, and actual pickup time
remain unavailable; the displayed price and pickup deadline are examples.
Both help actions open an illustrative Bantuan Pesanan sheet with expandable
offline answers. It shows no actual order ID; contacting customer service
gives unavailable feedback. No order state is created or changed.
Unavailable integrations show feedback rather than performing remote actions.
The Home merchant banner opens `/stores/nearby`, a searchable display-only list
of four example merchants. Proximity, ratings, discounts, map, and opening hours
are not live data; unsupported actions show unavailable feedback.
The list's Lihat Peta action opens `/stores/map`, an illustrative map with
selectable example merchant pins and a link to the existing store detail. Pin
positions are fixed artwork, not device coordinates or live distance data.
The merchant sheet also opens `/stores/<id>/directions`, an illustrative route
with local travel-mode selection. Origin, route, distance, and travel time are
not live; opening an external map remains unavailable.
Selecting a merchant opens a display-only store detail. Mawar shows two sample
products and generated bakery preview photos. The add button changes only the
session cart. Ulasan shows the fixture rating and an empty review state;
Tentang shows the fixture category, pickup address, and pickup time. Reviews,
map, and merchant data are not connected to a service.
The Chat bottom tab opens `/chat`, a searchable display-only list of clearly
labeled example merchant conversations. Tapping a row or Chat Toko on an active
order opens `/chat/merchant` for that example merchant. Sample timestamps and
unread counts are display-only. Typed messages appear only in the page's
temporary local state and disappear on leaving. No messages or chat state are
fetched, exchanged, or saved.
The Home avatar opens `/profile`, a display-only example matching the first
account-design panel. Its name, email, and photo are sample data. Order history
and area selection open existing previews; confirming an example area from
Profile updates the Home area for the current app session. Other account actions
report that they are unavailable. No account record is loaded or changed.
Edit Profil opens /profile/edit, an illustrative form. Inputs are not saved.
Both Pusat Bantuan entries open `/profile/support`, a display-only example of
the support conversation panel. The product photo, order status, messages, and
timestamps are illustrative. Suggested prompts fill only the local text field;
send and attachment actions do not contact customer service or save a conversation.
The Notifications bottom tab opens `/notifications`, a filterable, explicitly
labeled visual preview. Its read markers change only in local widget state;
there is no push delivery, persisted notification, or actual order event.
Submitting Home search opens `/search`, which filters local example foods.
Category, nonnegative price range, and price order work locally; invalid and
reversed price ranges are rejected. Empty results offer a search edit action,
filter reset, and example recommendations. Result cards label distance as
unavailable and pickup times as examples. Distance and open-store filters
remain unavailable without live location or merchant hours.
Tests cover the demo flows, responsive layouts, typography, and social artwork.
Home's area label opens `/location`, an illustrative local area selector. It
does not request device location, display live map tiles, or filter food by
distance. Selecting an example area changes only the Home header label for the current app session; it survives Home tab navigation and selector reopening without persistence.

Retained infrastructure: `app/android/`, Flutter/Dart package manifest and
lockfile, strict analyzer/DCL/Dartrics rules, pinned development tool versions,
CI workflows, root/scoped `AGENTS.md` guidance, brand assets, and theme tokens.
No backend integration has been added. Preserve `PRD.md`, research and unrelated
repository subtrees unchanged.

The completed cards' Lihat Detail buttons open `/orders/pickup`, a read-only
example based on the Pengambilan reference. The code and pickup time are
unavailable. Beri Ulasan on either the completed card or pickup page opens
`/orders/review`, a local form preview with rating, tags, text, and
display-name controls. Photo and submit actions give unavailable feedback;
no review is uploaded or saved.

## Implementation stages

1. Receive user-approved screenshot(s) or HTML with the specific task. References
   are provided in the conversation or privately, not committed to Git.
2. Confirm intended screen flow and compare visual references with brand and PRD.
3. Implement a small, usable screen/flow using focused Flutter widgets and
   native layouts; avoid godfiles and speculative infrastructure.
4. Add the smallest real state/data abstraction required by observed behavior;
   create data/domain layers only where there are real responsibilities.
5. Add or replace relevant widget, state and domain tests for new behavior.
6. Render on a device/emulator, compare side-by-side to the supplied screenshot
   at the reference viewport, then check 320/360/390/412 widths and text scale.
7. Run complete CI quality gate; do not claim visual parity from code review.
8. Report exactly what is working, still demo-only and not yet implemented.

Possible future screen order **only when matching approved references are
provided**: Splash -> Welcome -> Login/Register -> OTP/Reset -> Consumer Home.
Do not assume these interfaces constitute real auth or a backend; do not invent
screens or silently restore the obsolete Flutter implementation.

## Engineering quality gates

From `app/`:

```powershell
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
dart run dart_code_linter:metrics analyze --fatal-style --fatal-performance --fatal-warnings lib
dart run dart_code_linter:metrics check-unused-code --analyze-private-members lib
dart run dart_code_linter:metrics check-unused-files lib
dart run dart_code_linter:metrics check-unnecessary-nullable lib
dart run dartrics analyze lib
flutter test --coverage
flutter build apk --debug
```

From repository root:

```powershell
git diff --check
git status --short
```

Do not change CI/linter rules merely to suppress a failure. The bootstrap smoke
test is not evidence for features that have not yet been implemented.

## Git discipline

Start each new workstream on an appropriate focused branch, following the
Conventional branch prefixes and workflow in `AGENTS.md` and `rules.md`.
Before changing branches, inspect `git status --short` and preserve any
existing uncommitted work. Do not encode a temporary cleanup branch name into
lasting repository instructions.

Review the full diff before staging. Commit or push only with explicit user
authorization and after required validation. Keep external screenshots/HTML
out of Git. Follow `.github/PULL_REQUEST_TEMPLATE.md` for every PR.

Pengaturan opens /profile/settings. Notification switches are examples and are not persisted.

Favorit Saya opens /profile/favorites. Favorites are illustrative and are not saved.

Recovery email opens /recover and the example OTP screen; no email is sent.

## Integrated payment preview examples (PRs #39, #40, #43)

The payment-status screen links to illustrative success and unsuccessful-payment layouts. Both are previews only: no charge, confirmed order, or server transaction is created. The success example handles multiple merchants without attributing their pickup times to one merchant. The unsuccessful example also lists merchants accurately. The checkout and failure screens can open the local payment-method selection preview; no payment method is saved or charged. These screens reconcile contributions from @Serthonss in PRs #39, #40, and #43.

## Merchant pickup verification preview

From Home, open the store preview, select Pesanan, then Cek kode. The
`/merchant/pickup-verification-preview` page checks only two synthetic six-digit
examples: `000000` matches the demonstration order and `000001` shows an
uncertain result. A matching code needs both checklist items before handoff
can be simulated. Reusing that example during the same visit shows the
already-used state; returning to the order queue does not change it.

The QR preview explains the manual fallback without opening the camera or
requesting any permission. No customer code, real order, identity, payment or
stock is read, saved or modified. The screen is scrollable with larger text;
the input has a persistent label and errors include text, not only color.

## Empty merchant pickup queue

From Home, open the merchant preview, choose Pesanan and select Siap Diambil.
The existing merchant orders route shows that no example orders are waiting:
the pickup confirmation illustration is decorative, and the banner reports
no pickup records in this preview, not a live or inferred count. Lihat pesanan
selesai selects the Selesai tab; Kelola penawaran opens the existing
merchant surplus preview. Cek kode still opens the separate local pickup
verification preview. This screen does not read or change any actual orders,
pickup status, payment or inventory.
