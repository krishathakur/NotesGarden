import sys

from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from backend import NotesBackend

app = QGuiApplication(sys.argv)

engine = QQmlApplicationEngine()

backend = NotesBackend()

engine.rootContext().setContextProperty(
    "backend",
    backend
)

engine.load("Main.qml")

if not engine.rootObjects():
    sys.exit(-1)

sys.exit(app.exec())