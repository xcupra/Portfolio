from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService
from auth import auth_required


deliveryman= Blueprint('deliveryman', __name__)
@deliveryman.route("/delivery", methods=["GET", "POST"])
def delivery():
    deliveries = UserServices.getDeliveries()
    return render_template("poslicek/delivery.jinja", deliveries= deliveries)


@deliveryman.route("/take_order", methods=["POST"])
@auth_required
def take_order():
    id_user = session.get('authenticated')
    id_userType =UserServices.getUserType(id_user)

    if id_userType == 4:
        id_time = request.form.get("id_time")
        if id_time:
            UserServices.takeOrder(id_user, id_time)

    return redirect(url_for("deliveryman.delivery"))

@deliveryman.route("/myorders", methods=["GET", "POST"])
def my_orders_delivery():
    if request.method == "POST":
        id_time = request.form.get("id_time")
        id_user = session.get('authenticated')

        if id_time and id_user:
            deliveries = UserServices.getMyDeliveries(id_user)
            delivered = UserServices.Delivered(id_user, id_time)

            if delivered:
                return redirect(url_for('deliveryman.my_orders_delivery'))

    else:
        id_user = session.get('authenticated')
        deliveries = UserServices.getMyDeliveries(id_user)

    return render_template("poslicek/delivery_objednavky.jinja", deliveries=deliveries)

@deliveryman.route("/delete_order", methods=["POST"])
@auth_required
def delete_order():
    if request.method == "POST":
        id_time = request.form.get("id_time")

        if id_time is not None:
            UserServices.deleteOrder(id_time)
            flash("Objednávka byla úspěšně smazána.", "success")
        else:
            flash("Chyba při mazání objednávky.", "danger")

    return redirect(url_for("deliveryman.delivery"))