
from fastapi import FastAPI

from app.core.database import Base, engine
from app.models import models

app = FastAPI(
    title="BANKSHIELD AI",
    description="Mini-banque fictive et plateforme de cyber-résilience",
    version="1.0.0"
)

Base.metadata.create_all(bind=engine)


@app.get("/")
def home():
    return {
        "application": "BANKSHIELD AI",
        "message": "Mini-banque opérationnelle"
    }


@app.get("/health")
def health():
    return {
        "status": "online",
        "database": "connected"
    }
