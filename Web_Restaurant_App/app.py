from flask import Flask,render_template,request, flash, redirect,url_for,session
from Services.Restaurant_service import RestaurantService
from Services.menu_services import MenuService
from Services.User_Services import UserServices
from Database import database
from functools import wraps
import config
import hashlib

from views.homepage import homepage
from views.admin import admin
from auth import auth_bd
from views.customer import customer
from views.deliveryman import deliveryman
from views.registration import registration
from views.restaurace import restaurant
from views.settings import settings


app = Flask(__name__)
app.config['DEBUG'] = True
app.config.from_object('config')
database.init_app(app)

app.register_blueprint(homepage, url_prefix='/')
app.register_blueprint(auth_bd, url_prefix='/auth')
app.register_blueprint(customer, url_prefix='/customer')
app.register_blueprint(deliveryman, url_prefix='/deliveryman')
app.register_blueprint(admin, url_prefix='/admin')
app.register_blueprint(registration, url_prefix='/registration')
app.register_blueprint(restaurant, url_prefix='/restaurace')
app.register_blueprint(settings, url_prefix='/settings')

"""def auth_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if "firstName" in session:
            return f(*args, **kwargs)
        else:
            return redirect(url_for(view_login))
    return decorated"""

"""@app.route('/')
def view_restaurant_page():
    restaurants = RestaurantService.get_all()
    name=session.get('firstName')
    filter=request.args.get('filter',None,str)
    print(hashlib.sha256(f'{"dd"}{config.PASSWORD_SALT}'.encode()).hexdigest())
    if filter:
        restaurants=RestaurantService.get_Filter(filter)
    else:
        restaurants = RestaurantService.get_all()
    return render_template("index.jinja", restaurants=restaurants,name=name)"""

"""@app.route("/registrace", methods=["GET", "POST"])
def view_registration():
    if request.method == 'POST':
        correct = UserServices.inputControl(request.form['email'],request.form['phone'])
        if correct == 0:
            UserServices.addUser(
                email=request.form['email'],
                firstName=request.form['firstName'],
                lastName=request.form['lastName'],
                phoneNumber=request.form['phone'],
                password=request.form['password']
            )
            flash("Nový účet byl zaregistrován!")
            return redirect(url_for('view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace.jinja")"""

"""@app.route("/registraceDelivery", methods=["GET", "POST"])
def view_registration_delivery():
    if request.method == 'POST':
        correct = UserServices.inputControl(request.form['email'],request.form['phone'])
        if correct == 0:
            UserServices.addUserDelivery(
                email=request.form['email'],
                firstName=request.form['firstName'],
                lastName=request.form['lastName'],
                phoneNumber=request.form['phone'],
                password=request.form['password']
            )
            flash("Nový účet byl zaregistrován!")
            return redirect(url_for('view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace_poslicek.jinja")"""


"""@app.route("/registraceRest", methods=["GET", "POST"])
def view_registration_restaurater():
    if request.method == 'POST':
        correct = UserServices.inputControl(request.form['email'],request.form['phone'])
        if correct == 0:
            UserServices.addUserRest(
                email=request.form['email'],
                firstName=request.form['firstName'],
                lastName=request.form['lastName'],
                phoneNumber=request.form['phone'],
                password=request.form['password']
            )
            flash("Nový účet byl zaregistrován!")
            return redirect(url_for('view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace_restauratera.jinja")"""

"""@app.route("/login",methods=["GET", "POST"])
def view_login():
    if request.method == "POST":
        email=request.form['email']
        password=request.form['password']

        user=UserServices.getUser(email, password)
        if user:
            session['authenticated'] = UserServices.getIdUser(email)
            session['firstName'] = UserServices.getName(email)

            return redirect(url_for("view_authorized"))
        else:
            flash("Nesprávné přihlašovací údaje. Zkontrolujte prosím e-mail a heslo.", 'danger')
            return render_template("login.jinja")
    return render_template("login.jinja")"""
"""@app.route("/logout")
@auth_required
def view_logOut():
    session.pop("firstName",None)
    session.pop("authenticated", None)
    return redirect("../login")"""

"""@app.route("/nazevrestaurace",methods=["GET","POST"])
def view_restaurace_page():
    id_restaurant = request.args.get('restaurant_id_restaurant', None, int)
    name_restaurant = request.args.get('restaurant_name')
    restaurants = RestaurantService.get_by_id(id_restaurant) if id_restaurant is not None else None

    filter = request.args.get('filter', None, str)

    if filter:
        menus=MenuService.get_Filter(filter,id_restaurant)
        print(menus)
    else:
        menus = MenuService.get_all(id_restaurant)

    if request.method == "POST":
        id_menu = request.form['id_menu']
        prize = request.form['menu_prize']
        UserServices.addIntoBasket(session['authenticated'], id_menu, id_restaurant, prize)
    return render_template("restaurace.jinja", menus = menus, restaurants = restaurants, id_restaurant = id_restaurant, restaurant_name=name_restaurant,name=session.get('firstName'))
"""
"""@app.route("/auth")
@auth_required
def view_authorized():
    id_userType = UserServices.getUserType(session.get('authenticated'))
    if id_userType == 3:
        return redirect(url_for("view_restaurater_dashboard"))
    elif id_userType ==4:
        return redirect(url_for("delivery"))
    else:
        restaurants = RestaurantService.get_all()
        name = session.get('firstName')
        return redirect(url_for("view_restaurant_page"))"""

"""@app.route("/auth/basket", methods=["GET","POST"])
@auth_required
def view_Basket():
    user = UserServices.get_User_By_id(session['authenticated'])
    menu = UserServices.getUsersBasket(session['authenticated'])
    ordered = 0
    if request.method == "POST":
        if 'id_menu' in request.form:
            id_menu = request.form['id_menu']
            UserServices.removeFromBasket(id_menu)
            menu = UserServices.getUsersBasket(session['authenticated'])
        elif 'ordered' in request.form:
            UserServices.Ordered(session['authenticated'])
            return redirect(url_for("view_Basket"))

    return render_template("basket.jinja", menu=menu[0] if menu else 0, spolu=menu[1] if menu else 0, user=user,
                           ordered=ordered)"""


@app.context_processor
def inject_user_type():
    id_userType = UserServices.getUserType(session.get('authenticated'))
    return dict(id_userType=id_userType)
"""@app.route("/newrestaurace", methods=["GET", "POST"])
def new_restaurant():
    if request.method == 'POST':
        result = UserServices.addNewRestaurant(
            name_of_restaurant=request.form['name_of_restaurant'],
            image=request.form['image'],
            email=request.form['email'],
        )

        if result is not None:
            return redirect(url_for("view_restaurant_page"))
        else:
            flash("Chyba při registraci restaurace. Zkuste to prosím znovu.", "error")

    return render_template("new_restaurace.jinja")"""

"""@app.route("/newfood",methods=["GET","POST"])
def new_food():
    if request.method == 'POST':
        restaurant_id_restaurant = session.get("restaurant_id")

        if restaurant_id_restaurant is not None:
            UserServices.addNewFood(
                name=request.form['name'],
                prize=request.form['prize'],
                start_time=request.form['start_time'],
                end_time=request.form['end_time'],
                image=request.form['image'],
                restaurant_id_restaurant = restaurant_id_restaurant

            )
            return redirect(url_for('view_restaurater_dashboard'))
        else:
            flash("Chybí restaurant id")
    return render_template("new_food.jinja")"""

"""@app.route("/restaurater_dashboard", methods=["GET", "POST"])
@auth_required
def view_restaurater_dashboard():
    id_user = session.get('authenticated')
    id_userType = UserServices.getUserType(id_user)

    if id_userType == 3 or id_userType == 1:
        assigned_restaurants = RestaurantService.get_by_user_id(id_user)
        menus = []

        if assigned_restaurants:
            for restaurant in assigned_restaurants:
                restaurant_id = restaurant['id_restaurant']
                session['restaurant_id'] = restaurant_id
                if restaurant_id:
                    menus += MenuService.get_all(restaurant_id)

        return render_template("restaurater_dashboard.jinja", assigned_restaurant=assigned_restaurants, menus=menus, name=session.get('firstName'))
    else:
        return "Přístup povolen pouze pro uživatele s rolemi restauratéra."
"""

"""@app.route('/delete_menu_item/<int:menu_item_id>/<int:restaurant_id>', methods=['POST', 'DELETE'])
def delete_menu_item(menu_item_id, restaurant_id):
    MenuService.delete_menu_item(menu_item_id, restaurant_id)
    return redirect(url_for('view_restaurater_dashboard'))"""

"""@app.route("/deleteUser", methods=["GET", "POST"])
def view_delete_user():
    if request.method == 'POST':
        first_name = request.form['firstName']
        email = request.form['email']
        phone_number = request.form['phone']

        if UserServices.user_exists(first_name, email, phone_number):
            UserServices.remove_user(first_name, email, phone_number)
            flash("Uživatel byl odstraněn.")
        else:
            flash("Uživatel s těmito údaji neexistuje.")


    return render_template("deleteUser.jinja")"""

"""@app.route("/auth/adresa", methods=["GET", "POST"])
def view_address():
    if request.method == 'POST':
        town = request.form['town']
        street = request.form['street']
        number = request.form['number']
        postcode=request.form['postcode']
        if UserServices.idAddressByIdUser(session['authenticated']):
            print(UserServices.idAddressByIdUser(session['authenticated']))
            UserServices.addNewAddressCustomer(session['authenticated'],UserServices.idAddressByIdUser(session['authenticated']))
            UserServices.addAddress(town,street,number,postcode, session['authenticated'])
        else:
            UserServices.addAddress(town,street,number,postcode, session['authenticated'])
    return render_template("adresa.jinja")"""

"""@app.route('/smazat_restauraci/<int:restaurant_id>', methods=['POST'])
def smazat_restauraci(restaurant_id):
    user_services = UserServices()
    success = user_services.removeRestaurant(restaurant_id)

    if success:
        flash('Restaurace byla úspěšně smazána.', 'success')
    else:
        flash('Chyba při mazání restaurace.', 'danger')

    return redirect(url_for("view_restaurant_page"))"""

"""@app.route("/delivery", methods=["GET", "POST"])
def delivery():
    deliveries = UserServices.getDeliveries()
    return render_template("delivery.jinja", deliveries= deliveries)

"""
"""@app.route("/take_order", methods=["POST"])
@auth_required
def take_order():
    id_user = session.get('authenticated')
    id_userType = UserServices.getUserType(id_user)

    if id_userType == 4:
        id_time = request.form.get("id_time")
        if id_time:
            UserServices.takeOrder(id_user, id_time)

    return redirect(url_for("delivery"))"""

"""@app.route("/delete_order", methods=["POST"])
@auth_required
def delete_order():
    if request.method == "POST":
        id_time = request.form.get("id_time")

        if id_time is not None:
            UserServices.deleteOrder(id_time)
            flash("Objednávka byla úspěšně smazána.", "success")
        else:
            flash("Chyba při mazání objednávky.", "danger")

    return redirect(url_for("delivery"))"""


"""@app.route("/myorders", methods=["GET", "POST"])
def my_orders_delivery():
    if request.method == "POST":
        id_time = request.form.get("id_time")
        id_user = session.get('authenticated')

        if id_time and id_user:
            deliveries = UserServices.getMyDeliveries(id_user)
            delivered = UserServices.Delivered(id_user, id_time)

            if delivered:
                return redirect(url_for('my_orders_delivery'))

    else:
        id_user = session.get('authenticated')
        deliveries = UserServices.getMyDeliveries(id_user)

    return render_template("delivery_objednavky.jinja", deliveries=deliveries)"""


"""@app.route("/statistika",methods=["GET", "POST"])
def statistika():
    total_sales=UserServices.total_sales()
    total_restaurants=UserServices.total_restaurants()
    total_completed_orders=UserServices.total_completed_orders()
    return render_template("statistika.jinja", total_sales=total_sales, total_restaurants=total_restaurants, total_completed_orders=total_completed_orders)"""


"""@app.route("/auth/password_change",methods=["GET", "POST"])
@auth_required
def passwordChange():
    if request.method == 'POST':
        email = request.form['email']
        old_password= request.form['password']
        new_password = request.form['password_new']

        if old_password != new_password:
            UserServices.changePassword(email,old_password, new_password)
            flash("Heslo bylo změněno.")
        else:
            flash("Nemožno zmeniť na rovnaké heslo")
       #else:
           # flash("Nesprávné přihlašovací údaje. Zkontrolujte prosím e-mail a heslo.", 'danger')

    return render_template("zmena_hesla.jinja")"""

if __name__ == "__main__":
    app.run('0.0.0.0', port=5001, debug=True)
