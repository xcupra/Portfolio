"""from Database.database import get_db
import hashlib
import config
class SettingsServices:
    @staticmethod
    def changePassword(email, old_password, new_password):
        db = get_db()
        old_pass = hashlib.sha256(f'{old_password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        new_pass = hashlib.sha256(f'{new_password}{config.PASSWORD_SALT}'.encode()).hexdigest()
        if old_pass != new_pass:
            db.execute(
                'UPDATE Customer '
                'SET password = ? '
                'WHERE password = ? AND email = ?',
                [new_pass, old_pass, email]
            )
            db.commit()
            db.close()

    @staticmethod
    def addNewAddressCustomer(id_user, id_address):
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
"""