# RACKETMAN

Public website and racket marketplace with a separate Product Studio admin application.

- Public: Next.js, React, existing RACKETMAN design.
- Admin: React/Vite in `apps/admin`.
- Shared backend: Supabase PostgreSQL, Auth and private Storage, protected by RLS.
- Two separate Vercel projects connected to this repository.

**Status:** Implementation prepared and locally checked. Production Supabase connection, administrator provisioning, deployment and live end-to-end acceptance checks remain pending. The seven supplied rackets are seeded as drafts with unknown details left blank.

Start with [DEVELOPER-HANDOFF.md](DEVELOPER-HANDOFF.md). Read [MARKETPLACE-SETUP.md](MARKETPLACE-SETUP.md) for configuration, SQL migrations, environment variables, security and deployment instructions.

```sh
pnpm install --frozen-lockfile
pnpm dev
# Separate terminal:
pnpm admin:dev
```

```sh
pnpm test:db
pnpm typecheck
pnpm admin:build
pnpm build
```

Never commit credentials or service-role keys. Product purchases are reviewed and sent by the customer through WhatsApp.
