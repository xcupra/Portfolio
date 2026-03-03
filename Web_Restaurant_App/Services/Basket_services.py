"""from Database.database import get_db

class BasketService:
    @staticmethod
    def addIntoBasket(id_User, id_Food, id_Restaurant, prize):
        db = get_db()
        db.execute(
            'INSERT INTO orderMenu (prize,id_customers,id_menu_orderMenu,id_restaurant)'
            'VALUES (?, ?, ?, ?)', [prize, id_User, id_Food ,id_Restaurant]
        )
        db.commit()

    @staticmethod
    def getUsersBasket(id_User):
        db = get_db()
        basket = db.execute(
            "SELECT * FROM orderMenu JOIN menu ON id_menu_orderMenu=id_menu WHERE id_customers=? AND ordered is null ",
            [id_User]).fetchall()
        if basket:
            count = db.execute("SELECT id_customers, SUM(orderMenu.prize) as sucet "
                                "FROM orderMenu JOIN menu ON id_menu_orderMenu=id_menu "
                                "WHERE id_customers=? AND ordered is null  GROUP BY(id_customers)",
                                [id_User]).fetchone()
        else:
            count = 0

        if basket:
            return basket, count
        return None

    @staticmethod
    def removeFromBasket(id_order):
        db = get_db()
        db.execute("DELETE FROM orderMenu WHERE id_order=?", [id_order]).fetchall()
        db.commit()"""