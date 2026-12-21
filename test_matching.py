import unittest
from datetime import date

from matching import (
    DEFAULT_WEIGHTS,
    _fit_corpus_vectorizer,
    _similarity,
    passes_hard_filters,
    recommend_for_student,
    score_scholarship,
)

TODAY = date(2026, 12, 22)


def make_student(**overrides):
    base = {
        "id": 1,
        "cgpa": 3.70,
        "household_income": 3000,
        "academic_text": "Dean list strong algorithm data structures",
        "skills_text": "Python machine learning Flutter",
        "extracurricular_text": "Led university coding club organised hackathon",
        "experience_text": "Software intern building mobile apps",
    }
    base.update(overrides)
    return base


def make_scholarship(**overrides):
    base = {
        "id": 1,
        "deadline": None,
        "min_cgpa": 3.50,
        "max_household_income": 5000,
        "description": (
            "Computer science technology students strong programming skills "
            "software projects machine learning Python experience"
        ),
        "weights": {
            "academic": 0.20,
            "skills": 0.50,
            "extracurricular": 0.10,
            "experience": 0.20,
        },
    }
    base.update(overrides)
    return base


class TestHardFilters(unittest.TestCase):
    def test_passes_when_all_rules_met(self):
        self.assertTrue(passes_hard_filters(make_student(), make_scholarship(), today=TODAY))

    def test_cgpa_exact_boundary_passes(self):
        s = make_student(cgpa=3.50)
        sch = make_scholarship(min_cgpa=3.50)
        self.assertTrue(passes_hard_filters(s, sch, today=TODAY))

    def test_cgpa_below_minimum_fails(self):
        s = make_student(cgpa=3.49)
        sch = make_scholarship(min_cgpa=3.50)
        self.assertFalse(passes_hard_filters(s, sch, today=TODAY))

    def test_missing_cgpa_fails_when_required(self):
        s = make_student(cgpa=None)
        sch = make_scholarship(min_cgpa=3.50)
        self.assertFalse(passes_hard_filters(s, sch, today=TODAY))

    def test_missing_cgpa_passes_when_not_required(self):
        s = make_student(cgpa=None)
        sch = make_scholarship(min_cgpa=None)
        self.assertTrue(passes_hard_filters(s, sch, today=TODAY))

    def test_income_exact_boundary_passes(self):
        s = make_student(household_income=5000)
        sch = make_scholarship(max_household_income=5000)
        self.assertTrue(passes_hard_filters(s, sch, today=TODAY))

    def test_income_above_maximum_fails(self):
        s = make_student(household_income=5001)
        sch = make_scholarship(max_household_income=5000)
        self.assertFalse(passes_hard_filters(s, sch, today=TODAY))

    def test_missing_income_fails_when_required(self):
        s = make_student(household_income=None)
        sch = make_scholarship(max_household_income=5000)
        self.assertFalse(passes_hard_filters(s, sch, today=TODAY))

    def test_expired_deadline_date_fails(self):
        sch = make_scholarship(deadline=date(2026, 12, 21))
        self.assertFalse(passes_hard_filters(make_student(), sch, today=TODAY))

    def test_expired_deadline_string_fails(self):
        sch = make_scholarship(deadline="2026-12-21")
        self.assertFalse(passes_hard_filters(make_student(), sch, today=TODAY))

    def test_deadline_today_passes(self):
        sch = make_scholarship(deadline=date(2026, 12, 22))
        self.assertTrue(passes_hard_filters(make_student(), sch, today=TODAY))

    def test_allowed_courses_filter(self):
        sch = make_scholarship(allowed_courses=["Computer Science", "Data Science"])
        self.assertTrue(passes_hard_filters(make_student(course="Computer Science"), sch, today=TODAY))
        self.assertFalse(passes_hard_filters(make_student(course="Accounting"), sch, today=TODAY))


class TestSimilarityAndScoring(unittest.TestCase):
    def test_empty_text_returns_zero(self):
        self.assertEqual(_similarity("", "Python machine learning"), 0.0)
        self.assertEqual(_similarity("Python machine learning", "   "), 0.0)

    def test_stopwords_only_returns_zero(self):
        self.assertEqual(_similarity("the and of in", "to for a an"), 0.0)

    def test_identical_text_returns_one(self):
        score = _similarity("Python machine learning", "Python machine learning")
        self.assertAlmostEqual(score, 1.0, places=5)

    def test_zero_weight_is_respected(self):
        student = make_student(
            academic_text="Python machine learning",
            skills_text="",
            extracurricular_text="",
            experience_text="",
        )
        sch = make_scholarship(
            description="Python machine learning",
            weights={"academic": 0.0, "skills": 1.0, "extracurricular": 0.0, "experience": 0.0},
        )
        result = score_scholarship(student, sch)
        self.assertEqual(result["match_percentage"], 0.0)
        self.assertAlmostEqual(result["breakdown"]["academic"], 100.0, places=1)

    def test_corpus_tfidf_weights_rare_keyword_higher(self):
        student = make_student(
            academic_text="",
            skills_text="flutter students",
            extracurricular_text="",
            experience_text="",
        )
        sch_rare = make_scholarship(id=1, description="flutter mobile app")
        sch_common = make_scholarship(id=2, description="students general award")
        sch_common2 = make_scholarship(id=3, description="students leadership award")
        vec = _fit_corpus_vectorizer(student, [sch_rare, sch_common, sch_common2])
        rare_sim = _similarity("flutter students", sch_rare["description"], vectorizer=vec)
        common_sim = _similarity("flutter students", sch_common["description"], vectorizer=vec)
        self.assertGreater(rare_sim, common_sim)


class TestRecommendations(unittest.TestCase):
    def test_returns_empty_when_no_eligible_scholarships(self):
        student = make_student(cgpa=2.0)
        sch = make_scholarship(min_cgpa=3.5)
        self.assertEqual(recommend_for_student(student, [sch], today=TODAY), [])

    def test_excludes_expired_and_ineligible_and_ranks_descending(self):
        student = make_student()
        tech = make_scholarship(id=1, deadline=date(2027, 1, 15))
        leadership = make_scholarship(
            id=2,
            deadline=date(2027, 2, 1),
            min_cgpa=3.00,
            max_household_income=6000,
            description="Students leadership potential community involvement led clubs organised events volunteer",
            weights={"academic": 0.10, "skills": 0.10, "extracurricular": 0.60, "experience": 0.20},
        )
        expired = make_scholarship(id=3, deadline=date(2026, 1, 1), min_cgpa=2.0)
        high_cgpa = make_scholarship(id=4, min_cgpa=3.95, max_household_income=None)

        results = recommend_for_student(student, [tech, leadership, expired, high_cgpa], today=TODAY)
        ids = [r["scholarship_id"] for r in results]

        self.assertEqual(len(results), 2)
        self.assertNotIn(3, ids)
        self.assertNotIn(4, ids)
        self.assertEqual([r["ranked_position"] for r in results], [1, 2])
        self.assertGreaterEqual(results[0]["match_percentage"], results[1]["match_percentage"])

    def test_all_empty_corpus_does_not_crash(self):
        student = make_student(
            academic_text="",
            skills_text="",
            extracurricular_text="",
            experience_text="",
        )
        sch = make_scholarship(description="the and of")
        results = recommend_for_student(student, [sch], today=TODAY)
        self.assertEqual(len(results), 1)
        self.assertEqual(results[0]["match_percentage"], 0.0)
        self.assertEqual(results[0]["ranked_position"], 1)

    def test_adaptive_weights_change_score_vs_equal_weights(self):
        student = make_student(
            academic_text="outstanding academic excellence dean list",
            skills_text="",
            extracurricular_text="led clubs community volunteer events",
            experience_text="",
        )
        sch_adaptive = make_scholarship(
            id=1,
            description="outstanding academic excellence dean list",
            weights={"academic": 0.70, "skills": 0.10, "extracurricular": 0.10, "experience": 0.10},
        )
        sch_equal = make_scholarship(
            id=2,
            description="outstanding academic excellence dean list",
            weights=DEFAULT_WEIGHTS,
        )
        adaptive_res = score_scholarship(student, sch_adaptive)
        equal_res = score_scholarship(student, sch_equal)
        self.assertGreater(adaptive_res["match_percentage"], equal_res["match_percentage"])


if __name__ == "__main__":
    unittest.main(verbosity=2)