"""
ML Model definition for NyayaAI Bail Prediction.
Defines the sklearn Pipeline (ColumnTransformer + RandomForestClassifier).
"""
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler, OneHotEncoder
from sklearn.compose import ColumnTransformer

# ------------------------------------------------------------------
# Feature columns — MUST match prepare_features() output exactly
# ------------------------------------------------------------------
NUMERIC_FEATURES = [
    "age", "severity_score", "prior_cases", "criminal_history",
    "evidence_score", "flight_risk", "ipc_severity",
    "risk_score", "repeat_offender_index", "crime_gravity_index",
    "socioeconomic_score",
]

CATEGORICAL_FEATURES = [
    "gender", "crime_type", "severity", "evidence_strength", "socioeconomic_status",
]

ALL_FEATURES = NUMERIC_FEATURES + CATEGORICAL_FEATURES


def build_preprocessor() -> ColumnTransformer:
    return ColumnTransformer(
        transformers=[
            ("num", StandardScaler(), NUMERIC_FEATURES),
            ("cat", OneHotEncoder(drop="first", sparse_output=False,
                                  handle_unknown="ignore"), CATEGORICAL_FEATURES),
        ],
        remainder="drop",
    )


def build_random_forest_pipeline() -> Pipeline:
    return Pipeline([
        ("preprocessor", build_preprocessor()),
        ("classifier", RandomForestClassifier(
            n_estimators=200,
            max_depth=12,
            min_samples_split=5,
            min_samples_leaf=2,
            class_weight="balanced",
            random_state=42,
            n_jobs=-1,
        )),
    ])


def build_logistic_regression_pipeline() -> Pipeline:
    return Pipeline([
        ("preprocessor", build_preprocessor()),
        ("classifier", LogisticRegression(
            max_iter=1000,
            class_weight="balanced",
            random_state=42,
        )),
    ])
