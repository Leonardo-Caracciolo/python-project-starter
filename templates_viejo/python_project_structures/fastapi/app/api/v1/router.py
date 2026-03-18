from fastapi import APIRouter

from app.api.v1.routes import health

api_router = APIRouter()

# Register route groups here
api_router.include_router(health.router, prefix="/health", tags=["health"])
