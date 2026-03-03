
from flask import Blueprint, render_template, redirect, url_for, request, flash,session
from Services.User_Services import UserServices


admin= Blueprint('admin', __name__)
@admin.route("/deleteUser", methods=["GET", "POST"])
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

    return render_template("admin/deleteUser.jinja")


@admin.route('/smazat_restauraci/<int:restaurant_id>', methods=['POST'])
def smazat_restauraci(restaurant_id):
    user_services = UserServices()
    success = user_services.removeRestaurant(restaurant_id)

    if success:
        flash('Restaurace byla úspěšně smazána.', 'success')
    else:
        flash('Chyba při mazání restaurace.', 'danger')

    return redirect(url_for("homepage.view_restaurant_page"))

@admin.route("/statistika",methods=["GET", "POST"])
def statistika():
    total_sales=UserServices.total_sales()
    total_restaurants=UserServices.total_restaurants()
    total_completed_orders=UserServices.total_completed_orders()
    return render_template("admin/statistika.jinja", total_sales=total_sales, total_restaurants=total_restaurants, total_completed_orders=total_completed_orders)

