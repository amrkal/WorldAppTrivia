from flask import request, jsonify
from flask_restful import Resource
from database import mongo

class CountryResource(Resource):
    def get(self):
        category = request.args.get("category", "Countries")
        value = request.args.get("value", None)  # Continent or "U.S. states"

        query = {}

        if category == "Countries":
            query = {"type": "country"}  # Only return actual countries

        elif category == "U.S. states":
            query = {"type": "us_state"}  # Only return U.S. states

        elif category == "continent" and value:
            query = {"type": "country", "continent": value}  # Filter by continent

        countries = mongo.db.countries.find(query, {"_id": 0, "name": 1})  # Return only names
        country_list = [country["name"] for country in countries]

        return jsonify(country_list)
