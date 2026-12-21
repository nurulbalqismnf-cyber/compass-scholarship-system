COMPASS Student Profile - Responsive Update

Replace only:
  frontend/lib/student_profile_page.dart

Changes:
- Responsive dashboard: two cards per row when the available content width is at least 720px; one full-width card on narrower screens.
- Card widths account for the 20px page padding, fixing the wrap/empty-space issue visible in the screenshot.
- Personal Information now includes:
  * Full name exactly as stated on IC
  * Gender (dropdown)
  * Nationality
  * Home address
  * Marital status (dropdown)
  * Optional email and phone contact details
- Profile completion and Personal Information status update from these fields.
- Avatar initials update from the student's name.
- Existing course dropdown, academic fields, income category preview, skills/experience and document centre remain.

Keep shell.dart, main.dart, pubspec.yaml and all teammate modules unchanged.

Run from the frontend directory:
  flutter run -d chrome

Frontend-only: edits and document selections remain in app memory. They are not yet saved to FastAPI/MySQL.
