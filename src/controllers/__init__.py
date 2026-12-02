from controllers.areas import areas_bp
from controllers.auth import auth_bp
from controllers.employees import employees_bp
from controllers.invoices import invoices_bp
from controllers.managers import managers_bp
from controllers.menu_groups import menu_groups_bp
from controllers.menu_items import menu_items_bp
from controllers.orders import orders_bp
from controllers.payment_methods import payment_methods_bp
from controllers.payments import payments_bp
from controllers.reports import reports_bp
from controllers.shifts import shifts_bp
from controllers.tables import tables_bp

# Register every blueprint with app.register_blueprint(...)
all_blueprints = [
    auth_bp,
    menu_items_bp,
    menu_groups_bp,
    areas_bp,
    tables_bp,
    shifts_bp,
    orders_bp,
    payment_methods_bp,
    invoices_bp,
    payments_bp,
    employees_bp,
    managers_bp,
    reports_bp,
]
