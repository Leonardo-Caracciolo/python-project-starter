import streamlit as st

from utils.config import AppConfig

# ── Page config (must be first Streamlit call) ─────────────────────────────
st.set_page_config(
    page_title=AppConfig.APP_NAME,
    page_icon="🚀",
    layout="wide",
    initial_sidebar_state="expanded",
)


def main() -> None:
    st.title(AppConfig.APP_NAME)
    st.write("Welcome! Use the sidebar to navigate.")


if __name__ == "__main__":
    main()
