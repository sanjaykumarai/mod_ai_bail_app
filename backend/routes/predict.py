"""
Predict route — POST /predict
"""
import logging
from flask import Blueprint, request, jsonify
from utils.validators import validate_predict_input
from services.prediction_service import predict

predict_bp = Blueprint("predict", __name__)
logger     = logging.getLogger(__name__)


@predict_bp.route("/predict", methods=["POST"])
def predict_bail():
    data = request.get_json(silent=True)

    if not data:
        return jsonify({"error": "Request body must be valid JSON."}), 400

    valid, err = validate_predict_input(data)
    if not valid:
        return jsonify({"error": err}), 422

    try:
        result = predict(data)
        logger.info("Prediction: %s (prob=%.4f)", result["prediction"], result["probability"])
        return jsonify(result), 200
    except FileNotFoundError as e:
        return jsonify({"error": str(e), "hint": "Call POST /train first."}), 503
    except Exception as e:
        logger.exception("Prediction error")
        return jsonify({"error": "Internal prediction error.", "detail": str(e)}), 500
