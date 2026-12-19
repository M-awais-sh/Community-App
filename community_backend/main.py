from fastapi import FastAPI, Query
from database import get_connection

app = FastAPI()

@app.get("/")
def home():
    return {"message": "Welcome to the Community Backend!"}

from fastapi import HTTPException

@app.get("/members")
def get_all_members(community_id: int = Query(gt=0)):

    connection = None
    cursor = None

    try:
        connection = get_connection()
        cursor = connection.cursor()

        cursor.execute(
            """SELECT memberId, member_name, phone_number, monthly_donation, is_active, created_at
               FROM Members WHERE is_active = 1 AND community_id = ?""",
            (community_id,)
        )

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


@app.post("/addMember")
def add_member(member: dict):
    connection = None
    cursor = None

    try:
        name = member.get("name")
        phone = member.get("phone")
        monthly_donation = member.get("monthly_donation")
        community_id = member.get("community_id")

        # Validate required fields
        if not name or not phone or not community_id:
            raise HTTPException(
                status_code=400,
                detail="All fields are required"
            )

        # Validate monthly donation
        if type(monthly_donation) != int or monthly_donation < 0:
            raise HTTPException(
                status_code=400,
                detail="Invalid monthly donation amount"
            )

        connection = get_connection()
        cursor = connection.cursor()

        # Check if community exists
        cursor.execute(
            "SELECT community_id FROM Communities WHERE community_id = ?",
            (community_id,)
        )

        if cursor.fetchone() is None:
            raise HTTPException(
                status_code=404,
                detail="Community not found"
            )

        # Insert new member
        cursor.execute(
            """INSERT INTO Members
               (member_name, phone_number, monthly_donation, is_active, community_id)
               VALUES (?, ?, ?, ?, ?)""",
            (name, phone, monthly_donation, 1, community_id)
        )

        connection.commit()

        return {
            "message": "Member added successfully"
        }

    except HTTPException:
        raise

    except Exception as e:
        if connection is not None:
            connection.rollback()

        print("Add member failed:", type(e).__name__)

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

@app.post("/loginAdmin")
def admin_login(admin: dict):
    connection = None
    cursor = None

    try:
        email = admin.get("email")
        password = admin.get("password")

        # Validate input
        if not email or not password:
            raise HTTPException(
                status_code=400,
                detail="Email and password are required"
            )

        connection = get_connection()
        cursor = connection.cursor()

        # Retrieve admin and community information
        cursor.execute(
            """SELECT
                A.admin_id,
                A.full_name,
                A.email,
                A.password_hash,
                C.community_id,
                C.community_name
            FROM Admins A
            INNER JOIN Communities C
            ON A.admin_id = C.admin_id
            WHERE A.email = ?""",
            (email,)
        )

        result = cursor.fetchone()

        # Verify credentials
        if result is None or result[3] != password:
            raise HTTPException(
                status_code=401,
                detail="Invalid email or password"
            )

        return {
            "message": "Login successful",
            "admin": {
                "admin_id": result[0],
                "full_name": result[1],
                "email": result[2]
            },
            "community": {
                "community_id": result[4],
                "admin_id": result[0],
                "community_name": result[5]
            }
        }

    except HTTPException:
        raise

    except Exception as e:
        print("Login failed:", type(e).__name__)

        raise HTTPException(
            status_code=500,
            detail="Internal server error"
        )

    finally:
        if cursor is not None:
            cursor.close()

        if connection is not None:
            connection.close()
