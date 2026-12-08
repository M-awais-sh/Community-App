from fastapi import FastAPI
from database import get_connection

app = FastAPI()

@app.get("/")
def home():
    return {"message": "Welcome to the Community Backend!"}

from fastapi import HTTPException

@app.get("/members")
def get_all_members():

    connection = None
    cursor = None

    try:
        connection = get_connection()
        cursor = connection.cursor()

        cursor.execute("SELECT * FROM Members WHERE is_active = 1")

        members = cursor.fetchall()

        members_list = []

        for member in members:
            m = {
                "member_id": member[0],
                "name": member[1],
                "phone": member[2],
                "monthly_donation": member[3],
                "is_active": member[4],
                "created_at": member[5]
            }

            members_list.append(m)

        return members_list

    except Exception as e:
        print("Exception:", e)

        raise HTTPException(
            status_code=500,
            detail="Internal server error"
        )

    finally:
        if cursor is not None:
            cursor.close()

        if connection is not None:
            connection.close()

    
@app.post("/registerAdmin")
def register_Admin(admin: dict):
    connection = None
    cursor = None

    try:
        name = admin.get("full_name")
        email = admin.get("email")
        password = admin.get("password")
        community = admin.get("community_name")

        # Validate input
        if not name or not email or not password or not community:
            raise HTTPException(
                status_code=400,
                detail="All fields are required"
            )

        connection = get_connection()
        cursor = connection.cursor()

        # Check if email already exists
        cursor.execute(
            "SELECT admin_id FROM Admins WHERE email = ?",
            (email,)
        )

        if cursor.fetchone() is not None:
            raise HTTPException(
                status_code=409,
                detail="Email already registered"
            )

        # Insert administrator and retrieve generated ID
        cursor.execute(
            """INSERT INTO Admins
               (full_name, email, password_hash)
               OUTPUT INSERTED.admin_id
               VALUES (?, ?, ?)""",
            (name, email, password)
        )

        admin_id = cursor.fetchone()[0]

        # Create community
        cursor.execute(
            """INSERT INTO Communities
               (admin_id, community_name)
               VALUES (?, ?)""",
            (admin_id, community)
        )

        connection.commit()

        return {
            "message": "Admin registered successfully"
        }

    except HTTPException:
        if connection is not None:
            connection.rollback()
        raise

    except Exception as e:
        if connection is not None:
            connection.rollback()

        print("Registration failed:", type(e).__name__)

        raise HTTPException(
            status_code=500,
            detail="Internal server error"
        )

    finally:
        if cursor is not None:
            cursor.close()

        if connection is not None:
            connection.close()