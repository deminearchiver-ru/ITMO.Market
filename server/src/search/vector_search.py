import logging
from functools import lru_cache
from hashlib import sha256

import numpy as np
import onnxruntime as ort
from huggingface_hub import hf_hub_download
from sqlalchemy import func, select
from sqlalchemy.orm import Session
from tokenizers import CompiledTokenizer, Tokenizer, Truncation

from ..models import App, AppEmbedding, Category
from ..schemas import AppList, AppSchema

REPO = "lmo3/multilingual-e5-large-instruct"
REV = "2fb4c8658700080477e2f5fcf864bbe83ed1ed26"

MODEL_ID = REPO + "@" + REV + ":mean512-v2"

INSTRUCTION = (
  "Given a mobile app store search query, retrieve relevant applications "
  "that match the user intent and functionality"
)

MAX_DISTANCE = 0.160
MAX_RELATIVE_GAP = 0.025


@lru_cache(maxsize=1)
def load_model() -> tuple[CompiledTokenizer, ort.InferenceSession]:
  tokenizer = Tokenizer.from_file(
    hf_hub_download(
      REPO,
      "tokenizer.json",
      revision=REV,
    )
  )

  tokenizer.truncation = Truncation(max_length=512)
  compiled_tokenizer = tokenizer.compile()

  model = ort.InferenceSession(
    hf_hub_download(
      REPO,
      "onnx/model_quantized.onnx",
      revision=REV,
    ),
    providers=["CPUExecutionProvider"],
  )

  return compiled_tokenizer, model


def get_embedding(text: str) -> bytes:
  tokenizer, model = load_model()

  tokens = tokenizer.encode(text)

  mask = np.array([tokens.attention_mask], dtype=np.int64)

  values = {
    "input_ids": np.array([tokens.ids], dtype=np.int64),
    "attention_mask": mask,
    "token_type_ids": np.array([tokens.type_ids], dtype=np.int64),
  }

  inputs = {item.name: values[item.name] for item in model.get_inputs()}

  hidden = np.asarray(model.run(None, inputs)[0])

  vector = hidden[0][mask[0] != 0].mean(axis=0)

  if vector.shape != (1024,):
    raise ValueError("Unexpected embedding size")

  norm = np.linalg.norm(vector)

  if not np.isfinite(norm) or norm == 0:
    raise ValueError("Invalid embedding")

  vector = vector / norm

  return vector.astype("<f4").tobytes()


def sync_embedding(db: Session, app: App) -> bool:
  text = f"{app.name}\n{app.description_short}\n{app.description_full}"

  fingerprint = sha256(text.encode("utf-8")).hexdigest()

  row = db.get(AppEmbedding, app.id)

  if row and row.model_id == MODEL_ID and row.fingerprint == fingerprint:
    return False

  embedding = get_embedding(text)

  if row is None:
    db.add(
      AppEmbedding(
        app_id=app.id,
        model_id=MODEL_ID,
        fingerprint=fingerprint,
        embedding=embedding,
      )
    )
  else:
    row.model_id = MODEL_ID
    row.fingerprint = fingerprint
    row.embedding = embedding

  return True


def search_apps(
  db: Session,
  search: str,
  category: str | None,
  limit: int,
  offset: int,
) -> AppList:
  search_text = f"Instruct: {INSTRUCTION}\nQuery: {search.strip()}"
  vector = get_embedding(search_text)
  distance = func.vec_distance_cosine(AppEmbedding.embedding, vector)

  base_query = (
    select(App)
    .join(AppEmbedding, AppEmbedding.app_id == App.id)
    .where(AppEmbedding.model_id == MODEL_ID)
  )
  best_query = (
    select(func.min(distance))
    .select_from(App)
    .join(AppEmbedding, AppEmbedding.app_id == App.id)
    .where(AppEmbedding.model_id == MODEL_ID)
  )

  if category:
    base_query = base_query.join(App.category).where(Category.slug == category)
    best_query = best_query.join(App.category).where(Category.slug == category)

  best_distance = db.scalar(best_query)
  if best_distance is None or best_distance > MAX_DISTANCE:
    return AppList(items=[], total=0, limit=limit, offset=offset, end=True)

  cutoff = min(MAX_DISTANCE, float(best_distance) + MAX_RELATIVE_GAP)
  filtered_query = base_query.where(distance <= cutoff)

  total = db.scalar(select(func.count()).select_from(filtered_query.subquery())) or 0

  items: list[App] = []
  if offset < total:
    items = list(
      db.scalars(filtered_query.order_by(distance.asc(), App.id).limit(limit).offset(offset))
    )

  return AppList(
    items=[AppSchema.model_validate(item) for item in items],
    total=total,
    limit=limit,
    offset=offset,
    end=offset + limit >= total,
  )


def main() -> None:
  from ..database import SessionLocal, init_db

  init_db()

  with SessionLocal() as db:
    count = 0

    for app in db.scalars(select(App)).yield_per(100):
      count += sync_embedding(db, app)
      db.flush()

    db.commit()

  logging.basicConfig(level=logging.INFO, format="%(message)s")
  logging.info("Embeddings updated: %d", count)


if __name__ == "__main__":
  main()
