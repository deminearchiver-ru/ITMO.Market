from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from src.database import get_db
from src.models import App, Category
from src.schemas import CategorySchema

router = APIRouter(
  prefix="/categories",
  tags=["Categories"],
)


@router.get("/", response_model=list[CategorySchema])
def get_categories(db: Session = Depends(get_db)) -> list[CategorySchema]:
  query = (
    select(Category, func.count(App.id))
    .outerjoin(App)
    .group_by(Category.id)
    .order_by(Category.name)
  )

  return [
    CategorySchema(id=category.id, name=category.name, slug=category.slug, apps_count=count)
    for category, count in db.execute(query)
  ]
