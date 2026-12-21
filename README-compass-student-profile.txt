COMPASS Student Profile - Simplified, Matchmaking-Aligned Frontend

REPLACE ONLY:
  frontend/lib/student_profile_page.dart

Keep shell.dart, main.dart, pubspec.yaml, and other teammate modules unchanged.

This page defines StudentProfilePage. Your existing shell should import it and
show it in the Profile tab. If the shell already does that, no shell change is needed.

FEATURES
- Five simple dashboard cards: Personal, Academic, Financial, Skills & Experience,
  Supporting Documents.
- Course/programme dropdown with a starter alphabetical list and "Other / Not listed".
- CGPA validation (0.00 to 4.00).
- Household category auto-calculated from monthly household income using DOSM 2024
  national thresholds: B40 < RM5,860; M40 RM5,860-RM12,679; T20 >= RM12,680.
- Document picker uses the current FilePicker.pickFile() API (file_picker 12+ / 13+).
- Document selection is local only. Backend upload and permanent storage are not implemented.

HOW TO EDIT THE FRONTEND
1. Change the list of programmes:
   Find: static final List<String> courseOptions
   Add/remove programme names there. The list is sorted alphabetically using ..sort().

2. Change the household thresholds:
   Find: b40UpperLimit and m40UpperLimit near the top of _StudentProfilePageState.
   Update both values if your project later adopts a different official threshold.
   Keep the threshold source/date documented.

3. Change profile fields:
   Find the _editSection calls in StudentProfilePage.build().
   Add/remove _ProfileField(...) entries to change what students can enter.

4. Change dashboard colours:
   Find the colour constants near the top: navy, primary, teal, muted, pageBackground.

MATCHMAKING DATABASE MAPPING
- studentName -> STUDENT.student_name
- course + academicRecord -> currently need to be combined into STUDENT.academic_record,
  OR (recommended) ask the database teammate to add a separate course/programme column.
- cgpa -> STUDENT.cgpa
- householdIncome -> STUDENT.household_income
- financialInformation -> STUDENT.financial_information (automatically set to B40/M40/T20)
- skills -> STUDENT.skills
- extracurricular -> STUDENT.extracurricular
- experience -> STUDENT.experience

Important:
The database INSERT supplied by your teammate has no separate course column.
For accurate course-based matching, adding a `course` or `programme` column is better
than hiding the course name inside a free-text academic_record field.

The B40/M40/T20 result is an indicative national income group, not proof of scholarship
eligibility. Scholarship providers can use their own thresholds and criteria.
The UI uses Student ID 1 / Fara Aulia as the demo identity, but leaves missing data blank
instead of inventing a CGPA or household income.
