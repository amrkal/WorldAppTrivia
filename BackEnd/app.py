from flask import Flask
from flask_restful import Api
from flask_cors import CORS
from config import Config
from database import mongo
from resources.quiz import QuizResource
from resources.scores import ScoreResource
from resources.map import BlankMapResource
from utils.logger import logger
from resources.countries import CountryResource  # <-- Import the new resource


# -----------------------------------------------------------------------------
#  FLASK SETUP
# -----------------------------------------------------------------------------
app = Flask(__name__)
app.config.from_object(Config)

# Enable CORS for frontend communication
CORS(app)
api = Api(app)

# Initialize MongoDB
mongo.init_app(app)

# Register API resources
api.add_resource(QuizResource, "/quiz")
api.add_resource(ScoreResource, "/scores")
api.add_resource(BlankMapResource, "/map")
api.add_resource(CountryResource, "/countries")  # <-- Register the new route


if __name__ == "__main__":
    logger.info("🚀 Starting Flask API on port 5000...")
    app.run(debug=True, port=5000)
