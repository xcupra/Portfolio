from flask import Blueprint, render_template,session, redirect, url_for, request, flash
from Services.User_Services import UserServices
from Services.Restaurant_service import RestaurantService
import hashlib
import config
homepage= Blueprint('homepage', __name__)
@homepage.route('/')
def view_restaurant_page():
    restaurants = RestaurantService.get_all()
    name=session.get('firstName')
    filter=request.args.get('filter',None,str)
    print(hashlib.sha256(f'{"l"}{config.PASSWORD_SALT}'.encode()).hexdigest())

    if filter:
        restaurants=RestaurantService.get_Filter(filter)
    else:
        restaurants = RestaurantService.get_all()
    return render_template("home/index.jinja", restaurants=restaurants, name=name)