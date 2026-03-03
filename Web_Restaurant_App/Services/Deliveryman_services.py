"""from Database.database import get_db
from datetime import datetime
import hashlib
import config
class DeliverymanService:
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
    def Delivered(id_user, id_time):
        db = get_db()
        db.execute(
            'UPDATE orderMenu '
            'SET delivered = 1 '
            'WHERE delivery_staff_id_stuff = ? AND id_time =?',
            [id_user, id_time]
        )
        db.commit()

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
        db.close()"""