
from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService
from auth import auth_required


customer = Blueprint('customer', __name__)
@customer.route("/auth/basket", methods=["GET","POST"])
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
            return redirect(url_for("customer.view_Basket"))

    return render_template("zakaznik/basket.jinja", menu=menu[0] if menu else 0, spolu=menu[1] if menu else 0, user=user,
                           ordered=ordered)

@customer.route("/auth")
@auth_required
def view_authorized():
    id_userType = UserServices.getUserType(session.get('authenticated'))
    if id_userType == 3:
        return redirect(url_for("restaurace.view_restaurater_dashboard"))
    elif id_userType ==4:
        return redirect(url_for("deliveryman.delivery"))
    else:
        restaurants = RestaurantService.get_all()
        name = session.get('firstName')
        return redirect(url_for("homepage.view_restaurant_page"))