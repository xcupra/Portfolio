
from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from functools import wraps
from Services.User_Services import UserServices

auth_bd = Blueprint('auth', __name__)
def auth_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if "firstName" in session:
            return f(*args, **kwargs)
        else:
            return redirect(url_for("auth.view_login"))
    return decorated

@auth_bd.route("/login",methods=["GET", "POST"])
def view_login():
    if request.method == "POST":
        email=request.form['email']
        password=request.form['password']

        user=UserServices.getUser(email, password)
        if user:
            session['authenticated'] = UserServices.getIdUser(email)
            session['firstName'] = UserServices.getName(email)

            return redirect(url_for("customer.view_authorized"))
        else:
            flash("Nesprávné přihlašovací údaje. Zkontrolujte prosím e-mail a heslo.", 'danger')
            return render_template("autorizace/login.jinja")
    return render_template("autorizace/login.jinja")

@auth_bd.route("/logout")
@auth_required
def view_logOut():
    session.pop("firstName",None)
    session.pop("authenticated", None)
    return redirect(url_for("homepage.view_restaurant_page"))
