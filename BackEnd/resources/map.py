from flask_restful import Resource

class BlankMapResource(Resource):
    def get(self):
        """
        GET /map
        Returns a blank world map image URL.
        """
        return {"map_url": "https://upload.wikimedia.org/wikipedia/commons/8/80/World_map_blank_shorelines.png"}, 200
