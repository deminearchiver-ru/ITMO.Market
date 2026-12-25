from datetime import UTC, datetime
from uuid import UUID, uuid4

from sqlalchemy import (
  Boolean,
  DateTime,
  ForeignKey,
  Index,
  Integer,
  LargeBinary,
  String,
  UniqueConstraint,
  Uuid,
)
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column, relationship


class Base(DeclarativeBase):
  pass


class Category(Base):
  __tablename__ = "categories"

  id: Mapped[UUID] = mapped_column(Uuid, primary_key=True, default=uuid4)
  name: Mapped[str] = mapped_column(String(64), nullable=False)
  slug: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)

  apps: Mapped[list[App]] = relationship(back_populates="category")


class App(Base):
  __tablename__ = "apps"

  id: Mapped[UUID] = mapped_column(Uuid, primary_key=True, default=uuid4)
  name: Mapped[str] = mapped_column(String(128), nullable=False)
  developer: Mapped[str] = mapped_column(String(128), nullable=False)
  description_short: Mapped[str] = mapped_column(String, nullable=False)
  description_full: Mapped[str] = mapped_column(String, nullable=False)
  age_rating: Mapped[int] = mapped_column(Integer, nullable=False, default=0)
  package_name: Mapped[str] = mapped_column(String(128), nullable=False, unique=True)
  category_id: Mapped[UUID] = mapped_column(Uuid, ForeignKey("categories.id"), nullable=False)

  created_at: Mapped[datetime] = mapped_column(
    DateTime(timezone=True), default=lambda: datetime.now(UTC), nullable=False
  )

  category: Mapped[Category] = relationship(back_populates="apps")
  builds: Mapped[list[AppBuild]] = relationship(back_populates="app", cascade="all, delete-orphan")
  embedding: Mapped[AppEmbedding | None] = relationship(
    back_populates="app", cascade="all, delete-orphan", uselist=False
  )


class AppBuild(Base):
  __tablename__ = "app_builds"

  id: Mapped[UUID] = mapped_column(Uuid, primary_key=True, default=uuid4)
  app_id: Mapped[UUID] = mapped_column(
    Uuid, ForeignKey("apps.id", ondelete="CASCADE"), nullable=False
  )

  version_name: Mapped[str] = mapped_column(String(64), nullable=False)
  version_code: Mapped[int] = mapped_column(Integer, nullable=False)
  architecture: Mapped[str] = mapped_column(String(32), nullable=False)

  filename: Mapped[str] = mapped_column(String(255), nullable=False)
  size: Mapped[int] = mapped_column(Integer, nullable=False)

  created_at: Mapped[datetime] = mapped_column(
    DateTime(timezone=True), default=lambda: datetime.now(UTC), nullable=False
  )

  app: Mapped[App] = relationship(back_populates="builds")

  __table_args__ = (
    UniqueConstraint("app_id", "architecture", "version_code", name="uq_app_build_version"),
    Index("ix_app_build_lookup", "app_id", "architecture", "version_code"),
  )


class AppEmbedding(Base):
  __tablename__ = "app_embeddings"

  app_id: Mapped[UUID] = mapped_column(
    Uuid, ForeignKey("apps.id", ondelete="CASCADE"), primary_key=True
  )
  model_id: Mapped[str] = mapped_column(String(255), nullable=False, index=True)
  fingerprint: Mapped[str] = mapped_column(String(64), nullable=False)
  embedding: Mapped[bytes] = mapped_column(LargeBinary, nullable=False)

  app: Mapped[App] = relationship(back_populates="embedding")


class Admin(Base):
  __tablename__ = "admins"

  id: Mapped[UUID] = mapped_column(Uuid, primary_key=True, default=uuid4)
  username: Mapped[str] = mapped_column(String(64), unique=True, nullable=False)
  password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
  is_active: Mapped[bool] = mapped_column(Boolean, default=True, nullable=False)
