import mysql.connector
from flask import g

def get_db():
    if "db" not in g:
        g.db = mysql.connector.connect(
            host="localhost",
            user="root",
            password="root",  # ❗ MUST NOT be empty
            database="AIVirtualFashionStylist",
            auth_plugin="mysql_native_password"
        )
    return g.db


UPLOAD_FOLDER = "static/"
ALLOWED_EXTENSIONS = {"png", "jpg", "jpeg"}