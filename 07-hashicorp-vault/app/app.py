import os
import hvac
from flask import Flask, jsonify

app = Flask(__name__)


def get_vault_client():
    vault_addr = os.environ.get("VAULT_ADDR", "http://localhost:8200")
    vault_token = os.environ.get("VAULT_TOKEN")

    client = hvac.Client(url=vault_addr, token=vault_token)
    if not client.is_authenticated():
        raise RuntimeError("Vault authentication failed")
    return client


def read_secret(path):
    client = get_vault_client()
    response = client.secrets.kv.v2.read_secret_version(path=path)
    return response["data"]["data"]


@app.route("/health")
def health():
    return jsonify({"status": "ok"})


@app.route("/config")
def config():
    secrets = read_secret("myapp/config")
    # Never expose actual secret values in a real app — this is demo only
    return jsonify({
        "db_host": secrets.get("db_host"),
        "db_user": secrets.get("db_user"),
        "api_key_set": bool(secrets.get("api_key")),
        "source": "HashiCorp Vault (KV v2)",
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
