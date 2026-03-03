from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService
from Services.menu_services import MenuService
from auth import auth_required


restaurant= Blueprint('restaurant', __name__)
@restaurant.route("/nazevrestaurace",methods=["GET","POST"])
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
    return render_template("restaurace/restaurace.jinja", menus = menus, restaurants = restaurants, id_restaurant = id_restaurant, restaurant_name=name_restaurant, name=session.get('firstName'))

@restaurant.route("/newrestaurace", methods=["GET", "POST"])
def new_restaurant():
    if request.method == 'POST':
        result = RestaurantService.addNewRestaurant(
            name_of_restaurant=request.form['name_of_restaurant'],
            image=request.form['image'],
            email=request.form['email'],
        )

        if result is not None:
            return redirect(url_for("homepage.view_restaurant_page"))
        else:
            flash("Chyba při registraci restaurace. Zkuste to prosím znovu.", "error")

    return render_template("admin/new_restaurace.jinja")

@restaurant.route("/newfood",methods=["GET","POST"])
def new_food():
    if request.method == 'POST':
        restaurant_id_restaurant = session.get("restaurant_id")

        if restaurant_id_restaurant is not None:
            RestaurantService.addNewFood(
                name=request.form['name'],
                prize=request.form['prize'],
                start_time=request.form['start_time'],
                end_time=request.form['end_time'],
                image=request.form['image'],
                restaurant_id_restaurant = restaurant_id_restaurant

            )
            return redirect(url_for('restaurace.view_restaurater_dashboard'))
        else:
            flash("Chybí restaurant id")
    return render_template("restaurace/new_food.jinja")


@restaurant.route("/restaurater_dashboard", methods=["GET", "POST"])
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

        return render_template("restaurace/restaurater_dashboard.jinja", assigned_restaurant=assigned_restaurants, menus=menus, name=session.get('firstName'))
    else:
        return "Přístup povolen pouze pro uživatele s rolemi restauratéra."

@restaurant.route('/delete_menu_item/<int:menu_item_id>/<int:restaurant_id>', methods=['POST', 'DELETE'])
def delete_menu_item(menu_item_id, restaurant_id):
    MenuService.delete_menu_item(menu_item_id, restaurant_id)
    return redirect(url_for('restaurace.view_restaurater_dashboard'))