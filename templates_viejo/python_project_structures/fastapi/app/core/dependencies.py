"""
Shared FastAPI dependencies (DB sessions, current user, pagination, etc.).
"""
from typing import Annotated

from fastapi import Depends, HTTPException, status


# ── Example: pagination dependency ────────────────────────────────────────────

class PaginationParams:
    def __init__(self, skip: int = 0, limit: int = 100):
        self.skip = skip
        self.limit = limit


Pagination = Annotated[PaginationParams, Depends(PaginationParams)]
