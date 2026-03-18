import tkinter as tk
from tkinter import ttk


class MainWindow:
    """Main application window."""

    TITLE = "My Tkinter App"
    WIDTH = 900
    HEIGHT = 600

    def __init__(self, root: tk.Tk) -> None:
        self.root = root
        self._configure_root()
        self._build_ui()

    def _configure_root(self) -> None:
        self.root.title(self.TITLE)
        self.root.geometry(f"{self.WIDTH}x{self.HEIGHT}")
        self.root.resizable(True, True)

    def _build_ui(self) -> None:
        frame = ttk.Frame(self.root, padding=16)
        frame.pack(fill=tk.BOTH, expand=True)

        ttk.Label(frame, text=self.TITLE, font=("Helvetica", 18, "bold")).pack(pady=8)
        ttk.Label(frame, text="Build your UI here.").pack()
