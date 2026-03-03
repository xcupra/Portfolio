from Database.database import get_db
class MenuService:
    @staticmethod
    def get_all(id):
        db = get_db()
        return db.execute("SELECT * FROM menu WHERE restaurant_id_restaurant=?",[id]).fetchall()

    @staticmethod
    def get_Filter(menu_name,id_restaurant):
        db = get_db()
        query = "SELECT * FROM menu WHERE name LIKE ? || '%' and restaurant_id_restaurant=?"
        return db.execute(query, [menu_name,id_restaurant]).fetchall()

    @staticmethod
    def delete_menu_item(menu_item_id, id_restaurant):
        db = get_db()
        query = "DELETE FROM menu WHERE id_menu=? AND restaurant_id_restaurant=?"
        db.execute(query, [menu_item_id, id_restaurant])
        db.commit()

