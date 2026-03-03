from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService


registration= Blueprint('registration', __name__)
@registration.route("/registrace", methods=["GET", "POST"])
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
            return redirect(url_for('auth.view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace/registrace.jinja")


@registration.route("/registraceDelivery", methods=["GET", "POST"])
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
            return redirect(url_for('auth.view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace/registrace_poslicek.jinja")


@registration.route("/registraceRest", methods=["GET", "POST"])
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
            return redirect(url_for('auth.view_login'))
        flash("Nový účet byl zaregistrován!")
    return render_template("registrace/registrace_restauratera.jinja")