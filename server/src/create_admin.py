from getpass import getpass

from database import engine, SessionLocal
from models import Base
from auth import Admin, hash_password
from sqlalchemy import select


Base.metadata.create_all(engine)

username = input("Username: ").strip()
password = getpass("Password: ")
password_confirm = getpass("Repeat password: ")

if not username or len(password) < 12:
  raise ValueError("Username required; password must be at least 12 characters")

if password != password_confirm:
  raise ValueError("Passwords do not match")

with SessionLocal() as db:
  if db.scalar(select(Admin).where(Admin.username == username)):
    raise ValueError("Admin already exists")

  db.add(Admin(
    username=username,
    password_hash=hash_password(password)
  ))
  db.commit()

print(f"Admin '{username}' created")