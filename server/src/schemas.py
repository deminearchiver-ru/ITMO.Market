from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class CategorySchema(BaseModel):
  model_config = ConfigDict(from_attributes=True)

  id: UUID
  name: str
  slug: str
  apps_count: int


class AppCreate(BaseModel):
  name: str = Field(min_length=1, max_length=160)
  description_short: str
  description_full: str
  age_rating: int = Field(ge=0, le=18)
  category_id: UUID
  developer: str
  package_name: str


class AppUpdate(BaseModel):
  name: str | None = None
  description_short: str | None = None
  description_full: str | None = None
  age_rating: int | None = Field(default=None, ge=0, le=18)
  category_id: UUID | None = None
  developer: str | None = None


class AppSchema(BaseModel):
  model_config = ConfigDict(from_attributes=True)

  id: UUID
  name: str
  description_short: str
  description_full: str
  age_rating: int
  category_id: UUID
  developer: str
  package_name: str


class AppList(BaseModel):
  items: list[AppSchema]
  total: int
  limit: int
  offset: int
  end: bool


class AppBuildSchema(BaseModel):
  model_config = ConfigDict(from_attributes=True)

  id: UUID
  app_id: UUID

  version_name: str
  version_code: int
  architecture: str

  filename: str
  size: int

  created_at: datetime


class AppBuildList(BaseModel):
  items: list[AppBuildSchema]
  total: int
  limit: int
  offset: int
  end: bool
