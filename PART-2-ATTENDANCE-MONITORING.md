# SAMS Part 2 — Attendance Monitoring

This package extends the Part 1 / v0.3.0 project. It is a development-stage update, not a production deployment.

## Attendance workflow

1. Open **Excel Import & Mapping** and select the attendance workbook.
2. Choose the attendance worksheet and the appropriate class/section context.
3. Review the detected attendance dates and learner roster.
4. Explicitly map every source code to Present, Absent, Late, or Excused. Unknown codes stop the import; SAMS does not infer meanings.
5. Import is matched against the teacher's existing learner records. Learners that cannot be matched are skipped and reported; import the roster first if needed.
6. Before writing, SAMS displays a confirmation summary of new, changed, unchanged, unmatched, invalid-date, and blank-cell counts.
7. On confirmation, only new and changed student/date records are upserted. Unchanged entries are not rewritten. Existing records not represented in the new workbook are retained; blank cells are ignored.

## Safeguards

- Attendance and Class Record imports remain separate workflows and mapping types.
- Source codes are never guessed.
- Multi-section worksheets require the correct section context.
- New/changed records are counted separately and the import run is logged with the teacher's confirmation and changed-status details.
- The database uniqueness key is currently `student_id, attendance_date`; if a school requires the same learner to have separate attendance records for different class groups on one date, the database design must be revised before production.
- The confirmation dialog is a review checkpoint, not a full row-by-row approval grid. A detailed editable review table remains a future improvement.

## Validation performed

- `node --test`: 16 tests passed.
- Build was not run in this environment because project dependencies are not installed here. On a computer with Node.js 20+, run `npm install`, then `npm run build`.
- Live Supabase import was not tested. Configure the correct Supabase URL and publishable key in `.env` and test using a teacher account and backup data before real use.

## Important limitations

- The supplied Grade 9 and Grade 11 sample workbook layouts are covered by the existing workbook profile detector. A substantially different layout may require a new profile or mapping adjustment.
- Matching currently uses SAMS-generated learner keys derived from name, gender, and class context because the sample attendance sheets do not provide a reliable LRN/student-number field. Resolve duplicate or changed names carefully; do not assume name-only matching is universally safe.
- This release does not make the system production-ready, and does not alter or apply any Supabase migration automatically.
