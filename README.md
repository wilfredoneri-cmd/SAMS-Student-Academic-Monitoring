# Student Academic Monitoring System (SAMS)

**SAMS Part 3 update · v0.5.0**

SAMS is a teacher-managed academic monitoring web application. This release extends the first interface with a Supabase multi-class database design and workbook-aware import adapters for the two sample Attendance & Class Record workbooks supplied for Grade 9 and Grade 11.

> **Important deployment notice:** This is a configurable development release, not a production-approved student information system. Supabase authentication/database access requires your project and account configuration. The Excel import tools are designed for the supplied worksheet layouts, but imports must be run and checked in a configured teacher account. OneDrive synchronization is not active. Official ECR workbook formulas and transmutation have not yet been validated against actual ECR files, so SAMS does not calculate or transfer official final grades in this release. Do not enter identifiable learner data until the privacy, authorization, hosting, and security checks are complete.

## 1. What is included

| Feature | Status in this release |
|---|---|
| Responsive teacher and student dashboards | Implemented; parent dashboard remains a future phase |
| Fictional local demo data | Implemented; browser-local only |
| Supabase email/password sign-in wiring | Implemented; requires your Supabase project |
| Teacher/student role separation | Database schema and application flow included; deployment tests still required |
| Student-only sanitized publication table | Implemented in schema; student role has no read policy for raw scores, attendance, rubrics, or workbook mappings |
| Multi-grade, multi-section, multi-subject class groups | Database tables and teacher UI included |
| Student enrollment in multiple class groups | Included |
| Teacher-only assessment, score, attendance, and import records | Included in schema and teacher pages |
| Student publication of approved Written Works, Summative Exam 1, Summative Exam 2, and Term Exam scores | Approval flow included; must be tested in configured Supabase project |
| Status-only student display for Performance Tasks | Implemented in publication projection; raw numerical scores are excluded |
| Grade 9 workbook structure recognition | Implemented for supplied sample layout |
| Grade 11 workbook structure recognition | Implemented for supplied sample layout |
| Male/female roster-block detection | Implemented for supplied samples |
| Grade 9 two-section attendance sheets | Implemented; select the section before importing |
| Grade 11 attendance date labels on the roster-header row | Implemented |
| Assessment heading and maximum-score detection | Implemented where the source layout has a detectable maximum-score row; Summative Test #1/#2 aliases are recognized |
| Approved category limits | Scanner reports over-limit categories and blocks score import until the conflict is resolved; extra source entries are not silently discarded |
| Assessment category validation | Written Works 5, Summative Exam 1 1, Summative Exam 2 1, Term Exam 1, Performance Tasks 3; excluded categories are not imported |
| Workbook mapping and import-run history | Implemented; requires database migration |
| Attendance status mapping | Explicit teacher mapping required; source codes are never guessed |
| Score validation and teacher approval gate | Implemented; imported scores remain unapproved and unpublished |
| Re-import publication invalidation | Database trigger removes stale student snapshot after a score/status change or approval removal |
| Rubric scoring assistant | Legacy code retained but removed from the active navigation; not part of the requested assessment workflow |
| OneDrive / Microsoft Graph synchronization | Not implemented/configured in this release |
| Official ECR formula and transmutation integration | Pending inspection and validation of the actual ECR workbooks |
| Online hosting | Requires your hosting account and deployment configuration |

## 2. Start the local demonstration

The demo contains fictional learners only. It is not connected to Supabase and cannot import real workbooks.

Requirements: Windows 10/11 or another supported desktop OS, and Node.js 20 or newer.

1. Extract the ZIP file.
2. Open the extracted `SAMS-First-Version` folder.
3. Open a terminal in that folder.
4. Run:

   ```bash
   npm install
   npm run dev
   ```

5. Open the local URL shown by Vite, usually `http://localhost:5173`.
6. Choose the teacher demo or student preview.

You may also use `Start-SAMS-Windows.bat` after installing dependencies. Demo changes are stored in that browser's local storage. The reset control restores the fictional sample data. Do not place real student information in demo mode.

To create a static production bundle after dependency installation:

```bash
npm run build
npm run preview
```

The built files are placed in `dist/`.

## Current assessment and dashboard scope (v0.5.0)

Only these assessment categories are active:

- Written Works: maximum 5 entries per class group and term.
- Summative Exam 1: maximum 1 entry per class group and term.
- Summative Exam 2: maximum 1 entry per class group and term.
- Term Exam: maximum 1 entry per class group and term.
- Performance Tasks: maximum 3 entries per class group and term.

Students see approved numerical scores for Written Works, Summative Exam 1, Summative Exam 2, and Term Exam. Performance Tasks show status only (Submitted, Not Submitted, Late, or Pending); their numerical marks stay teacher-side. Notes monitoring and all other assessment categories are excluded from the active menus and student projection. Attendance Monitoring, Student Management, Classes & Sections, Excel Import & Mapping, DepEd E-Class Record, Reports, and Settings remain separate modules.

Learning Materials is a separate teacher upload area. Apply `supabase/migrations/20261228_assessment_scope_and_learning_materials.sql` after backing up the existing database. It creates the materials metadata table and public resource bucket. Upload only teacher-approved learning resources, never private student records. Existing legacy assessment rows are retained by `NOT VALID` constraints but are not exposed by the updated interface or student projection.

The assessment limits are enforced in both the interface and database trigger. The limits are per class group and term. Existing over-limit legacy entries are retained for review; they are not automatically deleted.

## 3. Stage 2 — Configure Supabase authentication and database

The included schema supports many teachers' class groups across school years, grade levels, sections, and subjects. It does not require one fixed section or one fixed grade.

### Fresh Supabase project

1. Create a Supabase project.
2. Open **SQL Editor**.
3. Run the complete `supabase/schema.sql` script.
4. Apply `supabase/migrations/20261228_assessment_scope_and_learning_materials.sql` after the base schema and the existing Stage 2–3 migration are present. This adds Learning Materials storage and enforces the new assessment categories/limits.
5. Continue with teacher account setup below.
6. Create your teacher account in Supabase Authentication.
7. Copy the teacher account's Auth UUID.
8. Run the profile insert/upsert example at the bottom of `supabase/schema.sql`, replacing `AUTH-USER-UUID-HERE` with your UUID and setting your display name.
9. Copy `.env.example` to `.env` and add your Supabase URL and public anon/publishable key:

   ```env
   VITE_SUPABASE_URL=https://YOUR-PROJECT.supabase.co
   VITE_SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_OR_PUBLISHABLE_KEY
   ```

10. Restart the dev server after changing `.env`.

### Existing Stage 1 database

If you already applied the earlier SAMS Stage 1 schema, apply these migrations in order:

1. `supabase/migrations/20261214_stage2_stage3.sql` (only if it has not already been applied).
2. `supabase/migrations/20261228_assessment_scope_and_learning_materials.sql`.

Do not re-run the fresh-install script over a database containing actual records without first backing up and reviewing it. The 20261228 migration retains legacy assessment rows; it does not delete them.

### Student accounts

The `supabase/functions/create-student/index.ts` Edge Function is provided for teacher-authorized student account creation, linking, reset, and deletion. To deploy it, install the Supabase CLI and run:

```bash
npx supabase login
npx supabase link --project-ref YOUR_PROJECT_REF
npx supabase functions deploy create-student
```

Never put the Supabase service-role key in a `VITE_` variable, browser code, or a public repository. Only the server-side Edge Function may use it.

### Required security tests before real learner use

Use fictional accounts first. Verify that:

- A student can read only their own sanitized `student_public_records`.
- A student cannot query `assessment_scores`, `assessment_items`, `attendance`, `rubric_reviews`, `workbook_mappings`, or teacher import logs.
- A student cannot publish or approve records.
- A teacher cannot read records owned by another teacher.
- A student cannot access another student's records by changing an ID or API request.
- A record re-imported or edited after publication is no longer visible until re-approved and re-published.

The included SQL policies and triggers are implementation components, not evidence that a live deployment has passed penetration or privacy testing.

## 4. Stage 3 — Import the supplied Excel templates

The app includes a workbook adapter in `src/workbook-profiles.js`. It reads `.xlsx` and `.xlsm` files in the browser using ExcelJS. It does not edit or overwrite the original workbook.

### Recognized sample workbook structures

**Grade 9 Attendance & Class Record — Term 2**

- Class record worksheets for the supplied Grade 9 sections.
- Monthly attendance worksheets for September–October and November–December.
- Two sections are stacked in each monthly attendance worksheet.
- Male and female rosters are separate blocks.
- The selected section must be set before importing a stacked attendance worksheet.

**Grade 11 Attendance & Class Record — Term 2**

- One Term 2 class-record worksheet with male and female roster blocks.
- September–October and November–December attendance worksheets.
- Attendance date labels share a row with the male roster header.
- The Grade 11 section name must be entered in the class context because the sample file does not identify it in the same way as the Grade 9 workbook.

### How to import

1. Configure Supabase and sign in with the teacher account. Real workbook imports are disabled in demo mode.
2. Open **Classes & Sections** and create or select the correct class group (school year, grade, section, and subject).
3. Open **Excel Synchronization / Import** and choose the source workbook.
4. Select the detected worksheet and fill in the school year, grade, section, subject, and term.
5. Import the roster first. This creates or matches learner records and enrollments in that class group.
6. For attendance, review every source code and explicitly map it to Present, Absent, Late, or Excused. Then import attendance.
7. For assessment scores, review detected assessment headings and maximum scores. Imported values remain teacher-only, unapproved, and unpublished until checked and approved.
8. Review the import history and skipped/invalid counts before continuing.

### Identity caution: the supplied workbook has no unique learner number

The two supplied sample formats do not provide a confirmed unique LRN/student number field for safe identity matching. For the first template import, SAMS generates a provisional internal key using the selected school year, grade, section, gender, and a hash of the learner name. This key is **not an LRN**, is not a verified lifelong student identifier, and should not be treated as proof of identity across sections or school years. If two learners in the same context have the same name and gender, the importer stops rather than merging them. A teacher-approved unique identifier and a later identity reconciliation step are required for reliable cross-year student accounts and parent access.

### Attendance code caution

The sample attendance sheets contain source codes such as `1`, `2`, and `E`/`e`. Their meaning is not inferred by the application. Map each code only after checking the school's attendance legend or your own verified recording convention. Unmapped codes stop the import; no assumption is made that `1` means Present or `E` means Excused.

### Assessment category caution

Only unambiguous headings are classified automatically. For example, a distinct `EXAM` / `TERM EXAM` heading can be identified as an examination. Mixed headings such as `ASSIGNMENTS & ACTIVITIES`, `QUIZZES & ACTIVITIES`, or `ORAL RECITATION & NOTES` are left unclassified for teacher review. Columns without a reliable maximum score or with invalid values are not imported as valid scores. The importer does not silently route uncertain columns into ECR categories.

### Provisional internal identifiers

No actual learner names or LRNs are included in the fictional demo records. The supplied source workbooks are treated as structural templates, but the imported roster values are actual personal data. Use the workbook import only after your school's authorization and privacy procedures are in place. Do not share generated temporary passwords in class group chats.

## 5. Stage 2/3 database objects

The schema adds the following to the original SAMS tables:

- `class_groups`: school year, grade level, section, subject, term structure, teacher owner.
- `student_enrollments`: learner membership in one or more subject/class groups.
- `workbook_mappings`: remembered worksheet context and mapping metadata.
- `workbook_import_runs`: imported/skipped counts and validation summaries.
- `class_group_id`, `school_year`, source profile, and row-structure metadata on related records.
- Database checks for score maximums, teacher ownership, class enrollment, attendance ownership, and publication safety.
- A trigger that removes the student's published snapshot when a previously approved score or submission status changes or approval is withdrawn.

The student-facing table deliberately contains no attendance, participation, quizzes, assignments, class activities, ECR computations, raw Performance Task scores, or raw Notes scores.

## 6. Rubric scoring

The rubric assistant provides editable descriptors and suggested scores for:

- Notes: Completeness (40), Accuracy (30), Organization (20), Timeliness (10).
- Performance Tasks: an editable rubric starter.
- Classroom Participation: observable evidence of engagement, relevance, collaboration, and understanding.

A suggested score is not an approved score. Teacher review is required before inclusion in the teacher's grading/ECR workflow. Quietness or talkativeness alone must not determine participation marks.

## 7. DepEd E-Class Record status

The ECR component weights previously provided in the SAMS requirements—20% Written/Oral Works, 50% Performance Tasks, and 30% Examinations—are stored as unverified reference information only. The two uploaded files are Attendance & Class Record samples, not the actual ECR workbooks. The Grade 9 sample class record contains no formulas; the Grade 11 sample class record contains two formulas in a class-record summary area, but these are not evidence of the official ECR grading/transmutation logic.

Before official grade calculation or write-back is enabled, the applicable ECR workbook for each curriculum/grade band must be downloaded and inspected. Validate category weights, term structure, raw-score ranges, transmutation, grade rounding, and blank/missing-score behavior against the applicable DepEd template and policy. Until then, SAMS must not calculate, publish, or export official final grades.

## 8. OneDrive synchronization and hosting

OneDrive/Microsoft Graph sync is not active in this release. It requires Microsoft sign-in, app registration/consent, file/folder authorization, token handling, conflict resolution, and an online database deployment. Do not interpret the local Excel import as automatic synchronization. The source workbook remains unchanged.

To let students access the site while your laptop is turned off, deploy the static web app and Supabase backend to hosted services under accounts you control. Free-tier limits, storage, bandwidth, inactivity, and service terms can change. Complete account, privacy, backup, and security setup before distributing student logins.

## 9. Tests and development checks

Run the included tests with:

```bash
npm test
```

The test suite covers student privacy projection, status-only student records for Notes and Performance Tasks, pending versus missing status, rubric totals, attendance codes, school-year date handling, Grade 9 and Grade 11 roster/attendance structures, stacked Grade 9 section blocks, provisional learner keys, and score-range validation.

Then check the browser build with:

```bash
npm install
npm run build
```

A successful unit-test run does not validate Supabase RLS on a live project, the actual ECR formulas, OneDrive synchronization, or legal/privacy compliance. Those require separate configured integration tests.

## ECR Template Library — added in this package

Open **Records & Tools → DepEd E-Class Record** while signed in as a teacher. The page includes **Upload New ECR Template**.

The upload form accepts `.xlsx` and `.xlsm` workbooks and asks for grade level, subject, curriculum, school year, and term. SAMS scans worksheet names, used-cell counts, and formula-cell counts, then adds the template to the local ECR library for teacher review. The original workbook file is stored in this browser's IndexedDB; its listing metadata is stored in browser local storage.

**Current limitation:** this first implementation stores uploaded ECR files in the current browser only. It does not yet synchronize the template file to Supabase Storage or share it across devices/accounts. The scan is structural only; it does not validate official DepEd status, grading weights, formulas, transmutation, or transfer class-record scores into the ECR. No official grade computation or ECR export is enabled. Do not use an uploaded workbook for official grading until its formulas and applicability have been checked.

The supplied Grade 9 and Grade 11 attendance/class-record samples are included under `samples/` for workbook-adapter testing. They are not official ECR templates.



## Part 3 — Class Record Scanner update

This update extends the existing workbook-aware scanner. It recognizes both “Summative Exam 1/2” and “Summative Test #1/#2” headings, checks detected assessment columns against the approved category limits, displays over-limit and unclassified-column warnings, and stops the class-record score import if a recognized category exceeds its cap. It does not silently discard extra columns. The import remains teacher-only and unpublished.

**Known limitation:** the current screen reports over-limit and unclassified headings but does not yet provide a complete interactive remapping/reordering workflow to resolve every ambiguous column in the browser. Those cases require manual workbook adjustment or a later scanner UI update. This package is not yet verified against a live Supabase deployment.

## Part 4 — Student and Parent Dashboards (v0.6.0)

Part 4 extends the Part 3 project with:
- Parent role routing and a parent dashboard for one or more linked learners.
- Parent dashboard reads only the sanitized `student_public_records` projection and attendance rows permitted by Row Level Security (RLS).
- Student dashboard attendance display, in addition to approved score/status cards and learning materials.
- Performance Task rows show submission status only; the public projection never returns numeric task scores.

### Database migration and account setup
1. Back up the existing Supabase project and test this migration on a staging project first.
2. Apply `supabase/migrations/20261229_part4_parent_student_dashboards.sql` after the Part 1–3 schema and migrations.
3. Parent Auth accounts and matching `profiles` rows must be created by a trusted administrator/server-side process. Do not put a Supabase service-role key in the browser.
4. A teacher/admin must create an active row in `parent_student_links` for each authorized parent/learner pair, using the teacher's own `teacher_id`, the parent's Auth/profile UUID, and the learner UUID. The migration's RLS policy enforces teacher ownership and the parent role.

This release does not yet include a teacher-facing parent-account creation/linking form or a secure Edge Function for parent account provisioning. It also does not verify the migration against a live Supabase project. Do not use real learner data until the migration, Auth provisioning, RLS policies, and account-link workflow have been reviewed and tested by the school/system administrator.

## Part 5 – Learning Materials and ECR Library

Part 5 adds/extends the teacher Learning Materials page and ECR Template Library.

- Teachers can upload supported learning materials to the Supabase `learning-materials` bucket and associate them with a class or all classes.
- Student and parent views show shared materials with view/download links. The Part 5 migration adds parent read access only when the parent has an active link to a learner taught by the material owner; class-specific materials additionally require an active enrollment in that class.
- Teachers can upload `.xlsx` and `.xlsm` ECR workbooks. SAMS scans worksheet names, dimensions, non-empty cell count, formula count, and a limited sample of formula cell locations.
- ECR files are kept in browser IndexedDB and metadata in browser localStorage. Duplicate metadata is flagged. A teacher can mark metadata as reviewed, but this does **not** verify official DepEd status, formula correctness, transmutation, or computation accuracy.
- No ECR grading computation or official template is supplied or certified by this part.

Apply `supabase/migrations/20261229_part5_learning_materials_ecr.sql` only after Parts 1–4 migrations, on a test Supabase project first. The existing Part 2/3 migration must already have created the `learning_materials` table and Storage bucket. Live RLS, file upload, and cross-account behavior still require testing with real role accounts. Parent account creation and teacher-facing parent linking remain for Part 6.

Run checks with `npm test`. A production build requires dependencies installed (`npm install`) and `npm run build`.

## Part 6 — Database, Security and Final Testing (v0.8.0)

Part 6 consolidates the project from Parts 1–5 and adds `PART-6-DEPLOYMENT-AND-SECURITY.md`, the `manage-parent` Edge Function, and `20261229_part6_security_hardening.sql`. The security migration introduces narrowly scoped security-definer helpers for teacher ownership and active parent links, then reapplies parent read policies to sanitized records, attendance, and shared learning materials.

**Migration order:** base `supabase/schema.sql` (only for a new empty test project), `20261214_stage2_stage3.sql`, `20261228_assessment_scope_and_learning_materials.sql`, `20261229_part4_parent_student_dashboards.sql`, `20261229_part5_learning_materials_ecr.sql`, then `20261229_part6_security_hardening.sql`. For an existing database, do not rerun the base schema or apply this sequence without first inspecting current migration state and taking a backup. Test in a separate Supabase project first.

Deploy the parent function with `npx supabase functions deploy manage-parent` after setting the server-side secrets and exact `APP_ORIGIN`. The function is teacher-authenticated and creates a new parent account plus one learner link. The teacher-facing parent-management form is not yet implemented; this function alone is not a complete account-management workflow. Never expose the service-role key in browser code.

Part 6 is a security/deployment handoff, not production certification. Live RLS, migration, Auth, storage, browser, and account-isolation tests have not been performed against the user's Supabase project. Follow `PART-6-DEPLOYMENT-AND-SECURITY.md` before any real learner data is loaded.
