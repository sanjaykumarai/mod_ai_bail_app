"""
Input validators for the NyayaAI Bail Prediction API.
"""
from typing import Tuple, Dict, Any
from utils.feature_engineering import (
    VALID_GENDERS, VALID_CRIME_TYPES,
    VALID_SEVERITIES, VALID_EVIDENCES, VALID_SOCIOECONOMICS,
)


def validate_predict_input(data: Dict[str, Any]) -> Tuple[bool, str]:
    """
    Validate the JSON body for POST /predict.
    Returns (is_valid, error_message).
    """
    required = ["age", "gender", "crime_type", "severity",
                 "prior_cases", "evidence_strength", "flight_risk"]

    for field in required:
        if field not in data:
            return False, f"Missing required field: '{field}'"

    # Age
    try:
        age = int(data["age"])
        if not (1 <= age <= 120):
            return False, "Field 'age' must be between 1 and 120."
    except (ValueError, TypeError):
        return False, "Field 'age' must be an integer."

    # Gender
    if data["gender"] not in VALID_GENDERS:
        return False, f"Field 'gender' must be one of {VALID_GENDERS}."

    # Crime type
    if data["crime_type"] not in VALID_CRIME_TYPES:
        return False, f"Field 'crime_type' must be one of {VALID_CRIME_TYPES}."

    # Severity
    if data["severity"] not in VALID_SEVERITIES:
        return False, f"Field 'severity' must be one of {VALID_SEVERITIES}."

    # Evidence strength
    if data["evidence_strength"] not in VALID_EVIDENCES:
        return False, f"Field 'evidence_strength' must be one of {VALID_EVIDENCES}."

    # Prior cases
    try:
        pc = int(data["prior_cases"])
        if pc < 0:
            return False, "Field 'prior_cases' must be >= 0."
    except (ValueError, TypeError):
        return False, "Field 'prior_cases' must be an integer."

    # Flight risk — accept bool or 0/1
    if not isinstance(data["flight_risk"], (bool, int)):
        return False, "Field 'flight_risk' must be a boolean."

    # Optional: socioeconomic_status
    ses = data.get("socioeconomic_status", "Middle")
    if ses not in VALID_SOCIOECONOMICS:
        return False, f"Field 'socioeconomic_status' must be one of {VALID_SOCIOECONOMICS}."

    # Optional: ipc_sections
    ipc = data.get("ipc_sections", [])
    if not isinstance(ipc, list):
        return False, "Field 'ipc_sections' must be a list of strings."

    return True, ""
