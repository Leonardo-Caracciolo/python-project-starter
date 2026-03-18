import os
from dataclasses import dataclass


@dataclass(frozen=True)
class AppConfig:
    APP_NAME: str = os.getenv("APP_NAME", "My Streamlit App")
    DEBUG: bool = os.getenv("DEBUG", "false").lower() == "true"
