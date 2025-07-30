from flask import request
from flask_restful import Resource
from database import mongo
from datetime import datetime, timezone
from utils.logger import logger

class ScoreResource(Resource):
    def post(self):
        """
        POST /scores
        JSON Body: { "username": "Alice", "score": 9 }
        """
        try:
            data = request.get_json() or {}
            username = data.get("username", "Guest")
            score = int(data.get("score", 0))

            if not username or score < 0:
                return {"message": "Invalid username or score"}, 400

            doc = {
                "username": username,
                "score": score,
                "created_at": datetime.now(timezone.utc)
            }
            mongo.db.scores.insert_one(doc)

            logger.info(f"✅ Score Saved: {username} - {score}")
            return {"message": "Score saved", "username": username, "score": score}, 201

        except Exception as e:
            logger.error(f"❌ Score Save Error: {e}")
            return {"error": "Internal Server Error"}, 500

    def get(self):
        """
        GET /scores
        Returns the top 10 scores sorted by highest score first.
        """
        try:
            scores_cursor = mongo.db.scores.find().sort("score", -1).limit(10)
            scores = [
                {
                    "_id": str(doc["_id"]),
                    "username": doc["username"],
                    "score": doc["score"],
                    "created_at": doc["created_at"].isoformat() if "created_at" in doc else None
                }
                for doc in scores_cursor
            ]

            return {"scores": scores}, 200

        except Exception as e:
            logger.error(f"❌ Score Fetch Error: {e}")
            return {"error": "Internal Server Error"}, 500
