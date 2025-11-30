from flask import Flask, request, jsonify
from flask_sqlalchemy import SQLAlchemy
from threading import Thread
from flask_cors import CORS
from flask_caching import Cache
import redis
import requests
import os

app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": "*"}})

# DB config
db_user = os.getenv("DB_USER", "nish_user")
db_password = os.getenv("DB_PASSWORD", "nish_pass")
db_host = os.getenv("DB_HOST", "postgres")
db_name = os.getenv("DB_NAME", "nish_db")

app.config['SQLALCHEMY_DATABASE_URI'] = f'postgresql://{db_user}:{db_password}@{db_host}/{db_name}'
app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
print("🔧 Connecting to DB at:", app.config['SQLALCHEMY_DATABASE_URI'])

db = SQLAlchemy(app)

class Reservation(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(100))
    phone = db.Column(db.String(20))
    time = db.Column(db.String(20))
    date = db.Column(db.String(20))
    num_people = db.Column(db.Integer)
    message = db.Column(db.Text)

@app.route('/')
def home():
    return jsonify({"message": "Nishh Cafe backend is running!"})

# Redis config
app.config['CACHE_TYPE'] = 'RedisCache'
app.config['CACHE_REDIS_HOST'] = os.getenv("REDIS_HOST", "redis")
app.config['CACHE_REDIS_PORT'] = 6379
app.config['CACHE_REDIS_DB'] = 0
app.config['CACHE_DEFAULT_TIMEOUT'] = 60  # Cache TTL: 60 seconds

cache = Cache(app)

# Get response
@app.route('/reservations', methods=['GET'])
@cache.cached(key_prefix="all_reservations")
def get_reservations():
    print("🛠️ Fetching from DB (not cache)...")
    all_res = Reservation.query.all()
    return jsonify([{
        "id": r.id,
        "name": r.name,
        "phone": r.phone,
        "time": r.time,
        "date": r.date,
        "num_people": r.num_people,
        "message": r.message
    } for r in all_res])

# POST response
@app.route('/reservations', methods=['POST'])
def create_reservation():
    data = request.get_json()
    print("🔹 Received payload:", data)

    new_res = Reservation(
        name=data.get("name"),
        phone=data.get("phone"),
        time=data.get("time"),
        date=data.get("date"),
        num_people=data.get("num_people"),
        message=data.get("message")
    )
    db.session.add(new_res)
    db.session.commit()

    def send_webhook(reservation_data):
        n8n_webhook_url = "https://hearschdev.app.n8n.cloud/webhook-test/65fd7f20-afd0-48c9-a0f5-c698cf0d0ba6"
        try:
            requests.post(n8n_webhook_url, json=reservation_data, timeout=10)
            print("✅ Webhook sent successfully")
        except Exception as e:
            print("❌ Webhook failed:", e)

    webhook_payload = {
        "name": new_res.name,
        "email": data.get("email"),  # must come from frontend
        "phone": new_res.phone,
        "date": new_res.date,
        "time": new_res.time,
        "num_people": new_res.num_people,
        "message": new_res.message
    }

    Thread(target=send_webhook, args=(webhook_payload,)).start()

    return jsonify({"message": "Reservation emailed successfully!"}), 201

def create_app():
    with app.app_context():
        print("📦 Creating tables (if not exist)...")
        db.create_all()
        print("✅ Tables ready.")
    return app

if __name__ == '__main__':
    create_app()
    app.run(host='0.0.0.0', port=5000)
