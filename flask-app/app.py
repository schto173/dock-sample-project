"""A tiny Flask web app for dock.foxi.lu.

Run it in a container (see README.md). Settings come from environment
variables, which podman reads from your ".env" file.
"""
import os
from datetime import datetime

from flask import Flask, render_template
from werkzeug.middleware.proxy_fix import ProxyFix

app = Flask(__name__)

# Secret key: used by Flask to sign cookies. It MUST come from .env,
# never be written in the code. The fallback is only for quick tests.
app.config["SECRET_KEY"] = os.environ.get("SECRET_KEY", "dev-only-change-me")

# Your site runs behind the dock.foxi.lu proxy (Traefik), which handles
# HTTPS. This line lets Flask know the visitor really used https://.
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1)

SITE_TITLE = os.environ.get("SITE_TITLE", "My Flask app")


@app.route("/")
def home():
    return render_template(
        "index.html",
        title=SITE_TITLE,
        now=datetime.now().strftime("%d.%m.%Y %H:%M:%S"),
    )


@app.route("/hello/<name>")
def hello(name):
    # Jinja templates escape "name" automatically, so this is safe.
    return render_template("index.html", title=f"Hello, {name}!", now=None)


@app.route("/health")
def health():
    # Used by the HEALTHCHECK in the Containerfile.
    return "ok\n", 200, {"Content-Type": "text/plain"}


if __name__ == "__main__":
    # Only for testing on your own computer: python app.py
    app.run(host="127.0.0.1", port=8080, debug=True)
