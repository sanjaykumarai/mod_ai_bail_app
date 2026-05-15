"""
Feature Engineering for NyayaAI Bail Prediction System
Handles IPC section severity mapping, risk score calculation, and feature preparation.
"""
import numpy as np
from typing import List, Union

# ------------------------------------------------------------------
# IPC Section → Severity Score (1-10)
# ------------------------------------------------------------------
IPC_SEVERITY_MAP = {
    "120b": 6, "147": 5, "148": 6, "149": 5,
    "302": 10, "304": 8, "304a": 5,
    "307": 8,  "308": 7, "323": 3, "324": 4,
    "325": 4,  "326": 6, "354": 7,
    "363": 7,  "364": 8, "376": 10,
    "379": 4,  "380": 5, "384": 6,
    "392": 7,  "395": 8, "396": 9,
    "406": 5,  "409": 6, "420": 5,
    "435": 5,  "436": 7, "468": 6,
    "471": 5,  "489a": 8, "498a": 6,
    "504": 3,  "506": 4,
}

# ------------------------------------------------------------------
# Crime Type → Gravity (1-10)
# ------------------------------------------------------------------
CRIME_TYPE_GRAVITY = {
    "Murder": 10, "Rape": 10, "Terrorism": 10,
    "Drug Trafficking": 9, "Dacoity": 9,
    "Kidnapping": 8, "Robbery": 8,
    "Domestic Violence": 7, "Extortion": 7, "Corruption": 7,
    "Cybercrime": 6, "Fraud": 6,
    "Assault": 5, "Cheating": 5,
    "Theft": 4, "Other": 3,
}

# ------------------------------------------------------------------
# Category Mappings
# ------------------------------------------------------------------
SEVERITY_SCORE_MAP = {"Low": 1, "Medium": 3, "High": 6, "Critical": 9}
EVIDENCE_SCORE_MAP = {"Weak": 1, "Moderate": 3, "Strong": 5}
SOCIOECONOMIC_MAP  = {"High": 3, "Middle": 2, "Low": 1}

VALID_GENDERS         = ["Male", "Female", "Other"]
VALID_CRIME_TYPES     = list(CRIME_TYPE_GRAVITY.keys())
VALID_SEVERITIES      = list(SEVERITY_SCORE_MAP.keys())
VALID_EVIDENCES       = list(EVIDENCE_SCORE_MAP.keys())
VALID_SOCIOECONOMICS  = list(SOCIOECONOMIC_MAP.keys())

INDIA_STATES = [
    "Andhra Pradesh", "Arunachal Pradesh", "Assam", "Bihar", "Chhattisgarh",
    "Delhi", "Goa", "Gujarat", "Haryana", "Himachal Pradesh",
    "Jharkhand", "Karnataka", "Kerala", "Madhya Pradesh", "Maharashtra",
    "Manipur", "Meghalaya", "Mizoram", "Nagaland", "Odisha",
    "Punjab", "Rajasthan", "Sikkim", "Tamil Nadu", "Telangana",
    "Tripura", "Uttar Pradesh", "Uttarakhand", "West Bengal", "Other",
]


# ------------------------------------------------------------------
# Helper functions
# ------------------------------------------------------------------

def _parse_ipc_list(ipc_sections: Union[List, str]) -> List[str]:
    if isinstance(ipc_sections, str):
        return [s.strip().lower() for s in ipc_sections.split(",") if s.strip()]
    return [str(s).strip().lower() for s in (ipc_sections or [])]


def compute_ipc_severity(ipc_sections: Union[List, str]) -> float:
    sections = _parse_ipc_list(ipc_sections)
    if not sections:
        return 3.0
    scores = [IPC_SEVERITY_MAP.get(s, 3) for s in sections]
    return float(np.mean(scores))


def compute_risk_score(
    severity: str,
    prior_cases: int,
    evidence_strength: str,
    flight_risk: bool,
    criminal_history: bool,
    crime_type: str,
) -> float:
    """Composite risk score used as an engineered feature."""
    s  = SEVERITY_SCORE_MAP.get(severity, 3)
    e  = EVIDENCE_SCORE_MAP.get(evidence_strength, 3)
    cg = CRIME_TYPE_GRAVITY.get(crime_type, 3)
    pc = min(int(prior_cases), 10)

    risk = (
        s  * 0.25 +
        pc * 0.50 +
        e  * 0.15 +
        (1.5 if flight_risk else 0.0) +
        (1.0 if criminal_history else 0.0) +
        cg * 0.10
    )
    return round(risk, 4)


def compute_repeat_offender_index(prior_cases: int, criminal_history: bool) -> int:
    base = min(int(prior_cases), 10)
    if criminal_history:
        base += 3
    return min(base, 15)


def compute_crime_gravity_index(
    crime_type: str,
    severity: str,
    ipc_sections: Union[List, str],
) -> float:
    cg  = CRIME_TYPE_GRAVITY.get(crime_type, 3)
    sev = SEVERITY_SCORE_MAP.get(severity, 3)
    ipc = compute_ipc_severity(ipc_sections)
    return round(cg * 0.4 + sev * 0.3 + ipc * 0.3, 4)


# ------------------------------------------------------------------
# Main feature preparation
# ------------------------------------------------------------------

def prepare_features(raw: dict) -> dict:
    """
    Convert raw API input into a flat feature dictionary.
    Numerical + engineered features only (no one-hot here — the sklearn
    Pipeline handles encoding via ColumnTransformer).
    """
    age                = int(raw.get("age", 30))
    gender             = str(raw.get("gender", "Male"))
    ipc_sections       = raw.get("ipc_sections", [])
    crime_type         = str(raw.get("crime_type", "Other"))
    severity           = str(raw.get("severity", "Medium"))
    prior_cases        = int(raw.get("prior_cases", 0))
    criminal_history   = bool(raw.get("criminal_history", False))
    evidence_strength  = str(raw.get("evidence_strength", "Moderate"))
    flight_risk        = bool(raw.get("flight_risk", False))
    socioeconomic_status = str(raw.get("socioeconomic_status", "Middle"))

    ipc_severity         = compute_ipc_severity(ipc_sections)
    severity_score       = SEVERITY_SCORE_MAP.get(severity, 3)
    evidence_score       = EVIDENCE_SCORE_MAP.get(evidence_strength, 3)
    socioeconomic_score  = SOCIOECONOMIC_MAP.get(socioeconomic_status, 2)
    risk_score           = compute_risk_score(severity, prior_cases, evidence_strength,
                                              flight_risk, criminal_history, crime_type)
    repeat_offender_idx  = compute_repeat_offender_index(prior_cases, criminal_history)
    crime_gravity_idx    = compute_crime_gravity_index(crime_type, severity, ipc_sections)

    return {
        # Numeric
        "age":                    age,
        "severity_score":         severity_score,
        "prior_cases":            prior_cases,
        "criminal_history":       int(criminal_history),
        "evidence_score":         evidence_score,
        "flight_risk":            int(flight_risk),
        "ipc_severity":           ipc_severity,
        "risk_score":             risk_score,
        "repeat_offender_index":  repeat_offender_idx,
        "crime_gravity_index":    crime_gravity_idx,
        "socioeconomic_score":    socioeconomic_score,
        # Categorical (handled by OneHotEncoder in the pipeline)
        "gender":                 gender,
        "crime_type":             crime_type,
        "severity":               severity,
        "evidence_strength":      evidence_strength,
        "socioeconomic_status":   socioeconomic_status,
    }
