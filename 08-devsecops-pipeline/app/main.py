from flask import Flask, request, jsonify
import os

app = Flask(__name__)


@app.route("/health")
def health():
    return jsonify({"status": "ok"})


@app.route("/user/<int:user_id>")
def get_user(user_id):
    # Simulated user lookup — no real DB
    return jsonify({"id": user_id, "name": "demo-user"})


if __name__ == "__main__":
    debug_mode = os.environ.get("FLASK_DEBUG", "false").lower() == "true"
    app.run(host="0.0.0.0", port=5000, debug=debug_mode)
