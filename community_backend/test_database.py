from database import get_connection

try:
    connection = get_connection()
    print("connected sucessfully")

    cursor = connection.cursor()
    cursor.execute("SELECT * FROM members")
    members = cursor.fetchall()

    if len(members) > 0:
        for member in members:
            print(member)
    else:
        print("No members found in the database.")
    
    cursor.close()
    connection.close()
except Exception as ex:
    print("exception: ",ex)

