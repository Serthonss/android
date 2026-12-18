# PanganKita screenshot catalog

**43 unique captures**, grouped by user-facing flow. Dimensions are 1080 × 2338 physical pixels unless noted.

Screenshots captured from the Flutter demonstration are grouped by user-facing flow.
They document the appearance of example screens, **not** live merchant data,
actual reservations, payments, authentication, location, or messages.

Images here are **app output / review evidence**, not the external design
reference screenshots or HTML that contributors may receive for individual tasks.
Keep those design references outside the repository unless explicitly approved.

[Read the full app walkthrough](../APP_WALKTHROUGH.md) for screen-by-screen navigation and demo boundaries.

## Browse by flow

- [Home page](#home-page) (1)
- [Welcome and account recovery](#welcome-and-account-recovery) (2)
- [Search and filters](#search-and-filters) (3)
- [Product details](#product-details) (1)
- [Merchants and stores](#merchants-and-stores) (6)
- [Cart, checkout and payment previews](#cart-checkout-and-payment-previews) (6)
- [Order previews, pickup and review](#order-previews-pickup-and-review) (14)
- [Messaging previews](#messaging-previews) (2)
- [Notifications](#notifications) (1)
- [Profile, settings and support](#profile-settings-and-support) (6)
- [Location selection](#location-selection) (1)

## Screenshot inventory

### Home page

- [homepage-widget-render.png](home-page/homepage-widget-render.png)

### Welcome and account recovery

- [welcome-preview.png](onboarding/welcome-preview.png)
- [recovery-preview.png](onboarding/recovery-preview.png)

### Search and filters

- [search-empty-preview.png](search/search-empty-preview.png)
- [search-filter-preview.png](search/search-filter-preview.png)
- [search-results-preview.png](search/search-results-preview.png)

### Product details

- [product-detail-widget-render.png](products/product-detail-widget-render.png)

### Merchants and stores

- [nearby-stores-preview.png](merchants/nearby-stores-preview.png)
- [nearby-map-preview.png](merchants/nearby-map-preview.png)
- [directions-preview.png](merchants/directions-preview.png)
- [store-detail-preview.png](merchants/store-detail-preview.png)
- [store-tab-tentang.png](merchants/store-tab-tentang.png)
- [store-tab-ulasan.png](merchants/store-tab-ulasan.png)

### Cart, checkout and payment previews

- [cart-widget-render.png](cart-checkout/cart-widget-render.png)
- [checkout-widget-render.png](cart-checkout/checkout-widget-render.png)
- [payment-method-selection.png](cart-checkout/payment-method-selection.png)
- [payment-status-widget-render.png](cart-checkout/payment-status-widget-render.png)
- [payment-success-preview.png](cart-checkout/payment-success-preview.png)
- [payment-failed-preview.png](cart-checkout/payment-failed-preview.png)

### Order previews, pickup and review

- [active-orders-widget-render.png](orders/active-orders-widget-render.png)
- [completed-orders-widget-render.png](orders/completed-orders-widget-render.png)
- [canceled-orders-widget-render.png](orders/canceled-orders-widget-render.png)
- [order-search-preview.png](orders/order-search-preview.png)
- [order-detail-preview.png](orders/order-detail-preview.png)
- [order-help-preview.png](orders/order-help-preview.png)
- [pickup-preview.png](orders/pickup-preview.png)
- [review-preview.png](orders/review-preview.png)
- [customer-order-report-preview.png](orders/customer-order-report-preview.png) (780 × 2180; fictional order)
- [customer-order-report-large-text.png](orders/customer-order-report-large-text.png) (640 × 1480; fictional order, 1.6× text)
- [customer-report-form-sending.png](orders/customer-report-form-sending.png) (780 × 2180; simulated)
- [customer-report-form-send-failure.png](orders/customer-report-form-send-failure.png) (780 × 2180; simulated)
- [customer-report-form-photo-failure.png](orders/customer-report-form-photo-failure.png) (780 × 2180; simulated)
- [customer-report-form-photo-large-text.png](orders/customer-report-form-photo-large-text.png) (640 × 1480; simulated, 1.6× text, scrolled to actions)

### Messaging previews

- [chat-widget-render.png](messaging/chat-widget-render.png)
- [merchant-chat-preview.png](messaging/merchant-chat-preview.png)

### Notifications

- [notifications-widget-render.png](notifications/notifications-widget-render.png)

### Profile, settings and support

- [profile-preview.png](profile/profile-preview.png)
- [edit-profile-preview.png](profile/edit-profile-preview.png)
- [favorites-preview.png](profile/favorites-preview.png)
- [settings-preview.png](profile/settings-preview.png)
- [settings-terms-preview.png](profile/settings-terms-preview.png)
- [support-preview.png](profile/support-preview.png)

### Location selection

- [location-selection-preview.png](location/location-selection-preview.png)

## Maintenance

- Put each new Flutter UI capture in the folder for its screen or flow.
- Retain descriptive filenames; avoid meaningless numbering such as `final2.png`.
- Update links when moving a file and verify its actual image bytes did not change.
- Distinguish visual demo captures from approved external design references.
- The root `README.md` should link to selected captures, not duplicate this entire index.
