import os
from flask import Flask

app = Flask(__name__)


@app.route("/")
def hello():
    return "Hello DevSecOps"


if __name__ == "__main__":
    # Ecoute locale par defaut. L'image Docker definit APP_HOST explicitement.
    app.run(host=os.environ.get("APP_HOST", "127.0.0.1"), port=5000)
AWS_ACCESS_KEY_ID = "AKIAQ7ZXCVBNMLKJHGFD"
