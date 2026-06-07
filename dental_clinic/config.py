class Config:
    SECRET_KEY = 'supersecretkey2026'  # можно изменить на любой сложный текст

    DB_USER = 'lnzhkva$user'  # замените
    DB_PASSWORD = 'Gonefludd17'  # замените
    DB_HOST = 'mysql-lnzhkva.alwaysdata.net'  # замените
    DB_NAME = 'lnzhkva$clinic'  # замените

    SQLALCHEMY_DATABASE_URI = f'mysql+pymysql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}/{DB_NAME}'
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    MAIL_ENABLED = False