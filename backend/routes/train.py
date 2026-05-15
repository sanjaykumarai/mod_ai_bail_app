"""
Train route — POST /train
"""
import logging
from flask import Blueprint, request, jsonify
from services.training_service import train_models
from services.prediction_service import invalidate_cache

train_bp = Blueprint("train", __name__)
logger   = logging.getLogger(__name__)


@train_bp.route("/train", methods=["POST"])
def train():
    data      = request.get_json(silent=True) or {}
    n_samples = int(data.get("n_samples", 5000))
    n_samples = max(500, min(n_samples, 20000))   # clamp

    logger.info("Training requested with %d samples.", n_samples)
    try:
        meta = train_models(n_samples)
        invalidate_cache()       # force reload on next predict
        return jsonify({
            "status":  "success",
            "message": f"Model trained on {n_samples} samples.",
            "metrics": meta,
        }), 200
    except Exception as e:
        logger.exception("Training error")
        return jsonify({"error": "Training failed.", "detail": str(e)}), 500
