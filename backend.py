import os
import json

from PySide6.QtCore import QObject, Slot

NOTES_DIR = "notes"
FAVORITES_FILE = "favorites.json"


class NotesBackend(QObject):

    def __init__(self):
        super().__init__()

        if not os.path.exists(NOTES_DIR):
            os.makedirs(NOTES_DIR)

        if not os.path.exists(FAVORITES_FILE):
            with open(FAVORITES_FILE, "w", encoding="utf-8") as file:
                json.dump([], file)

    @Slot(str, str)
    def saveNote(self, title, content):

        if not title.strip():
            return

        filename = os.path.join(
            NOTES_DIR,
            f"{title}.txt"
        )

        with open(filename, "w", encoding="utf-8") as file:
            file.write(content)

    @Slot(result='QVariantList')
    def getNotes(self):

        notes = []

        for file in os.listdir(NOTES_DIR):

            if file.endswith(".txt"):

                notes.append(
                    file.replace(".txt", "")
                )

        return sorted(notes)

    @Slot(str, result=str)
    def loadNote(self, title):

        filename = os.path.join(
            NOTES_DIR,
            f"{title}.txt"
        )

        if not os.path.exists(filename):
            return ""

        with open(filename, "r", encoding="utf-8") as file:
            return file.read()

    @Slot(str)
    def deleteNote(self, title):

        filename = os.path.join(
            NOTES_DIR,
            f"{title}.txt"
        )

        if os.path.exists(filename):
            os.remove(filename)

        with open(FAVORITES_FILE, "r", encoding="utf-8") as file:
            favorites = json.load(file)

        if title in favorites:
            favorites.remove(title)

        with open(FAVORITES_FILE, "w", encoding="utf-8") as file:
            json.dump(
                favorites,
                file,
                indent=4
            )

    @Slot(str)
    def toggleFavorite(self, title):

        if not title:
            return

        with open(FAVORITES_FILE, "r", encoding="utf-8") as file:
            favorites = json.load(file)

        if title in favorites:
            favorites.remove(title)
        else:
            favorites.append(title)

        with open(FAVORITES_FILE, "w", encoding="utf-8") as file:
            json.dump(
                favorites,
                file,
                indent=4
            )

    @Slot(result='QVariantList')
    def getFavorites(self):

        with open(FAVORITES_FILE, "r", encoding="utf-8") as file:
            favorites = json.load(file)

        return favorites

    @Slot(str, result=bool)
    def isFavorite(self, title):

        with open(FAVORITES_FILE, "r", encoding="utf-8") as file:
            favorites = json.load(file)

        return title in favorites 