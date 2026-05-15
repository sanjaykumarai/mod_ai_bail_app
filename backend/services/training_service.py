"""
Training Service — generates dataset, trains models, evaluates, persists.
"""
import os
import sys
import logging
import joblib
import numpy as np
import pandas as pd

from sklearn.model_selection import train_test_split
from sklearn.metrics import (
    accuracy_score, precision_score, recall_score,
    f1_score, roc_auc_score, classification_report,
)

sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from dataset.generate_dataset import generate as generate_dataset
from models.ml_model import (
    build_random_forest_pipeline,
    build_logistic_regression_pipeline,
    ALL_FEATURES,
)

logger = logging.getLogger(__name__)

MODEL_DIR  = os.path.join(os.path.dirname(__file__), "..", "trained_models")
MODEL_PATH = os.path.join(MODEL_DIR, "rf_pipeline.joblib")
META_PATH  = os.path.join(MODEL_DIR, "training_meta.json")


def _ensure_model_dir():
    os.makedirs(MODEL_DIR, exist_ok=True)


def _evaluate(pipeline, X_test, y_test) -> dict:
    y_pred  = pipeline.predict(X_test)
    y_proba = pipeline.predict_proba(X_test)[:, 1]
    return {
        "accuracy":  round(accuracy_score(y_test, y_pred), 4),
        "precision": round(precision_score(y_test, y_pred, zero_division=0), 4),
        "recall":    round(recall_score(y_test, y_pred, zero_division=0), 4),
        "f1_score":  round(f1_score(y_test, y_pred, zero_division=0), 4),
        "roc_auc":   round(roc_auc_score(y_test, y_proba), 4),
    }


def train_models(n_samples: int = 5000) -> dict:
    """
    Full training pipeline:
    1. Generate synthetic dataset
    2. Train Logistic Regression & Random Forest
    3. Evaluate both
    4. Save Random Forest as primary model
    Returns metrics dict.
    """
    _ensure_model_dir()
    logger.info("Generating dataset (%d samples)…", n_samples)

    df = generate_dataset(n_samples)

    X = df[ALL_FEATURES]
    y = df["bail_approved"]

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )

    # --- Logistic Regression ---
    logger.info("Training Logistic Regression…")
    lr_pipeline = build_logistic_regression_pipeline()
    lr_pipeline.fit(X_train, y_train)
    lr_metrics  = _evaluate(lr_pipeline, X_test, y_test)
    logger.info("LR metrics: %s", lr_metrics)

    # --- Random Forest ---
    logger.info("Training Random Forest…")
    rf_pipeline = build_random_forest_pipeline()
    rf_pipeline.fit(X_train, y_train)
    rf_metrics  = _evaluate(rf_pipeline, X_test, y_test)
    logger.info("RF metrics: %s", rf_metrics)

    # --- Persist RF pipeline ---
    joblib.dump(rf_pipeline, MODEL_PATH)
    logger.info("Model saved → %s", MODEL_PATH)

    import json, datetime
    meta = {
        "trained_at":    datetime.datetime.utcnow().isoformat() + "Z",
        "n_samples":     n_samples,
        "rf_metrics":    rf_metrics,
        "lr_metrics":    lr_metrics,
        "model_path":    MODEL_PATH,
    }
    with open(META_PATH, "w") as f:
        json.dump(meta, f, indent=2)

    return meta


def load_model():
    """Load the persisted Random Forest pipeline."""
    if not os.path.exists(MODEL_PATH):
        raise FileNotFoundError(
            f"Trained model not found at {MODEL_PATH}. "
            "Call POST /train first."
        )
    return joblib.load(MODEL_PATH)
