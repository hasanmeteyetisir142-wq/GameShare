# GameShareBase full backup (2026-12-21)

This branch is an export snapshot of the GameShareBase application and its connected Supabase backend.

## Source
- GitHub: https://github.com/hasanmeteyetisir142-wq/GameShare
- Source branch at export: main
- Vercel project: gameshare (project ID prj_IVRwBoBN4kdi0QfF3cRdwopc9izG)
- Production domain: https://gamesharebase.vercel.app
- Supabase project ref: rwcfwtmptvlqajiojpio
- Supabase URL: https://rwcfwtmptvlqajiojpio.supabase.co

## Included
- Root app files from the source GitHub branch (including index.html and vercel.json).
- Supabase Edge Function source code under supabase/functions/.
- Supabase schema metadata snapshot: supabase/schema-snapshot.json (tables/columns, constraints, indexes, RLS policies, triggers, SQL functions, extensions, storage buckets).
- Generated current-schema SQL: supabase/schema.sql (tables, constraints, indexes, RLS policies, SQL functions and triggers; review before applying).
- Game records and complete HTML/JS code in supabase/data/games-part-*.json. Contains 41 rows including soft-deleted rows; this is app content, not Auth user accounts.
- Deployment/configuration notes and required secret names.
- API key setup guide: API-KEY-KURULUM-REHBERI.md (exact file/secret locations and safe setup steps).

## Edge Functions
- gameshare-ai v11
- gameshare-codecheck v21
- gameshare-admin v12

Required Edge Function secrets (set in the NEW Supabase project; values are deliberately not exported):
- SUPABASE_URL
- SUPABASE_SERVICE_ROLE_KEY
- GEMINI_API_KEY
- GEMINI_CODECHECK_API_KEY

The Supabase project ref and URL above identify the CURRENT project only. On a new project, update the URL/key settings and redeploy all functions.

## Vercel
- Project ID: prj_IVRwBoBN4kdi0QfF3cRdwopc9izG
- Runtime setting reported: Node.js 26.x; no framework detected.
- Latest production deployment was READY and built from GitHub main commit 3c0968ad800c623325219c252233c7ff948486f8.
- Project environment variable list returned empty (no visible Vercel env vars at export time).
- Domains returned by project: gamesharebase.vercel.app and gameshare-lemon.vercel.app. Project metadata also listed generated Vercel deployment domains.
- /admin and /extras rewrites are in vercel.json.

## Supabase migrations
The remote project records these migration versions/names:
- 20261201153908 gameshare_base_economy
- 20261201154025 gameshare_base_economy_and_ownership
- 20261201154057 gameshare_secure_game_ownership_insert
- 20261201154127 gameshare_ai_question_billing
- 20261201154319 gameshare_atomic_view_milestones
- 20261201154354 gameshare_security_and_index_cleanup
- 20261201154426 gameshare_auth_creator_profile_trigger
- 20261201154452 gameshare_market_column_permissions
- 20261201154500 gameshare_market_seller_listing_rpc
- 20261201184333 add_game_code_review_workflow
- 20261201184805 allow_secure_game_review_submissions
- 20261202211145 copy_game_base_rewards

Important: Supabase's migration history API exposed version/name records, not the original ordered migration SQL files. supabase/schema.sql is a generated current-schema snapshot intended for a fresh project, not the original migration chain or a full pg_dump. Review extension availability, auth dependencies, grants and security before applying; use the migration list for historical reference.

## Important migration caveats
- Auth users/passwords/sessions are NOT exported. Create/import users separately using a secure Supabase Auth migration process; never put passwords or service keys in this repo.
- Vercel SSO/deployment protection is account-level configuration and may need to be reconfigured on the new Vercel project.
- Supabase project secrets are not readable/exported by this backup.
- Storage file objects and any external provider data are not included (bucket configuration is listed in schema snapshot).
- This backup is a snapshot of source and database game content; verify all SQL functions/RLS policies and test auth, BASE wallet, rewards, AI editing, code checks, admin actions and game publishing after restore.

## Deploy outline
1. Create a new Supabase project and set the new project URL and publishable/anon key in index.html (replace old project URL/key references).
2. Recreate database schema, indexes, constraints, RLS policies, triggers and SQL functions from schema-snapshot.json; apply suitable migrations.
3. Set the four Edge Function secrets listed above in the new Supabase project.
4. Deploy the three folders under supabase/functions with Supabase CLI.
5. Connect this Git branch/repository to Vercel; keep vercel.json and static root settings.
6. Configure required domain and access protection.
7. Test signup/login, game publish/play, copy attribution, 10-view BASE rewards, AI editing, code analysis and /admin.

## Export provenance
Created from the live GitHub main branch, Vercel project metadata, Supabase Edge Function source and live public-schema metadata on 2026-12-21. No secret values are embedded.
