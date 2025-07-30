from flask import request
from flask_restful import Resource
import requests
import random
from utils.logger import logger

class QuizResource(Resource):
    def get(self):
        """
        GET /quiz?mode=<mode>&region=<region>&count=<count>&guessType=<guessType>
        Returns a list of question/answer pairs based on user preferences.
        """
        mode = request.args.get("mode", "countryName")  # What we give (Flag, Country, Capital)
        region = request.args.get("region", "All")
        count = int(request.args.get("count", 10))
        guessType = request.args.get("guessType", "Capital")  # What user has to guess

        try:
            url = "https://restcountries.com/v3.1/all"
            response = requests.get(url)
            if response.status_code != 200:
                return {"message": "Error fetching country data"}, 500

            countries = response.json()
            if region != "All":
                countries = [c for c in countries if c.get("region", "") == region]

            qa_pairs = []
            for c in countries:
                name = c.get("name", {}).get("common", "")
                capital_list = c.get("capital", [])
                capital = capital_list[0] if capital_list else ""
                flag_url = c.get("flags", {}).get("png", "")
                map_location = c.get("latlng", None)  # Coordinates for "Place on Map"

                if not name:
                    continue  # Skip countries without a name

                # **🔹 CASE: Give a FLAG and Guess the COUNTRY**
                if mode == "flag" and guessType == "Country" and flag_url:
                    qa_pairs.append({
                        "question": flag_url,
                        "answer": name,
                        "flag": flag_url
                    })

                # **🔹 CASE: Give a FLAG and Guess the CAPITAL**
                elif mode == "flag" and guessType == "Capital" and capital and flag_url:
                    qa_pairs.append({
                        "question": flag_url,
                        "answer": capital,
                        "flag": flag_url
                    })

                # **🔹 CASE: Give a FLAG and Guess the LOCATION**
                elif mode == "flag" and guessType == "Place on Map" and map_location:
                    qa_pairs.append({
                        "question": flag_url,
                        "answer": name,
                        "flag": flag_url,
                        "location": map_location
                    })

                # **🔹 CASE: Give a COUNTRY and Guess the FLAG**
                elif mode == "countryName" and guessType == "Flag" and flag_url:
                    qa_pairs.append({
                        "question": f"What is the flag of {name}?",
                        "answer": flag_url,
                        "flag": flag_url
                    })

                # **🔹 CASE: Give a COUNTRY and Guess the CAPITAL**
                elif mode == "countryName" and guessType == "Capital" and capital:
                    qa_pairs.append({
                        "question": f"What is the capital of {name}?",
                        "answer": capital
                    })

                # **🔹 CASE: Give a COUNTRY and Guess the LOCATION**
                elif mode == "countryName" and guessType == "Place on Map" and map_location:
                    qa_pairs.append({
                        "question": f"Where is {name} located?",
                        "answer": name,
                        "location": map_location
                    })

                # **🔹 CASE: Give a CAPITAL and Guess the COUNTRY**
                elif mode == "capital" and guessType == "Country" and capital:
                    qa_pairs.append({
                        "question": f"Which country has the capital {capital}?",
                        "answer": name
                    })

                # **🔹 CASE: Give a CAPITAL and Guess the FLAG**
                elif mode == "capital" and guessType == "Flag" and capital and flag_url:
                    qa_pairs.append({
                        "question": f"Which flag represents the country with capital {capital}?",
                        "answer": flag_url,
                        "flag": flag_url
                    })

                # **🔹 CASE: Give a CAPITAL and Guess the LOCATION**
                elif mode == "capital" and guessType == "Place on Map" and map_location:
                    qa_pairs.append({
                        "question": f"Where is the country with capital {capital} located?",
                        "answer": name,
                        "location": map_location
                    })

                # **🔹 CASE: Give a LOCATION and Guess the COUNTRY**
                elif mode == "blankMap" and guessType == "Country" and map_location:
                    qa_pairs.append({
                        "question": f"Which country is located here?",
                        "answer": name,
                        "location": map_location
                    })

                # **🔹 CASE: Give a LOCATION and Guess the CAPITAL**
                elif mode == "blankMap" and guessType == "Capital" and capital and map_location:
                    qa_pairs.append({
                        "question": f"What is the capital of the country in this location?",
                        "answer": capital,
                        "location": map_location
                    })

                # **🔹 CASE: Give a LOCATION and Guess the FLAG**
                elif mode == "blankMap" and guessType == "Flag" and flag_url and map_location:
                    qa_pairs.append({
                        "question": f"Which flag represents the country in this location?",
                        "answer": flag_url,
                        "flag": flag_url,
                        "location": map_location
                    })

            random.shuffle(qa_pairs)
            return {"questions": qa_pairs[:count]}, 200

        except Exception as e:
            logger.error(f"❌ Quiz Error: {e}")
            return {"error": "Internal Server Error"}, 500
