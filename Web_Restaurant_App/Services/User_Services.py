from datetime import datetime
from Database.database import get_db
import config
import hashlib


class UserServices:
    @staticmethod
    def addUser(firstName,lastName,email,phoneNumber,password,id_address=None):
        db = get_db()
        hashed_password = hashlib.sha256(f'{password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        db.execute(
            'INSERT INTO customer (first_Name, last_Name,email, password,phone_number, id_address) '
            'VALUES (?, ?, ?, ?, ?, ?)',[firstName,lastName,email,hashed_password,phoneNumber,id_address]
        )
        db.commit()
        db.close()

    @staticmethod
    def addUserDelivery(firstName, lastName, email, phoneNumber, password, id_address=None, id_userType = 4):
        db = get_db()
        hashed_password = hashlib.sha256(f'{password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        db.execute(
            'INSERT INTO customer (first_Name, last_Name,email, password,phone_number, id_address, id_userType) '
            'VALUES (?, ?, ?, ?, ?, ?,?)', [firstName, lastName, email, hashed_password, phoneNumber, id_address, id_userType]
        )
        db.commit()
        db.close()

    @staticmethod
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
    def get_customer_info_by_email(email):
        db = get_db()
        result = db.execute(
            'SELECT id_customer, id_userType FROM Customer WHERE email = ?',
            [email],
        ).fetchone()

        if result:
            return {'id_customer': result['id_customer'], 'id_userType': result['id_userType']}
        else:
            return None

    @staticmethod
    def inputControl(email, phone):
        db = get_db()
        existing = db.execute("SELECT * FROM Customer WHERE email=? OR phone_number=?", [email, phone]).fetchall()

        if existing:
            return 1
        return 0

    @staticmethod
    def getUser(email,password):
        db = get_db()
        hashed_password = hashlib.sha256(f'{password}{config.PASSWORD_SALT}'.encode()).hexdigest()

        user = db.execute("SELECT * FROM Customer WHERE email=? AND password=?", [email, hashed_password]).fetchone()
        if user:
            return user
        return None

    @staticmethod
    def getIdUser(email):
        db = get_db()
        id_customer = db.execute("SELECT id_customer FROM Customer WHERE email=?", [email]).fetchone()
        if id_customer:
            return id_customer[0]
        return None

    @staticmethod
    def getName(email):
        db = get_db()
        name = db.execute("SELECT first_Name FROM Customer WHERE email=?", [email]).fetchone()
        if name:
            return name[0]
        return None

    @staticmethod
    def addIntoBasket(id_User, id_Food, id_Restaurant, prize):
        db = get_db()
        db.execute(
            'INSERT INTO orderMenu (prize,id_customers,id_menu_orderMenu,id_restaurant)'
            'VALUES (?, ?, ?, ?)', [prize, id_User, id_Food,id_Restaurant]
        )
        db.commit()


    @staticmethod
    def getUsersBasket(id_User):
        db = get_db()
        basket = db.execute("SELECT * FROM orderMenu JOIN menu ON id_menu_orderMenu=id_menu WHERE id_customers=? AND ordered is null ", [id_User]).fetchall()
        if basket:
            count=db.execute("SELECT id_customers, SUM(orderMenu.prize) as sucet "
                         "FROM orderMenu JOIN menu ON id_menu_orderMenu=id_menu "
                         "WHERE id_customers=? AND ordered is null  GROUP BY(id_customers)", [id_User]).fetchone()
        else:
            count=0

        if basket:
            return basket, count
        return None

    @staticmethod
    def removeFromBasket(id_order):
        db = get_db()
        db.execute("DELETE FROM orderMenu WHERE id_order=?", [id_order]).fetchall()
        db.commit()

    @staticmethod
    def getAssignedRestaurantID(id_customer):
        user = UserServices.query.filter_by(id=id_customer).first()

        if user and user.assigned_restaurant:
            return user.assigned_restaurant.id
        else:
            return None

    @staticmethod
    def getMenuForAssignedRestaurant(user_id):
        db = get_db()
        restaurant_id = UserServices.getAssignedRestaurantID(user_id)
        if restaurant_id is not None:
            menus = db.execute("SELECT * FROM menu WHERE restaurant_id_restaurant=?", [restaurant_id]).fetchall()
            db.close()
            return menus
        else:
            return None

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
    def getDeliveries():
        db = get_db()
        deliveries = db.execute(
            'SELECT orderMenu.id_customers, orderMenu.id_time,Customer.first_Name as customer_name, azz.town as customer_town, azz.street as customer_street, azz.building_number as customer_building_number,  asz.town as restaurant_town, asz.street as restaurant_street, asz.building_number as restaurant_building_number, SUM(orderMenu.prize) as total_prize FROM orderMenu ' 
            'JOIN Restaurant ON orderMenu.id_restaurant = Restaurant.id_restaurant '
            'JOIN Address asz ON Restaurant.id_address = asz.id_address '
            'JOIN Customer ON orderMenu.id_customers = Customer.id_customer '
            'JOIN Address azz ON Customer.id_address = azz.id_address '
            'WHERE orderMenu.ordered = 1 and orderMenu.delivery_staff_id_stuff is NULL '
            'GROUP BY orderMenu.id_time, Customer.first_Name, azz.town, azz.street, azz.building_number'
        ).fetchall()
        return deliveries

    @staticmethod
    def getMyDeliveries(delivery_staff_id_stuff):
        db = get_db()
        deliveries = db.execute(
            'SELECT orderMenu.id_customers, orderMenu.id_time,Customer.first_Name as customer_name, azz.town as customer_town, azz.street as customer_street, azz.building_number as customer_building_number,  asz.town as restaurant_town, asz.street as restaurant_street, asz.building_number as restaurant_building_number, SUM(orderMenu.prize) as total_prize FROM orderMenu '
            'JOIN Restaurant ON orderMenu.id_restaurant = Restaurant.id_restaurant '
            'JOIN Address asz ON Restaurant.id_address = asz.id_address '
            'JOIN Customer ON orderMenu.id_customers = Customer.id_customer '
            'JOIN Address azz ON Customer.id_address = azz.id_address '
            'WHERE orderMenu.ordered = 1 AND orderMenu.delivered is NULL '
            'AND orderMenu.delivery_staff_id_stuff = ? ' 
            'GROUP BY orderMenu.id_time, Customer.first_Name, azz.town, azz.street, azz.building_number',
            [delivery_staff_id_stuff]
        ).fetchall()
        return deliveries

    @staticmethod
    def getNeewFood( name, prize, start_time,end_time,img,restaurant_id_restaurant):
        db = get_db()
        db.execute(
            'INSERT INTO menu (name, prize, start_time,end_time, img, restaurant_id_restaurant)'
            'VALUES (?, ?, ?, ?,?,?)', [name, prize, start_time,end_time, img, restaurant_id_restaurant]
        )

    @staticmethod
    def remove_user(first_name, email, phone_number):
        db = get_db()
        query = "DELETE FROM Customer WHERE first_name = ? AND email = ? AND phone_number = ?"
        db.execute(query, [first_name, email, phone_number])
        db.commit()

    @staticmethod
    def user_exists(first_name, email, phone_number):
        db = get_db()
        query = "SELECT COUNT(*) FROM Customer WHERE first_name = ? AND email = ? AND phone_number = ?"
        result = db.execute(query, [first_name, email, phone_number]).fetchone()
        return result[0] > 0

    @staticmethod
    def addAddress(town, street, number, postcode, id_User):
        db = get_db()
        db.execute(
            'INSERT INTO Address (town, street,building_number, postcode)'
            'VALUES (?, ?, ?, ?)', [town, street, number, postcode]
        )
        db.commit()
        id_address=db.execute(
                    'SELECT id_address FROM Address '
                    'WHERE town=? AND street=? AND building_number=? AND postcode=?'
                    ,[town, street, number, postcode]
                ).fetchone()
        db.execute(
           'UPDATE Customer '
            'SET id_address = ? '
            'WHERE id_customer=?',
            [id_address[0], id_User]
        )
        db.commit()

    @staticmethod
    def get_User_By_id(id):
        db = get_db()
        user = db.execute("SELECT * FROM Customer WHERE id_customer=?", [id]).fetchone()
        if user:
            return user
        return None

    @staticmethod
    def Ordered(user_id):
        db = get_db()
        db.execute(
            'UPDATE orderMenu '
            'SET ordered = 1, id_time = CURRENT_TIMESTAMP '
            'WHERE id_customers = ? AND id_time IS NULL',
            [user_id]
        )
        db.commit()

    @staticmethod
    def Delivered(id_user, id_time):
        db = get_db()
        db.execute(
            'UPDATE orderMenu '
            'SET delivered = 1 '
            'WHERE delivery_staff_id_stuff = ? AND id_time =?',
            [id_user,id_time]
        )
        db.commit()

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
    def takeOrder(user_id, id_time):
            db = get_db()
            db.execute(
            'UPDATE orderMenu '
            'SET delivery_staff_id_stuff = ? '
            'WHERE ordered = 1 AND delivery_staff_id_stuff IS NULL AND id_time = ?',
            [user_id, id_time]
            )

            db.commit()
            db.close()

    @staticmethod
    def deleteOrder(id_time):
        db = get_db()
        db.execute(
            'DELETE from orderMenu '
            'WHERE ordered = 1 AND delivery_staff_id_stuff IS NULL AND id_time = ?',
            [id_time]
        )
        db.commit()
        db.close()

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
            return 0

    @staticmethod
    def total_completed_orders():
        db = get_db()
        total_completed_orders = db.execute(
            'SELECT COUNT(delivered) FROM orderMenu '
            'WHERE delivered = 1'
        ).fetchone()
        if total_completed_orders is not None:
            return total_completed_orders[0]
        else:
            return 0

    @staticmethod
    def changePassword(email, old_password, new_password):
        db = get_db()
        old_pass = hashlib.sha256(f'{old_password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        new_pass = hashlib.sha256(f'{new_password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        if old_pass!=new_pass:
            db.execute(
                'UPDATE Customer '
                'SET password = ? '
                'WHERE password = ? AND email = ?',
                [new_pass, old_pass, email]
            )
            db.commit()
            db.close()




    @staticmethod
    def idAddressByIdUser(id_user):
        db = get_db()
        id_address = db.execute(
            'SELECT id_address FROM customer '
            'WHERE id_customer = ?', [id_user]
        ).fetchone()
        if id_address is not None:
            return id_address[0]
        else:
            return 0

    @staticmethod
    def addNewAddressCustomer(id_user,id_address):
        db = get_db()

        db.execute(
            'INSERT INTO Customer_Address (id_customer, id_address) '
            'VALUES (?, ?)', [id_user, id_address]

        )
        db.commit()

    @staticmethod
    def gwtHashedPass(id_user):
        db = get_db()
        password = db.execute(
            'SELECT password FROM customer '
            'WHERE id_customer = ?', [id_user]
        ).fetchone()
        if password is not None:
            return password[0]
        else:
            return 0
