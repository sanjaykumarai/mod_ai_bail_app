"""
Synthetic bail dataset generator for NyayaAI.
Produces a realistic training CSV with ~5000 samples.
Run: python dataset/generate_dataset.py
"""
import os
import numpy as np
import pandas as pd
import sys

# Ensure parent directory is in path when run directly
sys.path.insert(0, os.path.join(os.path.dirname(__file__), ".."))

from utils.feature_engineering import (
    CRIME_TYPE_GRAVITY, SEVERITY_SCORE_MAP,
    EVIDENCE_SCORE_MAP, SOCIOECONOMIC_MAP,
    compute_risk_score, compute_repeat_offender_index,
    compute_crime_gravity_index, compute_ipc_severity,
)

GENDERS              = ["Male", "Female", "Other"]
GENDER_WEIGHTS       = [0.65, 0.30, 0.05]

CRIME_TYPES          = list(CRIME_TYPE_GRAVITY.keys())
SEVERITIES           = list(SEVERITY_SCORE_MAP.keys())
EVIDENCES            = list(EVIDENCE_SCORE_MAP.keys())
SOCIOECONOMICS       = list(SOCIOECONOMIC_MAP.keys())

COMMON_IPC_SETS = [
    ["302"],["307"],["376"],["379"],["420"],
    ["498a"],["302","120b"],["379","420"],
    ["363","364"],["384","420"],["304a"],
    ["406","420"],["468","471"],["395"],["323","324"],
    [],
]

rng = np.random.default_rng(42)


def _random_ipc() -> list:
    idx = int(rng.integers(0, len(COMMON_IPC_SETS)))
    return COMMON_IPC_SETS[idx]


def _bail_label(risk_score: float, crime_gravity: float, prior_cases: int,
                flight_risk: int, evidence_score: int, noise: float) -> int:
    """
    Derive probabilistic bail outcome.
    Higher risk  →  lower bail probability.
    """
    combined = (
        risk_score       * 0.35 +
        crime_gravity    * 0.25 +
        prior_cases      * 0.15 +
        flight_risk      * 1.50 +
        evidence_score   * 0.20
    )
    # Normalise roughly to 0-1 (max ≈ 20)
    p_rejected = combined / 20.0
    p_rejected = np.clip(p_rejected + noise, 0.0, 1.0)
    return int(rng.random() > p_rejected)   # 1 = bail approved


def generate(n_samples: int = 5000) -> pd.DataFrame:
    rows = []
    for _ in range(n_samples):
        gender     = str(rng.choice(GENDERS, p=GENDER_WEIGHTS))
        crime_type = str(rng.choice(CRIME_TYPES))
        severity   = str(rng.choice(SEVERITIES))
        evidence   = str(rng.choice(EVIDENCES))
        ses        = str(rng.choice(SOCIOECONOMICS))
        ipc_list   = list(_random_ipc())   # plain Python list of str

        age          = int(rng.integers(18, 80))
        prior_cases  = int(rng.integers(0, 11))
        crim_hist    = bool(rng.integers(0, 2))
        flight_risk  = bool(rng.integers(0, 2))

        sev_score    = SEVERITY_SCORE_MAP[severity]
        ev_score     = EVIDENCE_SCORE_MAP[evidence]
        ses_score    = SOCIOECONOMIC_MAP[ses]

        ipc_sev      = compute_ipc_severity(ipc_list)
        risk         = compute_risk_score(severity, prior_cases, evidence,
                                          flight_risk, crim_hist, crime_type)
        roi          = compute_repeat_offender_index(prior_cases, crim_hist)
        cgi          = compute_crime_gravity_index(crime_type, severity, ipc_list)

        noise        = float(rng.normal(0, 0.08))
        label        = _bail_label(risk, cgi, prior_cases,
                                   int(flight_risk), ev_score, noise)

        rows.append({
            "age":                   age,
            "gender":                gender,
            "crime_type":            crime_type,
            "severity":              severity,
            "evidence_strength":     evidence,
            "socioeconomic_status":  ses,
            "prior_cases":           prior_cases,
            "criminal_history":      int(crim_hist),
            "flight_risk":           int(flight_risk),
            "ipc_severity":          float(ipc_sev),
            "severity_score":        int(sev_score),
            "evidence_score":        int(ev_score),
            "socioeconomic_score":   int(ses_score),
            "risk_score":            float(risk),
            "repeat_offender_index": int(roi),
            "crime_gravity_index":   float(cgi),
            "bail_approved":         int(label),
        })

    return pd.DataFrame(rows)


if __name__ == "__main__":
    out_dir = os.path.dirname(__file__)
    out_path = os.path.join(out_dir, "bail_dataset.csv")
    df = generate(5000)
    df.to_csv(out_path, index=False)
    print(f"Dataset saved → {out_path}  ({len(df)} rows)")
    print(df["bail_approved"].value_counts().to_string())
