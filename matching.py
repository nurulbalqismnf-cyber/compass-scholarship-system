from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DEFAULT_WEIGHTS = {
    "academic": 0.25,
    "skills": 0.25,
    "extracurricular": 0.25,
    "experience": 0.25,
}

def passes_hard_filters(student: dict, scholarship: dict) -> bool:
    """Mandatory rules . Fail any one and the scholarship is excluded."""
    min_cgpa = scholarship.get("min_cgpa", 0)
    if student.get("cgpa", 0) < min_cgpa:
        return False

    max_income = scholarship.get("max_household_income")
    if max_income is not None and student.get("household_income", 0) > max_income:
        return False

    allowed_couses = scholarship.get("allowed_courses")
    if allowed_couses is not None and student.get("course") not in allowed_couses:
        return False

    return True

def _similarity(student_text: str, scholarship_text: str) -> float:
    """TF-IDF + cosine similarity between two texts, returns a float between 0 and 1."""
    if not student_text.strip() or not scholarship_text.strip():
        return 0.0
    vectorizer = TfidfVectorizer(stop_words="english")
    try:
        matrix = vectorizer.fit_transform([student_text, scholarship_text])
    except ValueError:
        return 0.0
    return float(cosine_similarity(matrix[0], matrix[1])[0][0])

def score_scholarship(student: dict, scholarship: dict) -> dict:
    """Weighted score per category, combined into 0-100 match percentage."""
    weights = scholarship.get("weight", DEFAULT_WEIGHTS)
    total_weight = sum(weights.values()) or 1.0  # Avoid division by zero

    breakdown = {}
    for category, weight in weights.items():
        student_text = student.get(f"{category}_text", "")
        scholarship_text = scholarship.get(f"{category}_text", "") or scholarship.get(f"{category}_description", "")
        breakdown[category] = _similarity(student_text, scholarship_text)

    final = sum(breakdown[c] * weights[c] for c in weights) / total_weight
    return {
        "scholarship_id": scholarship["id"],
        "match_percentage": round(final*100,1),
        "breakdown": {c: round(v*100,1) for c, v in breakdown.items()},
    }

def recommend_for_student(student: dict, scholarships: list[dict]) -> list[dict]:
    """Student side: filter, score, rank."""
    results = [
        score_scholarship(student, scholarship)
        for scholarship in scholarships
        if passes_hard_filters(student, scholarship)
    ]
    results.sort(key=lambda r:["match_percentage"], reverse=True)
    for rank, r in enumerate(results, start=1):
        r["rank"] = rank
    return results

def rank_applicants(scholarship: dict, students: list[dict]) -> list[dict]:
    """Sponsor side: rank applications for one scholarship."""
    results = []
    for student in students:
        if not passes_hard_filters(student, scholarship):
            continue
        r = score_scholarship(student, scholarship)
        r["student_id"] = student["id"]
        results.append(r)
    results.sort(key=lambda r: r["match_percentage"], reverse= True)
    return results