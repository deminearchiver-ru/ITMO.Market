import os
from datetime import datetime, timedelta, timezone

import jwt
from pwdlib import PasswordHash
from fastapi import HTTPException,Depends,APIRouter
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel
from sqlalchemy import select
from sqlalchemy.orm import Session

from models import Admin
from database import get_db
import secrets
from configs import BASE_DIR

BASE_DIR.mkdir(exist_ok=True)

SECRET_FILE=BASE_DIR/"jwt_secret"

if SECRET_FILE.exists():
  JWT_SECRET=SECRET_FILE.read_text().strip()
else:
  JWT_SECRET=secrets.token_urlsafe(64)
  SECRET_FILE.write_text(JWT_SECRET)

JWT_ALGORITHM = "HS256"
TOKEN_EXPIRE_MINUTES = 30

bearer = HTTPBearer()

password_hash = PasswordHash.recommended()

def hash_password(password: str) -> str:
  return password_hash.hash(password)

DUMMY_HASH=hash_password("dummy")

def verify_password(password: str, hashed: str) -> bool:
  return password_hash.verify(password, hashed)


def create_access_token(admin: Admin) -> str:
  now = datetime.now(timezone.utc)

  payload = {
    "sub": str(admin.id),
    "iat": now,
    "exp": now + timedelta(minutes=TOKEN_EXPIRE_MINUTES)
  }

  return jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)

def get_current_admin(
  credentials: HTTPAuthorizationCredentials = Depends(bearer),
  db: Session = Depends(get_db)
) -> Admin:
  try:
    payload = jwt.decode(
      credentials.credentials,
      JWT_SECRET,
      algorithms=[JWT_ALGORITHM],
      options={"require":["exp","sub"]}
    )
    admin_id = int(payload["sub"])
  except (jwt.InvalidTokenError, KeyError, ValueError):
    raise HTTPException(401, "Invalid or expired token")

  admin = db.get(Admin, admin_id)

  if admin is None or not admin.is_active:
    raise HTTPException(401, "Admin not found or inactive")

  return admin

class LoginRequest(BaseModel):
  username: str
  password: str


class TokenResponse(BaseModel):
  access_token: str
  token_type: str = "bearer"
  expires_in: int

router=APIRouter(
  prefix="/auth",
  tags=["Authentication"]
)

@router.post("/login", response_model=TokenResponse)
def login(data: LoginRequest, db: Session = Depends(get_db)):
  admin = db.scalar(
    select(Admin).where(Admin.username == data.username)
  )

  hashed=admin.password_hash if admin else DUMMY_HASH
  if not verify_password(data.password,hashed) or admin is None:
    raise HTTPException(401, "Invalid username or password")

  if not admin.is_active:
    raise HTTPException(403, "Account is disabled")

  return TokenResponse(
    access_token=create_access_token(admin),
    expires_in=TOKEN_EXPIRE_MINUTES * 60
  )