# RACKETMAN marketplace + Product Studio

## Current delivery status

Implementation is prepared, not connected to a production Supabase project. The existing public site is not replaced with an unconfigured catalogue. Seven initial products are in the SQL migration as drafts; no prices, stock quantities, conditions, photos or technical specifications were invented. User-provided names/year/color are retained verbatim for administrator verification, including “Bullpadell” and “EL JEFFE”.

Required to finish live rollout: Supabase project access, public project URL + publishable/anon key, an approved admin email, Vercel project access/domains. Never paste service-role keys or passwords into chat. Configure secrets in the hosting provider environment UI.

## Repository structure

- `app/marketplace/`: public catalogue and dynamic product pages, integrated with existing header/footer.
- `apps/admin/`: independent React/Vite dashboard with its own login and layout.
- `shared/catalog.ts`: shared Supabase queries, types and WhatsApp message generation.
- `supabase/migrations/001_marketplace.sql`: products, images, brands, admin profiles, inventory logs, RLS, storage policies, publication validation, sale RPC, seven seed drafts.
- `supabase/migrations/002_vercel_enquiries.sql`: optional migration for existing booking enquiry archival on Vercel.
- `deployment/`: environment templates and the Vercel booking adapter.
- `tests/marketplace-db.mjs`: PostgreSQL policy and inventory checks using an isolated PGlite database.

## Supabase setup

1. Create/select a Supabase project. Run `001_marketplace.sql` once in its SQL editor or apply via Supabase migrations. Apply `002_vercel_enquiries.sql` if migrating the existing booking archival to Vercel.
2. In Authentication, disable public user sign-up. Create/invite the approved administrator with email confirmation. Configure a strong password and SMTP for password recovery.
3. Grant the user admin access by running the following as the project owner, substituting the actual Auth user UUID (not their email):

```sql
insert into public.admin_profiles(id,display_name)
values ('AUTH_USER_UUID','RACKETMAN Admin');
```

Only project-owner SQL/service operations can add or remove administrators. Regular authenticated users cannot promote themselves. To revoke access, delete the corresponding profile and revoke their active Auth sessions.

4. Authentication URL configuration: set Site URL to the final admin origin and allow that exact origin in Redirect URLs for password recovery. Add localhost only for development. Configure production email delivery before testing Forgot password.
5. Storage bucket `racket-products` is private. Policies allow anonymous reads only for images linked to published products. Signed image URLs expire after five minutes; unpublishing removes access to new URLs, but existing signed links can remain valid until expiry.
6. No service-role key is needed for marketplace or CMS operations. Both use a publishable/anon key plus Supabase Auth/RLS. The optional existing booking archival adapter uses a server-only service-role key and a separate private `enquiry-photos` bucket.

## Local development

Requires Node 22.13+ and pnpm 11.25.0.

```sh
pnpm install --frozen-lockfile
# Configure root .env.local using deployment/public.env.example
pnpm dev
# Configure apps/admin/.env.local using deployment/admin.env.example
pnpm exec vite apps/admin
```

Product records are never kept in localStorage. Supabase Auth uses its standard browser session persistence only. The catalogue refreshes on window focus and every minute; dashboard data refreshes after each mutation or with Refresh. All database queries are protected by RLS, including requests made outside the UI.

## Separate Vercel deployments

Both apps use https://github.com/dianmuh42-lang/racketman. Create two Vercel projects linked to this repository.

**Public site:** Root Directory: repository root. Framework: Next.js. Install: `pnpm install --frozen-lockfile`. Build: `pnpm build`. Configure variables from `deployment/public.env.example`, then deploy. Attach `racketman.com` if owned and available.

**Admin:** Root Directory: `apps/admin`. Enable Vercel's option to include source files outside the Root Directory, because `shared/catalog.ts` is shared with the public app. Framework: Vite. Install: `cd ../.. && pnpm install --frozen-lockfile`. Build: `pnpm build`. Output: `dist`. The committed `apps/admin/vercel.json` handles client-side routes. Set variables from `deployment/admin.env.example`. Attach `admin.racketman.com` if owned and available.

Both deployments must use the same Supabase project. The root is a standard Next.js application; no source-generation step is required. The optional booking archival handler uses Supabase. The separately hosted original Sites deployment remains unchanged.

Environment changes require rebuilding both public and admin frontends. Set public website URL to the actual deployed origin; it is used for the admin “View marketplace” link. Product WhatsApp enquiries use the actual current product page URL.

The seven draft products are visible only to approved admins after migrations. Complete the fields, save the draft, upload photos, preview and publish. Deleting a product requires confirmation. Duplicate creates a draft with blank stock/SKU/media so it cannot accidentally list the same physical racket twice. Zero stock automatically becomes Sold Out. Reserve applies to the entire listing; record a sale decrements one unit and logs it atomically. Keep one physical second-hand racket per listing when reserving individually.

## Verification

```sh
node tests/marketplace-db.mjs
pnpm exec tsc --noEmit --incremental false
pnpm exec vite build apps/admin
```

Database tests exercise seven hidden drafts, anonymous/ordinary-user denial, admin allowlist, publish validation, image row visibility, atomic stock decrement, stale-write rejection and unpublishing. These are isolated PostgreSQL tests, not a claim that a production Supabase project has been configured.

Live acceptance checks still required after connection:

- Sign in as approved admin; reject an ordinary account; test recovery email and logout.
- Add/edit/duplicate/delete a test draft; upload/reorder/remove photos; verify private draft images are inaccessible without auth.
- Publish a complete test product; inspect it in an incognito public browser; verify filters, gallery, WhatsApp message and responsive layouts.
- Reserve and sell the test product; confirm purchase button disables and database inventory log changes.
- Unpublish it; verify public listing/details and new image downloads are inaccessible.
- Verify public booking/WhatsApp flow and photo archival on the final Vercel deployment. Vercel request-size limits apply to existing multipart enquiry uploads; WhatsApp remains the photo handoff path when website archival fails.
- Remove test records and keep all seven real listings draft until their information is verified.

Official references: https://supabase.com/docs/guides/database/postgres/row-level-security and https://supabase.com/docs/guides/storage/security/access-control
