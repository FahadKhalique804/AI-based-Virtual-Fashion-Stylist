import jwt
import datetime
from passlib.hash import bcrypt
from config.config import JWT_SECRET, JWT_ALGORITHM, JWT_EXPIRES_SECONDS

def hash_password(plain):
    return bcrypt.hash(plain)

def verify_password(plain, hashed):
    try:
        return bcrypt.verify(plain, hashed)
    except Exception:
        return False

def create_jwt(payload: dict):
    payload_copy = payload.copy()
    payload_copy["exp"] = datetime.datetime.utcnow() + datetime.timedelta(seconds=JWT_EXPIRES_SECONDS)
    token = jwt.encode(payload_copy, JWT_SECRET, algorithm=JWT_ALGORITHM)
    return token

def decode_jwt(token: str):
    try:
        data = jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])
        return data
    except Exception:
        return None
