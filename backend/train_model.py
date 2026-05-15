"""
Standalone model training script.
Run this once before starting the Flask server:
  cd backend
  python train_model.py
"""
import sys
import os
sys.path.insert(0, os.path.dirname(__file__))

from services.training_service import train_models

if __name__ == "__main__":
    print("=" * 60)
    print("  NyayaAI — Model Training Pipeline")
    print("=" * 60)
    meta = train_models(n_samples=5000)

    print("\n✅ Training complete!\n")
    print(f"  Trained at : {meta['trained_at']}")
    print(f"  Samples    : {meta['n_samples']}")
    print("\n  Random Forest Metrics:")
    for k, v in meta["rf_metrics"].items():
        print(f"    {k:<12}: {v:.4f}")
    print("\n  Logistic Regression Metrics:")
    for k, v in meta["lr_metrics"].items():
        print(f"    {k:<12}: {v:.4f}")
    print(f"\n  Model saved → {meta['model_path']}")
    print("=" * 60)
