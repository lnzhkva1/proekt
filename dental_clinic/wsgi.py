import sys
import os

# Добавляем текущую папку в пути Python
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Импортируем ваш Flask-объект (предполагается, что он называется app в файле app.py)
from app import app as application