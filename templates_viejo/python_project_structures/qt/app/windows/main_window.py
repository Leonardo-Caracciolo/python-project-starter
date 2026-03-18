from PyQt6.QtCore import Qt
from PyQt6.QtWidgets import QLabel, QMainWindow, QStatusBar, QToolBar, QVBoxLayout, QWidget

from app.utils.constants import APP_NAME, APP_VERSION


class MainWindow(QMainWindow):
    """Main application window."""

    def __init__(self) -> None:
        super().__init__()
        self._configure_window()
        self._build_ui()

    def _configure_window(self) -> None:
        self.setWindowTitle(f"{APP_NAME} v{APP_VERSION}")
        self.setMinimumSize(900, 600)

    def _build_ui(self) -> None:
        central = QWidget()
        self.setCentralWidget(central)

        layout = QVBoxLayout(central)
        layout.setContentsMargins(16, 16, 16, 16)

        label = QLabel(f"Welcome to {APP_NAME}")
        label.setAlignment(Qt.AlignmentFlag.AlignCenter)
        layout.addWidget(label)

        self.setStatusBar(QStatusBar())
        self.statusBar().showMessage("Ready")
