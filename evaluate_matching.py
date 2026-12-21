"""Compare Adaptive Weighted Matching vs. Equal-Weight Baseline.

Run from the repo root:
    python evaluate_matching.py
"""

from datetime import date

from matching import DEFAULT_WEIGHTS, recommend_for_student

TODAY = date(2026, 12, 22)

SCHOLARSHIPS = [
    {
        "id": 1,
        "title": "TechFuture Skills Award",
        "deadline": date(2027, 3, 1),
        "min_cgpa": 3.50,
        "max_household_income": 5000,
        "description": (
            "Computer science and technology students with strong programming skills "
            "Software projects machine learning Python experience"
        ),
        "weights": {"academic": 0.20, "skills": 0.50, "extracurricular": 0.10, "experience": 0.20},
    },
    {
        "id": 2,
        "title": "Bright Minds Leadership Grant",
        "deadline": date(2027, 3, 15),
        "min_cgpa": 3.00,
        "max_household_income": 6000,
        "description": (
            "Students with leadership potential and community involvement "
            "Led clubs organised events volunteer experience"
        ),
        "weights": {"academic": 0.10, "skills": 0.10, "extracurricular": 0.60, "experience": 0.20},
    },
    {
        "id": 3,
        "title": "Academic Excellence Bursary",
        "deadline": date(2027, 4, 1),
        "min_cgpa": 3.80,
        "max_household_income": None,
        "description": (
            "Open to all students with excellent academic results "
            "Outstanding academic achievement dean list research"
        ),
        "weights": {"academic": 0.70, "skills": 0.10, "extracurricular": 0.10, "experience": 0.10},
    },
]

STUDENTS = [
    {
        "name": "Fara Aulia (Tech-focused)",
        "expected_top": 1,
        "profile": {
            "id": 1,
            "cgpa": 3.70,
            "household_income": 3000,
            "academic_text": "Dean list strong in algorithm and data structures",
            "skills_text": "Python machine learning Flutter software projects",
            "extracurricular_text": "Member of university coding club",
            "experience_text": "Software intern building mobile apps",
        },
    },
    {
        "name": "Adam Hakim (Leadership-focused)",
        "expected_top": 2,
        "profile": {
            "id": 2,
            "cgpa": 3.60,
            "household_income": 4000,
            "academic_text": "Good results in management and economics",
            "skills_text": "Public speaking communication Python basics",
            "extracurricular_text": "Led student clubs organised charity events volunteer community leader",
            "experience_text": "Event coordinator volunteer experience",
        },
    },
    {
        "name": "Ilviana Insyirah (Academic-focused)",
        "expected_top": 3,
        "profile": {
            "id": 3,
            "cgpa": 3.92,
            "household_income": 3500,
            "academic_text": "Outstanding academic achievement dean list excellent results research",
            "skills_text": "Python SQL technical writing",
            "extracurricular_text": "Volunteer tutor in coding club",
            "experience_text": "Research assistant data analysis",
        },
    },
]

TITLES = {s["id"]: s["title"] for s in SCHOLARSHIPS}


def run_mode(student, scholarships):
    return {
        r["scholarship_id"]: r
        for r in recommend_for_student(student, scholarships, today=TODAY)
    }


def main():
    equal_scholarships = [
        {**s, "weights": DEFAULT_WEIGHTS.copy()} for s in SCHOLARSHIPS
    ]

    equal_top1 = 0
    adaptive_top1 = 0

    print("Compass AI Matchmaking Evaluation: Equal Weights vs. Adaptive Weights")
    print("=" * 72)

    for case in STUDENTS:
        eq = run_mode(case["profile"], equal_scholarships)
        ad = run_mode(case["profile"], SCHOLARSHIPS)

        eq_best = min(eq.values(), key=lambda r: r["ranked_position"])["scholarship_id"]
        ad_best = min(ad.values(), key=lambda r: r["ranked_position"])["scholarship_id"]
        if eq_best == case["expected_top"]:
            equal_top1 += 1
        if ad_best == case["expected_top"]:
            adaptive_top1 += 1

        print(f"\nStudent: {case['name']} (Expected #1: {TITLES[case['expected_top']]})")
        print(f"{'Scholarship':<32} | {'Equal (%)':>10} | {'Eq Rank':>7} | {'Adaptive (%)':>12} | {'Ad Rank':>7}")
        print("-" * 78)
        for sch in SCHOLARSHIPS:
            sid = sch["id"]
            if sid not in ad:
                print(f"{sch['title']:<32} | {'FILTERED':>10} | {'-':>7} | {'FILTERED':>12} | {'-':>7}")
                continue
            print(
                f"{sch['title']:<32} | "
                f"{eq[sid]['match_percentage']:>9.1f}% | #{eq[sid]['ranked_position']:>6} | "
                f"{ad[sid]['match_percentage']:>11.1f}% | #{ad[sid]['ranked_position']:>6}"
            )

    total = len(STUDENTS)
    print("\n" + "=" * 72)
    print(f"Top-1 Accuracy (Equal Weights Baseline):  {equal_top1}/{total} ({equal_top1 * 100 / total:.1f}%)")
    print(f"Top-1 Accuracy (Adaptive Weighted Model): {adaptive_top1}/{total} ({adaptive_top1 * 100 / total:.1f}%)")


if __name__ == "__main__":
    main()