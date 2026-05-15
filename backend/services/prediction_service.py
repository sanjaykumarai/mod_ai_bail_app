"""
Prediction Service — loads model, runs inference, generates explanation.
"""
import os
import sys
import logging
import numpy as np
import pandas as pd

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from utils.feature_engineering import (
    prepare_features, SEVERITY_SCORE_MAP, EVIDENCE_SCORE_MAP,
    CRIME_TYPE_GRAVITY,
)
from models.ml_model import ALL_FEATURES, NUMERIC_FEATURES, CATEGORICAL_FEATURES
from services.training_service import load_model

logger = logging.getLogger(__name__)

# Cache the model in memory after first load
_MODEL_CACHE = None


def _get_model():
    global _MODEL_CACHE
    if _MODEL_CACHE is None:
        _MODEL_CACHE = load_model()
    return _MODEL_CACHE


def invalidate_cache():
    global _MODEL_CACHE
    _MODEL_CACHE = None


def _get_feature_importances(pipeline) -> dict:
    """Extract per-original-feature importance from RF + OHE pipeline."""
    rf          = pipeline.named_steps["classifier"]
    preprocessor = pipeline.named_steps["preprocessor"]

    importances = rf.feature_importances_

    # Get output feature names from preprocessor
    try:
        num_names = NUMERIC_FEATURES
        cat_names = list(
            preprocessor.named_transformers_["cat"]
            .get_feature_names_out(CATEGORICAL_FEATURES)
        )
        all_names = num_names + cat_names
    except Exception:
        all_names = [f"f{i}" for i in range(len(importances))]

    return dict(zip(all_names, importances.tolist()))


def _top_factors(importance_map: dict, n: int = 3) -> list[str]:
    """Return top-n human-readable factor names."""
    sorted_items = sorted(importance_map.items(), key=lambda x: x[1], reverse=True)

    readable_map = {
        "risk_score":            "High composite risk score",
        "crime_gravity_index":   "High crime gravity index",
        "evidence_score":        "Strong evidence against accused",
        "flight_risk":           "High flight risk",
        "prior_cases":           "Multiple prior cases",
        "criminal_history":      "Established criminal history",
        "severity_score":        "Severe crime category",
        "ipc_severity":          "Serious IPC sections charged",
        "repeat_offender_index": "Repeat offender pattern",
        "age":                   "Age profile of accused",
        "socioeconomic_score":   "Socioeconomic status",
    }

    factors = []
    seen = set()
    for name, _ in sorted_items:
        # Map OHE sub-features back to parent
        parent = name.split("_x0_")[0] if "_x0_" in name else name
        for key in readable_map:
            if key in name and key not in seen:
                factors.append(readable_map[key])
                seen.add(key)
                break
        if len(factors) >= n:
            break
    return factors[:n] or ["Overall case circumstances"]


def _build_explanation(
    prediction: str,
    probability: float,
    top_factors: list,
    features: dict,
) -> str:
    """Generate a human-readable legal explanation."""
    pct = round(probability * 100, 1)

    if prediction == "Approved":
        sentiment = (
            f"The AI model indicates a {pct}% probability of bail being APPROVED. "
            f"The case profile suggests relatively manageable risk factors. "
        )
    else:
        sentiment = (
            f"The AI model indicates a {pct}% probability of bail being REJECTED. "
            f"The case presents significant risk factors that may concern the court. "
        )

    factor_text = "; ".join(top_factors) if top_factors else "general case circumstances"
    detail = (
        f"Key legal considerations include: {factor_text}. "
        f"The accused has {features['prior_cases']} prior case(s), "
        f"flight risk is {'present' if features['flight_risk'] else 'not flagged'}, "
        f"and evidence strength is categorised as '{features.get('evidence_strength', 'moderate')}'. "
        f"This prediction is advisory only and does not constitute legal advice."
    )
    return sentiment + detail


def predict(raw_input: dict) -> dict:
    """
    Run bail prediction on raw API input.
    Returns structured prediction response.
    """
    model = _get_model()

    # Feature engineering
    features = prepare_features(raw_input)
    df_input = pd.DataFrame([features])[ALL_FEATURES]

    # Inference
    proba_arr   = model.predict_proba(df_input)[0]
    prob_approved = float(proba_arr[1])          # class 1 = bail approved
    prob_rejected = float(proba_arr[0])

    prediction  = "Approved" if prob_approved >= 0.5 else "Rejected"
    probability = prob_approved if prediction == "Approved" else prob_rejected

    # Confidence band
    if probability >= 0.85:
        confidence = "Very High"
    elif probability >= 0.70:
        confidence = "High"
    elif probability >= 0.55:
        confidence = "Moderate"
    else:
        confidence = "Low"

    # Explainability
    importance_map = _get_feature_importances(model)
    top_factors    = _top_factors(importance_map)
    explanation    = _build_explanation(prediction, probability, top_factors, features)

    # Risk indicators
    risk_level = "Low"
    rs = features["risk_score"]
    if rs >= 8:
        risk_level = "Critical"
    elif rs >= 5:
        risk_level = "High"
    elif rs >= 3:
        risk_level = "Medium"

    return {
        "prediction":         prediction,
        "probability":        round(prob_approved, 4),
        "confidence":         confidence,
        "risk_level":         risk_level,
        "top_factors":        top_factors,
        "explanation":        explanation,
        "feature_importance": {k: round(v, 6) for k, v in
                               sorted(importance_map.items(),
                                      key=lambda x: x[1], reverse=True)[:10]},
        "computed_features": {
            "risk_score":          features["risk_score"],
            "crime_gravity_index": features["crime_gravity_index"],
            "repeat_offender_index": features["repeat_offender_index"],
            "ipc_severity":        features["ipc_severity"],
        },
    }
