# SAMS Part 6 — Deployment, Security and Final Test Guide

## What Part 6 adds

- A database security-hardening migration with narrow helper functions for checking teacher ownership and active parent-to-learner links.
- A server-side `manage-parent` Supabase Edge Function. It verifies the caller's session and teacher role, verifies that the learner belongs to that teacher, creates a parent Auth account, creates its `profiles` row, and creates the active parent/learner link. The service-role key is read only from Edge Function environment variables.
- A deployment checklist, role-based test matrix, backup/rollback guidance, and a consolidated project package containing Parts 1–5.

## Important boundary

The browser application does not yet contain a complete teacher-facing parent-account form that calls `manage-parent`. Deploying the function makes the protected server endpoint available; it does not add that missing form. Parent account creation should therefore be performed only by an authorized administrator through a controlled, authenticated integration until the UI is implemented and reviewed. The function creates a new parent account; it intentionally does not search for or link an existing email account.

## Before deployment

1. Keep the current production database unchanged and create a full backup.
2. Create a separate Supabase test project.
3. Review the base schema and apply the migrations in the order documented in `README.md` (Parts 1–5, then Part 6).
4. Confirm the deployed schema actually contains every referenced table and column. Do not run a migration blindly against an existing project.
5. Set `APP_ORIGIN` to the exact deployed site origin. Set the Supabase URL, anon/publishable key, and service-role key in the Edge Function environment. Never expose the service-role key in browser code, `.env` variables prefixed with `VITE_`, source control, or a downloadable package.
6. Deploy the function: `npx supabase functions deploy manage-parent`.
7. Test using separate teacher, student, parent A, and parent B accounts with deliberately different learner links.

## Role-based security test matrix

| Test | Expected result |
|---|---|
| Teacher reads own learners and records | Allowed |
| Teacher attempts to read another teacher's private source records | Denied |
| Student reads own approved public records and attendance | Allowed |
| Student reads another learner's records | Denied |
| Parent A reads a learner actively linked to Parent A | Allowed, sanitized records only |
| Parent A reads a learner linked only to Parent B | Denied |
| Parent reads raw `assessment_scores`, import mappings, or teacher audit logs | Denied |
| Parent/student reads active materials shared with their learner/class | Allowed |
| Parent/student writes or deletes learning materials | Denied |
| Non-teacher calls `manage-parent` | HTTP 403 |
| Teacher tries to link a learner owned by another teacher | HTTP 404 |
| Duplicate parent email is submitted | Account creation fails safely; existing account is not disclosed or linked |

## Data and operational safeguards

- Preserve the non-destructive import rule: new workbook uploads must not delete records omitted from the new file. Resolve uncertain learner matches manually.
- Publish only teacher-approved records. Student/parent public records must expose scores only for Written Works, Summative Exam 1, Summative Exam 2, and Term Exam. Performance Tasks expose status only.
- Keep ECR templates in the review state until their applicability and formulas are independently checked. Structural scanning is not official formula validation.
- The learning-materials bucket in earlier migrations is public. Upload only teacher-approved, non-confidential teaching resources. Never store student records, private communications, or personal information in that bucket.
- Configure regular database backups and test a restore. Keep workbook source files and import history under the school's approved storage and retention rules.
- Review Supabase Auth email/password settings, session expiry, account recovery, rate limits, and audit logging before issuing credentials.

## Known limitations — do not treat as production sign-off

- No live Supabase migration or RLS test was run as part of this package.
- No real account provisioning was performed. The Edge Function has not been deployed or exercised against your project.
- The teacher-facing parent management UI is not complete.
- The browser-local ECR library is not synchronized across devices. Official DepEd template formulas and grade computations have not been verified.
- Automated Node tests and JavaScript syntax checks do not replace a production build, browser testing, database policy tests, or school privacy/security approval.
- Do not import real learner data or distribute student/parent credentials until the test matrix passes in a separate test project and the school/system administrator approves the setup.

## Rollback

Do not attempt an improvised rollback on a live database. Restore the pre-migration backup in the test environment first and document any rows or policies created by each migration. For production, use a reviewed forward-fix or a verified restore plan approved by the database administrator.
