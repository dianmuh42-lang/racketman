# RACKETMAN — Developer handoff

## Scope and delivery state

The owner requested a source handoff instead of creating Supabase or deploying. No Supabase project, admin account or production credentials have been created. No marketplace changes have been deployed to the existing public website.

This repository includes the existing RACKETMAN public website and its assets, marketplace listing and product pages, a separate admin app, shared Supabase integration, SQL migrations, private image-storage policies, environment templates and automated database checks.

## Start here

1. Read `MARKETPLACE-SETUP.md` and the environment examples in `deployment/`.
2. Create a Supabase project and apply the two migrations. Migration 002 is needed if the existing booking enquiry archival should be enabled on Vercel.
3. Configure Auth, invite the owner-approved admin email and insert that Auth UUID into `admin_profiles` using owner SQL. Do not add public sign-up or expose a service-role key to the frontend.
4. Set the public and admin environment variables. Both apps must point to the same project.
5. Run the local checks and complete the live acceptance checklist below.
6. Deploy two Vercel projects from this repository. Confirm final domains with the owner before changing DNS.

## Integration map

| Area | Files / backend |
| --- | --- |
| Public marketplace | `app/marketplace/`, `shared/catalog.ts` |
| Existing public pages | `app/site.tsx`, `app/globals.css`, `public/assets/` |
| Admin dashboard | `apps/admin/src/main.tsx`, `apps/admin/src/style.css` |
| Database and access | `supabase/migrations/001_marketplace.sql` |
| Booking archival | `app/api/leads/route.ts`, migration 002, optional server-only service-role key |
| Environment examples | `deployment/public.env.example`, `deployment/admin.env.example` |
| Database checks | `tests/marketplace-db.mjs` |

The public site only queries published products. The admin app uses Supabase Auth and an explicit admin allowlist. RLS protects every data request. Image storage is private; published image objects are accessible via short-lived signed URLs. Marketplace data refreshes every 60 seconds and on window focus. Purchases are enquiries via WhatsApp, not checkout or online payment.

## Initial catalogue

Seven products are included as SQL seed drafts. Only names and explicitly provided years/colors are entered. All photos, prices, stock, condition and unverified technical specifications must be supplied and checked by the owner before publishing. Preserve the supplied spellings until verified with the owner.

## Checks completed

- Isolated PostgreSQL tests: seven hidden draft seeds; anonymous/ordinary-user access restrictions; no self-promotion to administrator; incomplete publication rejection; published image and storage visibility; atomic sale decrement; stale sale rejection; unpublish hides products and their storage objects.
- Admin production build and TypeScript checks.
- Public Next.js production build from the final handoff source.
- Browser review of desktop marketplace empty state and admin login layout.

## Required live acceptance checks

These have **not** been validated against a real Supabase project:

- Admin sign-in, account denial, session expiry, logout and recovery-email delivery.
- Create, edit, duplicate and delete a test product; verify error and success states.
- Upload JPG/PNG/WebP images; reorder and remove them; verify cover image and private draft access.
- Publish, edit and unpublish a complete test product; verify public sync, gallery, product metadata, search, filters and sort.
- Reserve, release and record a sale; verify disabled purchase states and inventory audit records.
- Verify WhatsApp message includes the current product name, IDR price and page URL. Opening WhatsApp must never send the message automatically.
- Test desktop, tablet and mobile widths, including the mobile filter drawer, navigation and touch interactions. No real-device QA has been completed.
- Verify the existing booking flow and optional enquiry uploads. Hosting request-size limits can be smaller than the browser upload allowance; the form retains a WhatsApp fallback.
- Delete disposable test records and keep the seven supplied products in draft until verified.

## Implementation notes

- Private signed image links can remain accessible for up to five minutes after unpublishing. New signed links are denied immediately by policy.
- Reservations apply to a whole listing; use one listing per physical second-hand racket when reserving individually.
- The preview modal and mobile filter drawer should receive a keyboard/focus accessibility pass during final acceptance QA.
- Configure production SMTP and Auth redirect allowlist before testing password recovery.
- No credentials are included. Node modules, build outputs and local runtime files are excluded from the handoff.
