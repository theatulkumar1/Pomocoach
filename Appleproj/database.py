from flask import Flask, request, jsonify
from flask_sqlalchemy import SQLAlchemy

app = Flask(__name__)

# Database config (SQLite)
app.config["SQLALCHEMY_DATABASE_URI"] = "sqlite:///users.db"
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

db = SQLAlchemy(app)

# ------------------
# Model
# ------------------

class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)

# Create DB
with app.app_context():
    db.create_all()

# ------------------
# CREATE (POST)
# ------------------

@app.route("/users", methods=["POST"])
def create_user():
    data = request.json

    user = User(
        name=data["name"],
        email=data["email"]
    )

    db.session.add(user)
    db.session.commit()

    return jsonify({"message": "User created"}), 201


# ------------------
# READ ALL (GET)
# ------------------

@app.route("/users", methods=["GET"])
def get_users():
    users = User.query.all()

    result = []
    for user in users:
        result.append({
            "id": user.id,
            "name": user.name,
            "email": user.email
        })

    return jsonify(result)


# ------------------
# READ ONE (GET)
# ------------------

@app.route("/users/<int:id>", methods=["GET"])
def get_user(id):
    user = User.query.get_or_404(id)

    return jsonify({
        "id": user.id,
        "name": user.name,
        "email": user.email
    })


# ------------------
# UPDATE (PUT)
# ------------------

@app.route("/users/<int:id>", methods=["PUT"])
def update_user(id):
    user = User.query.get_or_404(id)

    data = request.json

    user.name = data.get("name", user.name)
    user.email = data.get("email", user.email)

    db.session.commit()


    return jsonify({"message": "User updated"})





# ------------------
# DELETE (DELETE)
# ------------------

@app.route("/users/<int:id>", methods=["DELETE"])
def delete_user(id):
    user = User.query.get_or_404(id)

    db.session.delete(user)
    db.session.commit()

    return jsonify({"message": "User deleted"})


# ------------------
# Run Server
# ------------------


if __name__ == "__main__":
    app.run(debug=True)
