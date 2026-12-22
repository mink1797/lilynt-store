# LILYNT Commerce Platform — Implementation Plan

## Project objective
Build LILYNT's own multi-category commerce platform, launching with Fashion first and keeping the catalogue architecture ready for Beauty, Personal Care, Home & Living, and Food & Spices.

Reference experience: Sana Fashion Studio (inspiration for shopping patterns only). Use LILYNT's own brand identity, content, product photography, and business rules.

## Repository and deployment
- Repository: mink1797/lilynt-store
- Base branch: lilynt-fashion-storefront
- Working branch: lilynt-commerce-foundation
- Current frontend: React 19 + Vite 8
- Hosting: Vercel project lilynt-store
- Custom domains attached to the Vercel project: lilynt.com and www.lilynt.com
- Dedicated database project identified: LILYNT Fashion Store (Supabase project ref lmtdwtforihrzpgsgnmw)

### Live infrastructure findings (22 December 2026)
- https://www.lilynt.com currently serves the LILYNT corporate website.
- lilynt.com redirects to www.lilynt.com.
- Current Vercel production deployment is READY and was built from branch corporate-restoration-preview (commit bd4f0e398fedfacc0e03274038ad92859ed5e461).
- The fashion storefront branch has a separate READY preview deployment; it is not production.
- The commerce-foundation branch has a separate READY preview deployment at https://lilynt-store-12ruuzwxq-lilynt.vercel.app.
- The Vercel project's existing SUPABASE_URL environment variable points to the LILYNT appointments project, not the dedicated fashion database. Do not reuse that value for commerce.
- The dedicated LILYNT Fashion Store Supabase project reports ACTIVE_HEALTHY in project metadata, but SQL/table inspection timed out twice. Retry database inspection after the connection issue clears.

Do not promote a preview to production or change DNS/domain routing until the replacement has passed acceptance testing and the owner approves launch. The current corporate website should remain live during development.

## Current implementation assessment
The fashion branch contains a polished responsive storefront prototype with homepage, Women/Girls/Kids collections, product cards, search, sorting, size selection, quick view, wishlist state, cart drawer, and informational pages.

The following are prototype-only or not yet implemented:
- Products are hardcoded sample data.
- Cart and wishlist are in-memory state and are not persistent.
- Checkout is a placeholder alert.
- Customer authentication and account pages are not implemented.
- Order creation, payments, refunds, shipping labels, tracking, and notifications are not integrated.
- No operational admin panel is present.
- Newsletter/contact forms are not connected to a service.
- Product availability, inventory reservation, tax and shipping calculations are not authoritative.

## Architecture decision
Preserve the existing Vite + React storefront in the first delivery to reduce risk to the approved visual direction. Add Supabase as the commerce backend:
- Supabase Auth for customer/admin authentication.
- PostgreSQL for catalogue, inventory, customers, carts, orders and configuration.
- Supabase Storage for LILYNT-owned product images and media.
- Edge Functions or trusted server-side functions for checkout, payment verification, order status transitions, and privileged admin actions.
- Vercel for frontend deployment and preview environments.
- Razorpay for India-first payments, subject to merchant onboarding; add international payment providers only after eligibility and settlement requirements are confirmed.

Never expose service-role or payment secrets in browser code. Use a publishable key in the frontend, row-level security on all exposed tables, server-side validation for prices/discounts/stock, and verified payment webhooks.

## Initial data model
- profiles, roles, role_permissions
- departments, categories, collections
- products, product_variants, product_media
- inventory_locations, inventory_levels, inventory_movements
- customer_addresses
- carts, cart_items, wishlists, wishlist_items
- orders, order_items, order_events
- payment_attempts, payment_webhook_events, refunds
- shipping_zones, shipping_methods, shipments
- coupons, promotions, promotion_redemptions
- product_reviews
- newsletter_subscribers, contact_enquiries
- site_pages, homepage_sections, banners, store_settings
- admin_audit_logs

All commerce tables must have explicit ownership/access policies. Admin permissions must be based on trusted role records, not user-editable profile metadata.

## Customer storefront delivery
1. Preserve and refine the existing LILYNT fashion design.
2. Build category and product pages with stable URL slugs, pagination, filtering, sorting and search.
3. Add product variants (size, colour, SKU), stock state, image gallery, care/fabric details and delivery estimates.
4. Persist carts and wishlists for signed-in customers; support a safe guest-cart merge.
5. Build customer registration, login, password recovery, profile, addresses and order history.
6. Build checkout with server-calculated totals, delivery address, shipping method, tax, coupon validation and payment initiation.
7. Create order only through a trusted checkout workflow; confirm paid status only from verified gateway callbacks/webhooks.
8. Add shipment tracking, cancellation/return requests and transactional email/WhatsApp notifications.

## Admin delivery
- Overview: sales, orders, conversion and low-stock indicators.
- Catalogue: products, categories, collections, media, variants and SEO metadata.
- Inventory: stock adjustments, movement history and low-stock thresholds.
- Orders: payment state, fulfilment, shipment, cancellation and returns.
- Customers: customer profiles and order history with least-privilege access.
- Promotions: coupons, rules, start/end dates and usage limits.
- Content: banners, homepage sections, policy pages and navigation.
- Operations: shipping zones, methods, taxes, payment settings and notification templates.
- Team: role-based access, admin activity log and audit history.
- Reports: sales, product performance, inventory and customer summaries.

## Rollout sequence
### Phase 0 — Infrastructure validation
Verify Supabase project status, schema, migrations, RLS, Storage policies, Vercel environment-variable names/targets, deployment branch settings, domain ownership and production/preview separation. Supabase project metadata reports ACTIVE_HEALTHY, but database table inspection timed out twice and remains outstanding.

### Phase 1 — Commerce foundation
Create migrations, RLS policies, seed categories, product APIs/data access, environment separation and a safe preview deployment.

### Phase 2 — Fashion catalogue
Replace sample products with database-backed products; add category/product routes, variants, filters, search and inventory display.

### Phase 3 — Customer accounts
Authentication, profile, addresses, persistent cart, wishlist and order history.

### Phase 4 — Checkout and fulfilment
Shipping/tax configuration, payment gateway sandbox, verified webhooks, order lifecycle, email notifications and tracking.

### Phase 5 — Admin console
Secure admin login, role permissions, catalogue/inventory/order/content management, audit trail and reports.

### Phase 6 — Quality and launch
Test mobile/desktop, accessibility, SEO, performance, security, RLS, payment failure/retry, duplicate webhooks, stock contention, refunds and backups. Obtain owner approval before production promotion.

## Launch gates
- No sample catalogue or placeholder checkout in production.
- No payment marked successful without verified gateway confirmation.
- No client-trusted product price, discount, tax or shipping total.
- RLS enabled and tested on every exposed table.
- Admin routes and privileged functions protected by server-verified roles.
- Policies, shipping rates, taxes, returns, contact details and legal pages approved by LILYNT.
- Production deployment and domain cutover explicitly approved by the owner.
