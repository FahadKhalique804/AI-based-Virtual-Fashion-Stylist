from flask import Flask, g, send_from_directory, current_app
import os


from routes.user_routes import user_routes
from routes.wardrobe_routes import wardrobe_routes
from routes.category_routes import category_routes
from routes.color_routes import color_routes
from routes.outfit_routes import outfit_routes
from routes.cw_routes import cw_routes
from routes.recommend_route import recommendation_routes

app = Flask(__name__, static_folder="static")


# -------------------- UPLOADS CONFIG --------------------
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
UPLOAD_FOLDER = os.path.join(BASE_DIR, "static")

app.config["static"] = UPLOAD_FOLDER

os.makedirs(UPLOAD_FOLDER, exist_ok=True)
# -------------------------------------------------------

@app.teardown_appcontext
def close_db(error=None):
    db = g.pop("db", None)
    if db is not None:
        db.close()

# Serve images
@app.route("/static/<path:filename>")
def serve_image(filename):
    return send_from_directory(app.config["static"], filename)

# Register Blueprints
app.register_blueprint(user_routes, url_prefix="/user")
app.register_blueprint(wardrobe_routes, url_prefix="/wardrobe")
app.register_blueprint(category_routes, url_prefix="/category")
app.register_blueprint(color_routes, url_prefix="/color")
app.register_blueprint(outfit_routes, url_prefix="/outfit")
app.register_blueprint(cw_routes, url_prefix="/category-wardrobe")
app.register_blueprint(recommendation_routes, url_prefix="/recommendation")

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)


