from pathlib import Path
from flask import Flask
from werkzeug.exceptions import HTTPException

from utils import SkippableSessionInterface, error_response
from controllers import all_blueprints

import os

BASE_DIR = Path(__file__).resolve().parents[2]
STATIC_DIR = BASE_DIR / "static"


def create_app() -> Flask:
    app = Flask(
        __name__,
        static_folder=str(STATIC_DIR),
        static_url_path='/static',
    )

    # Create a stable SECRET_KEY so sessions persist across multiple requests.
    app.config["SECRET_KEY"] = os.getenv("SECRET_KEY", "dev-secret-key-change-in-prod")
    app.config["SESSION_COOKIE_HTTPONLY"] = True
    app.config["SESSION_COOKIE_SAMESITE"] = "Lax"

    app.session_interface = SkippableSessionInterface()

    # Force flask's abort to also not set cookie
    @app.errorhandler(HTTPException)
    def handle_http_error(e):
        return error_response(e.description, e.code)

    # Register controller blueprints
    for bp in all_blueprints:
        app.register_blueprint(bp)

    return app


app = create_app()

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=True)