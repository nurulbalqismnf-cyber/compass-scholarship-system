from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DEFAULT_WEIGHTS = {
    "academic": 0.25,
    "skills": 0.25,
    "extracurricular": 0.25,
    "experience": 0.25,
}


def passes_hard_filters(student, scholarship):
    """Mandatory rules. Fail any one and the scholarship is excluded."""
    min_cgpa = scholarship.get("min_cgpa")
    if min_cgpa is not None and student.get("cgpa", 0) < min_cgpa:
        return False

    max_income = scholarship.get("max_household_income")
    if max_income is not None and student.get("household_income", 0) > max_income:
        return False

    allowed = scholarship.get("allowed_courses")
    if allowed and student.get("course") not in allowed:
        return False

    return True


def _similarity(a, b):
    """TF-IDF + cosine similarity between two texts, 0.0 to 1.0."""
    if not a.strip() or not b.strip():
        return 0.0
    vec = TfidfVectorizer(stop_words="english")
    try:
        m = vec.fit_transform([a, b])
    except ValueError:
        return 0.0
    return float(cosine_similarity(m[0], m[1])[0][0])


def score_scholarship(student, scholarship):
    weights = scholarship.get("weights") or DEFAULT_WEIGHTS
    total_w = sum(weights.values()) or 1
    breakdown = {}
    for c, w in weights.items():
        s_text = student.get(f"{c}_text", "")
        sch_text = scholarship.get(f"{c}_text", "") or scholarship.get("description", "")
        breakdown[c] = _similarity(s_text, sch_text)
    final = sum(breakdown[c] * weights[c] for c in weights) / total_w
    return {
        "scholarship_id": scholarship["id"],
        "match_percentage": round(final * 100, 1),
        "breakdown": {c: round(v * 100, 1) for c, v in breakdown.items()},
    }


def recommend_for_student(student, scholarships):
    results = [
        score_scholarship(student, s)
        for s in scholarships
        if passes_hard_filters(student, s)
    ]
    results.sort(key=lambda r: r["match_percentage"], reverse=True)
    for rank, r in enumerate(results, start=1):
        r["ranked_position"] = rank
    return results