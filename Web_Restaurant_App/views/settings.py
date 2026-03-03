from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService
from auth import auth_required

settings= Blueprint('settings', __name__)
@settings.route("/auth/adresa", methods=["GET", "POST"])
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
    return render_template("nastavenie/adresa.jinja")


@settings.route("/auth/password_change",methods=["GET", "POST"])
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

    return render_template("nastavenie/zmena_hesla.jinja")

