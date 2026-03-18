"""
Pydantic schemas (request / response DTOs).
Convention: <Entity>Create, <Entity>Read, <Entity>Update.
"""
from pydantic import BaseModel, ConfigDict


class BaseSchema(BaseModel):
    model_config = ConfigDict(from_attributes=True)
