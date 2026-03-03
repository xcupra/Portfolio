from Database.database import get_db
import hashlib
import config
from Services.User_Services import UserServices


class RestaurantService:
    @staticmethod
    def get_all():
        db = get_db()
        return db.execute("SELECT * FROM Restaurant").fetchall()

    @staticmethod
    def get_by_id(id: int):
        db = get_db()
        return db.execute("SELECT * FROM menu WHERE restaurant_id_restaurant = ?", [id]).fetchall()

    @staticmethod
    def get_by_user_id(id_customer: int):
        db = get_db()
        query = """
                SELECT id_restaurant, name_of_restaurant, image
                FROM Restaurant
                WHERE id_customer = ?
                """
        return db.execute(query, [id_customer]).fetchall()

    @staticmethod
    def get_Filter(restaurant_name):
        db = get_db()
        query = "SELECT * FROM Restaurant WHERE name_of_restaurant LIKE ? || '%'"
        return db.execute(query, [restaurant_name]).fetchall()

    """@staticmethod
    def addNewFood(name, prize, start_time, end_time, image, restaurant_id_restaurant):
        db = get_db()
        db.execute(
            'INSERT INTO menu (name, prize, start_time, end_time, image, restaurant_id_restaurant) '
            'VALUES (?, ?, ?, ?, ?, ?)',
            [name, prize, start_time, end_time, image, restaurant_id_restaurant]
        )
        db.commit()
        db.close()
        

    @staticmethod
    def addUserRest(firstName, lastName, email, phoneNumber, password, id_address=None, id_userType=3):
        db = get_db()
        hashed_password = hashlib.sha256(f'{password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        db.execute(
            'INSERT INTO customer (first_Name, last_Name,email, password,phone_number, id_address, id_userType) '
            'VALUES (?, ?, ?, ?, ?, ?,?)',
            [firstName, lastName, email, hashed_password, phoneNumber, id_address, id_userType]
        )
        db.commit()
        db.close()
    

        @staticmethod
        def addNewRestaurant(name_of_restaurant, image, email):
            customer_info = UserServices.get_customer_info_by_email(email)

            if customer_info and customer_info['id_userType'] == 3:
                db = get_db()
                db.execute(
                    'INSERT INTO Restaurant (name_of_restaurant, image, id_customer) '
                    'VALUES (?, ?, ?)',
                    [name_of_restaurant, image, customer_info['id_customer']],
                )
                db.commit()
                restaurant_id = db.execute('SELECT last_insert_rowid()').fetchone()[0]
                db.close()
                return restaurant_id
            else:
                return None
        

    @staticmethod
    def getAssignedRestaurantID(id_customer):
        user = RestaurantService.query.filter_by(id=id_customer).first()

        if user and user.assigned_restaurant:
            return user.assigned_restaurant.id
        else:
            return None

        @staticmethod
        def getMenuForAssignedRestaurant(user_id):
            db = get_db()
            restaurant_id = RestaurantService.getAssignedRestaurantID(user_id)
            if restaurant_id is not None:
                menus = db.execute("SELECT * FROM menu WHERE restaurant_id_restaurant=?", [restaurant_id]).fetchall()
                db.close()
                return menus
            else:
                return None

        @staticmethod
        def getNeewFood(name, prize, start_time, end_time, img, restaurant_id_restaurant):
            db = get_db()
            db.execute(
                'INSERT INTO menu (name, prize, start_time,end_time, img, restaurant_id_restaurant)'
                'VALUES (?, ?, ?, ?,?,?)', [name, prize, start_time, end_time, img, restaurant_id_restaurant]
            )
            """

