"""from Database.database import get_db
from datetime import datetime

class AdminService:
    @staticmethod
    def removeRestaurant(id_restaurant):
        db = get_db()
        id_customer = db.execute(
            'SELECT id_customer FROM Restaurant WHERE id_restaurant = ?',
            [id_restaurant]
        ).fetchone()['id_customer']

        db.execute(
            'DELETE FROM menu WHERE restaurant_id_restaurant = ?',
            [id_restaurant]
        )

        db.execute(
            'DELETE FROM Restaurant WHERE id_restaurant = ?',
            [id_restaurant]
        )


        db.execute(
            'DELETE FROM Customer WHERE id_customer = ?',
            [id_customer]
        )
        db.commit()
        db.close()

    @staticmethod
    def getUserType(user_id):
        db = get_db()
        try:
            user = db.execute("SELECT id_userType FROM Customer WHERE id_customer=?", [user_id]).fetchone()
            if user:
                return user['id_userType']
            else:
                return None
        except Exception as e:
            print(f"Error in getUserType: {e}")
            return None

    @staticmethod
    def remove_user(first_name, email, phone_number):
        db = get_db()
        query = "DELETE FROM Customer WHERE first_name = ? AND email = ? AND phone_number = ?"
        db.execute(query, [first_name, email, phone_number])
        db.commit()

    @staticmethod
    def total_sales():
        db = get_db()
        total_sales_result = db.execute(
            'SELECT sum(prize) FROM orderMenu '
            'WHERE ordered = 1 AND delivered = 1'
        ).fetchone()

        if total_sales_result is not None:
            return total_sales_result[0]
        else:
            return 0

    @staticmethod
    def total_restaurants():
        db = get_db()
        total_restaurants = db.execute(
            'SELECT COUNT(*) FROM restaurant'
        ).fetchone()

        if total_restaurants is not None:
            return total_restaurants[0]
        else:
            return 0"""
