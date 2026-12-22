# LILYNT Store — Launch and Operations Setup

## Current preview
- Working branch: `lilynt-commerce-foundation`
- Preview: https://lilynt-store-2wm031wf3-lilynt.vercel.app
- Admin route: https://lilynt-store-2wm031wf3-lilynt.vercel.app/admin
- The preview is not production and does not replace the current corporate website.

## Implemented in the branch
- Existing LILYNT React/Vite storefront retained and connected to a live Supabase catalogue query.
- Cart and wishlist persist in the browser.
- Preview mode clearly labels sample products as non-purchasable.
- Product catalogue schema and row-level security migration added.
- Public read access is limited to active catalogue records.
- Staff product, category, variant and media management is guarded by database roles.
- Product image Storage bucket policies included in the migration.
- Secure magic-link admin sign-in and catalogue management UI added at /admin.
- Vercel SPA rewrites route /admin to the React application.
- Supabase URL and publishable key configured only for preview deployments on this development branch.

## Database migration
The Supabase project metadata is healthy, but database SQL connections timed out during this session. The migration file is committed at:

`supabase/migrations/202612220001_lilynt_fashion_commerce.sql`

Apply this migration in the Supabase SQL editor for project `lmtdwtforihrzpgsgnmw` after confirming the database is available. Then verify the public tables, RLS policies, and Storage bucket.

## First administrator bootstrap
1. Open the preview at /admin and request a magic-link sign-in using the intended administrator email.
2. Complete sign-in.
3. In the Supabase SQL editor, assign the administrator role to the verified account by replacing the email below with the exact account email:

```sql
insert into public.store_user_roles (user_id, role)
select id, 'admin'
from auth.users
where lower(email) = lower('ADMIN_EMAIL_HERE')
on conflict (user_id, role) do nothing;
```

Only do this for an owner-controlled, verified email address. Do not grant admin access to a public/shared mailbox unless the owner explicitly chooses it.

## Required before accepting customer payments
- Real product names, original product images, sizes/variants, prices, MRP, SKUs and stock quantities.
- Approved shipping zones, shipping charges, delivery estimates and fulfilment partner.
- Approved returns, exchanges, cancellation, privacy and terms policies.
- Business GST/tax treatment and invoice requirements confirmed by the business accountant.
- Razorpay merchant onboarding and live credentials; payment creation and webhook signature verification must run server-side.
- Customer support email and phone/WhatsApp details.
- Production Supabase schema applied and tested, with backups and security checks.
- Production Vercel environment variables configured separately from preview.
- End-to-end testing of order placement, failed/duplicate payments, stock concurrency, cancellation, refunds and order notifications.

## Launch safety
Do not mark orders paid based on browser redirects. Do not expose Supabase service-role keys or payment secrets in Vite environment variables. Do not promote the preview to production until the database migration, admin bootstrap, real catalogue, policies and payment workflow have been verified and the owner has approved the production cutover.
