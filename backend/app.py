"""
NyayaAI Flask Backend — Entry Point
"""
import os
import logging
from flask import Flask, jsonify
from flask_cors import CORS

from routes.predict import predict_bp
from routes.train   import train_bp

# ------------------------------------------------------------------
# Logging
# ------------------------------------------------------------------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
)
logger = logging.getLogger(__name__)


def create_app() -> Flask:
    app = Flask(__name__)
    CORS(app, resources={r"/*": {"origins": "*"}})

    # Register blueprints
    app.register_blueprint(predict_bp)
    app.register_blueprint(train_bp)

    # Health check
    @app.route("/health", methods=["GET"])
    def health():
        import os, json
        meta_path = os.path.join(
            os.path.dirname(__file__), "trained_models", "training_meta.json"
        )
        model_ready = os.path.exists(
            os.path.join(os.path.dirname(__file__), "trained_models", "rf_pipeline.joblib")
        )
        meta = {}
        if os.path.exists(meta_path):
            with open(meta_path) as f:
                meta = json.load(f)
        return jsonify({
            "status":      "ok",
            "service":     "NyayaAI Bail Prediction API",
            "model_ready": model_ready,
            "trained_at":  meta.get("trained_at", "never"),
            "rf_metrics":  meta.get("rf_metrics", {}),
        }), 200

    # Global error handlers
    @app.errorhandler(404)
    def not_found(e):
        return jsonify({"error": "Endpoint not found."}), 404

    @app.errorhandler(405)
    def method_not_allowed(e):
        return jsonify({"error": "Method not allowed."}), 405

    @app.errorhandler(500)
    def internal_error(e):
        return jsonify({"error": "Internal server error."}), 500

    logger.info("NyayaAI Flask app created.")
    return app


if __name__ == "__main__":
    app  = create_app()
    port = int(os.environ.get("PORT", 5000))
    logger.info("Starting NyayaAI API on port %d …", port)
    app.run(host="0.0.0.0", port=port, debug=False)
