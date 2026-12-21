from datetime import date
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

DEFAULT_WEIGHTS = {
    "academic": 0.25,
    "skills": 0.25,
    "extracurricular": 0.25,
    "experience": 0.25,
}


def passes_hard_filters(student, scholarship, today=None):
    """Mandatory rules. Fail any one and the scholarship is excluded."""
    deadline = scholarship.get("deadline")
    if deadline is not None:
        if isinstance(deadline, str):
            deadline = date.fromisoformat(deadline)
        if deadline < (today or date.today()):
            return False

    min_cgpa = scholarship.get("min_cgpa")
    cgpa = student.get("cgpa")
    if min_cgpa is not None and (cgpa is None or cgpa < min_cgpa):
        return False

    max_income = scholarship.get("max_household_income")
    income = student.get("household_income")
    if max_income is not None and (income is None or income > max_income):
        return False

    allowed = scholarship.get("allowed_courses")
    if allowed and student.get("course") not in allowed:
        return False

    return True


def _fit_corpus_vectorizer(student, scholarships):
    """Fit one TF-IDF vectorizer across all eligible scholarships and the student profile."""
    corpus = []
    seen_categories = set(DEFAULT_WEIGHTS)
    for s in scholarships:
        seen_categories.update((s.get("weights") or DEFAULT_WEIGHTS).keys())

    for c in seen_categories:
        s_text = (student.get(f"{c}_text") or "").strip()
        if s_text:
            corpus.append(s_text)

    for s in scholarships:
        desc = (s.get("description") or "").strip()
        if desc:
            corpus.append(desc)
        for c in seen_categories:
            c_text = (s.get(f"{c}_text") or "").strip()
            if c_text:
                corpus.append(c_text)

    if not corpus:
        return None

    vec = TfidfVectorizer(stop_words="english")
    try:
        vec.fit(corpus)
        return vec
    except ValueError:
        return None


def _similarity_with_keywords(a, b, vectorizer=None):
    """Return (cosine_similarity, {term: contribution}) between two texts."""
    a = (a or "").strip()
    b = (b or "").strip()
    if not a or not b:
        return 0.0, {}

    vec = vectorizer
    if vec is not None:
        m = vec.transform([a, b])
    else:
        vec = TfidfVectorizer(stop_words="english")
        try:
            m = vec.fit_transform([a, b])
        except ValueError:
            return 0.0, {}

    sim = float(cosine_similarity(m[0], m[1])[0][0])
    contrib = m[0].multiply(m[1])
    feature_names = vec.get_feature_names_out()
    keywords = {
        str(feature_names[idx]): float(val)
        for idx, val in zip(contrib.indices, contrib.data)
        if val > 0
    }
    return sim, keywords


def _similarity(a, b, vectorizer=None):
    """TF-IDF + cosine similarity between two texts, 0.0 to 1.0."""
    sim, _ = _similarity_with_keywords(a, b, vectorizer=vectorizer)
    return sim


def score_scholarship(student, scholarship, vectorizer=None, max_keywords=8):
    weights = scholarship.get("weights") or DEFAULT_WEIGHTS
    total_w = sum(weights.values()) or 1
    breakdown = {}
    term_scores = {}

    for c, w in weights.items():
        s_text = student.get(f"{c}_text", "")
        sch_text = scholarship.get(f"{c}_text", "") or scholarship.get("description", "")
        sim, kw = _similarity_with_keywords(s_text, sch_text, vectorizer=vectorizer)
        breakdown[c] = sim
        if w > 0:
            factor = w / total_w
            for term, val in kw.items():
                term_scores[term] = term_scores.get(term, 0.0) + val * factor

    final = sum(breakdown[c] * weights[c] for c in weights) / total_w
    matched_keywords = [
        term for term, _ in sorted(
            term_scores.items(), key=lambda item: item[1], reverse=True
        )[:max_keywords]
    ]
    return {
        "scholarship_id": scholarship["id"],
        "match_percentage": round(final * 100, 1),
        "breakdown": {c: round(v * 100, 1) for c, v in breakdown.items()},
        "matched_keywords": matched_keywords,
    }

def recommend_for_student(student, scholarships, today=None):
    eligible = [
        s for s in scholarships
        if passes_hard_filters(student, s, today=today)
    ]
    if not eligible:
        return []

    vectorizer = _fit_corpus_vectorizer(student, eligible)
    results = [
        score_scholarship(student, s, vectorizer=vectorizer)
        for s in eligible
    ]
    results.sort(key=lambda r: r["match_percentage"], reverse=True)
    for rank, r in enumerate(results, start=1):
        r["ranked_position"] = rank
    return results