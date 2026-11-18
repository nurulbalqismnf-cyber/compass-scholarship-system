from fastapi import FastAPI
from sqlalchemy import create_engine, text

# This URL connects exactly to your local XAMPP MySQL database
DATABASE_URL = "mysql+pymysql://root:@localhost:3306/compass_db"

# Initialize the database engine and the FastAPI application
engine = create_engine(DATABASE_URL)
app = FastAPI(title="Compass Scholarship API")

@app.get("/")
def test_db_connection():
    try:
        # Attempt to open a connection to MySQL
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))
            return {
                "status": "Success!", 
                "message": "Compass API is running and officially connected to your MySQL database."
            }
    except Exception as e:
        return {
            "status": "Failed", 
            "message": f"Could not connect to database: {str(e)}"
        }