"""The 20 source tables of Retail 360: rows, columns, and how their synthetic values are made. h() is a stable hash, never random()."""
from dataclasses import dataclass, replace


@dataclass
class C:
    name: str
    type: str
    desc: str
    kind: str                 # pk fk cat text date ts money qty rate bool
    ref: str = ""             # fk: the parent table
    sql: str = ""             # how the value is generated, over g.n


def h(key: str, mod: int) -> str:
    return f"((hashtext('{key}' || g.n)::bigint & 2147483647) % {mod})::int"


def pk(name, what):
    return C(name, "INTEGER", f"Unique identifier of the {what}", "pk", sql="g.n")


def fk(name, ref, desc, same=False, per=0):
    sql = "g.n" if same else f"1 + (g.n - 1) / {per}" if per else f"1 + {h(name, ROWS[ref])}"
    return C(name, "INTEGER", desc, "fk", ref=ref, sql=sql)


def cat(name, desc, values):
    arr = ", ".join(f"'{v}'" for v in values)
    return C(name, "TEXT", f"{desc}. One of: {', '.join(values)}", "cat", sql=f"(ARRAY[{arr}])[1 + {h(name, len(values))}]")


def text(name, desc, prefix):
    return C(name, "TEXT", desc, "text", sql=f"'{prefix} ' || g.n")


def day(name, desc, start="2025-01-01", span=710):
    return C(name, "TIMESTAMP", desc, "date", sql=f"DATE '{start}' + {h(name, span)}")


def money(name, desc, lo, hi):
    return C(name, "NUMERIC(14, 2)", f"{desc}, in US dollars", "money", sql=f"round(({lo * 100} + {h(name, (hi - lo) * 100)}) / 100.0, 2)")


def qty(name, desc, lo, hi):
    return C(name, "INTEGER", desc, "qty", sql=f"{lo} + {h(name, hi - lo + 1)}")


def rate(name, desc, lo, hi):
    return C(name, "NUMERIC(6, 2)", desc, "rate", sql=f"round(({lo * 100} + {h(name, (hi - lo) * 100)}) / 100.0, 2)")


def flag(name, desc, pct):
    return C(name, "BOOLEAN", desc, "bool", sql=f"{h(name, 100)} < {pct}")


ROWS = dict(categories=40, brands=200, suppliers=300, warehouses=25, stores=150, employees=2000, customers=50000, addresses=50000,
            products=5000, campaigns=500, orders=150000, order_items=450000, payments=150000, refunds=9000, shipments=135000,
            returns=12000, inventory_snapshots=150000, purchase_orders=20000, web_sessions=250000, support_tickets=40000)
REGIONS = ["north", "south", "east", "west", "central"]
CHANNELS = ["web", "mobile_app", "store", "marketplace", "phone"]


@dataclass
class Source:
    name: str
    one: str                  # what one row is
    desc: str
    domain: str
    cols: list


SOURCES = [
    Source("categories", "category", "Product categories used to group the assortment.", "merchandising", [
        pk("category_id", "category"), text("category_name", "Display name of the category", "Category"),
        cat("department", "Department the category belongs to", ["electronics", "home", "apparel", "grocery", "beauty", "sports"]),
        rate("target_margin_pct", "Gross margin the category is planned to earn, in percent", 8, 55), flag("is_seasonal", "True when demand is seasonal", 25)]),
    Source("brands", "brand", "Brands sold by the retailer.", "merchandising", [
        pk("brand_id", "brand"), text("brand_name", "Display name of the brand", "Brand"),
        cat("brand_tier", "Positioning of the brand", ["value", "mid", "premium", "luxury"]),
        cat("origin_country", "Country the brand comes from", ["US", "IN", "DE", "CN", "JP", "GB"]), flag("is_private_label", "True for the retailer's own brand", 12)]),
    Source("suppliers", "supplier", "Companies that supply products.", "supply_chain", [
        pk("supplier_id", "supplier"), text("supplier_name", "Legal name of the supplier", "Supplier"),
        cat("supplier_country", "Country the supplier ships from", ["US", "IN", "DE", "CN", "VN", "MX"]),
        cat("payment_terms", "Agreed payment terms", ["net_15", "net_30", "net_45", "net_60"]),
        rate("quality_score", "Quality rating from 1 (poor) to 5 (excellent)", 2, 5), qty("lead_time_days", "Usual days from purchase order to receipt", 3, 45),
        flag("is_preferred", "True for preferred suppliers", 30)]),
    Source("warehouses", "warehouse", "Distribution centres that hold stock.", "supply_chain", [
        pk("warehouse_id", "warehouse"), text("warehouse_name", "Display name of the warehouse", "Warehouse"), cat("warehouse_region", "Sales region served", REGIONS),
        qty("capacity_units", "Storage capacity in units", 20000, 200000), flag("is_automated", "True when picking is automated", 40), day("opened_date", "Date the warehouse opened", "2015-01-01", 3000)]),
    Source("stores", "store", "Physical retail stores.", "store_operations", [
        pk("store_id", "store"), text("store_name", "Display name of the store", "Store"), cat("store_region", "Sales region of the store", REGIONS),
        cat("store_format", "Store format", ["flagship", "standard", "express", "outlet"]), qty("floor_area_sqft", "Selling floor area in square feet", 1500, 60000),
        day("store_opened_date", "Date the store opened", "2012-01-01", 4200), flag("is_franchise", "True when run by a franchisee", 20)]),
    Source("employees", "employee", "Retail staff.", "people", [
        pk("employee_id", "employee"), text("employee_name", "Synthetic name of the employee", "Employee"), fk("store_id", "stores", "Store the employee works in"),
        cat("job_role", "Role of the employee", ["associate", "cashier", "supervisor", "manager", "support_agent"]), day("hire_date", "Date the employee was hired", "2016-01-01", 3600),
        money("monthly_salary", "Monthly gross salary", 2200, 9000), flag("is_active_employee", "True while employed", 88)]),
    Source("customers", "customer", "Registered shoppers.", "customer", [
        pk("customer_id", "customer"), text("customer_name", "Synthetic name of the customer", "Customer"), cat("customer_region", "Sales region the customer lives in", REGIONS),
        cat("loyalty_tier", "Loyalty programme tier", ["bronze", "silver", "gold", "platinum"]), cat("acquisition_channel", "How the customer was first acquired", ["organic", "paid_search", "social", "referral", "store", "email"]),
        day("signup_date", "Date the customer registered"), qty("age_years", "Age in years", 18, 80), flag("is_marketing_opt_in", "True when the customer accepts marketing", 64), flag("is_test_account", "True for internal test accounts", 2)]),
    Source("addresses", "address", "Primary delivery address of each customer.", "customer", [
        pk("address_id", "address"), fk("customer_id", "customers", "Customer the address belongs to", same=True),
        cat("city", "City of the address", ["Austin", "Pune", "Berlin", "London", "Toronto", "Sydney", "Tokyo", "Madrid"]),
        cat("address_type", "Kind of dwelling", ["home", "office", "pickup_point"]), flag("is_remote_area", "True when delivery needs a surcharge", 9)]),
    Source("products", "product", "The product assortment.", "merchandising", [
        pk("product_id", "product"), text("product_name", "Display name of the product", "Product"), fk("category_id", "categories", "Category of the product"),
        fk("brand_id", "brands", "Brand of the product"), fk("supplier_id", "suppliers", "Main supplier of the product"),
        money("list_price", "Recommended selling price", 3, 900), money("unit_cost", "Cost to buy one unit", 1, 400), qty("weight_grams", "Shipping weight in grams", 50, 20000),
        day("launch_date", "Date the product was first sold", "2022-01-01", 1400), flag("is_discontinued", "True when no longer replenished", 7)]),
    Source("campaigns", "campaign", "Marketing campaigns.", "marketing", [
        pk("campaign_id", "campaign"), text("campaign_name", "Name of the campaign", "Campaign"), cat("campaign_channel", "Marketing channel", ["search", "social", "email", "display", "affiliate", "tv"]),
        cat("objective", "What the campaign aims for", ["acquisition", "retention", "clearance", "awareness"]), day("start_date", "First day of the campaign"),
        money("budget_amount", "Planned spend", 1000, 90000), money("spend_amount", "Actual spend", 800, 95000), qty("impressions", "Times the adverts were shown", 10000, 2000000), qty("clicks", "Clicks on the adverts", 100, 60000)]),
    Source("orders", "order", "Customer orders across every sales channel.", "sales", [
        pk("order_id", "order"), fk("customer_id", "customers", "Customer who placed the order"), fk("store_id", "stores", "Store credited with the order"),
        fk("campaign_id", "campaigns", "Campaign credited with the order"), day("order_date", "Date the order was placed"), cat("sales_channel", "Channel the order came through", CHANNELS),
        cat("order_status", "Current state of the order", ["completed", "completed", "completed", "shipped", "processing", "cancelled"]),
        money("gross_amount", "Order value before discount and tax", 8, 1500), money("discount_amount", "Discount given", 0, 90), money("tax_amount", "Tax charged", 0, 180),
        money("shipping_fee", "Delivery fee charged", 0, 25), qty("item_count", "Units on the order", 1, 9), flag("is_gift", "True when sent as a gift", 11)]),
    Source("order_items", "order line", "Lines of each order: one product and its quantity.", "sales", [
        pk("order_item_id", "order line"), fk("order_id", "orders", "Order the line belongs to", per=3), fk("product_id", "products", "Product ordered"),
        qty("quantity", "Units of the product ordered", 1, 5), money("unit_price", "Selling price of one unit", 3, 900), money("line_discount", "Discount on the line", 0, 40),
        flag("is_promotional", "True when sold on promotion", 22)]),
    Source("payments", "payment", "One payment attempt for each order.", "finance", [
        pk("payment_id", "payment"), fk("order_id", "orders", "Order paid for", same=True), day("payment_date", "Date of the payment"),
        cat("payment_method", "Instrument used", ["card", "upi", "wallet", "net_banking", "cash_on_delivery", "gift_card"]),
        cat("payment_status", "Outcome of the payment", ["captured", "captured", "captured", "captured", "failed", "pending"]),
        money("paid_amount", "Amount paid", 8, 1600), money("processing_fee", "Fee charged by the payment provider", 0, 30)]),
    Source("refunds", "refund", "Money returned to customers.", "finance", [
        pk("refund_id", "refund"), fk("order_id", "orders", "Order being refunded"), day("refund_date", "Date the refund was issued"),
        cat("refund_reason", "Why the money was returned", ["damaged", "not_as_described", "late_delivery", "changed_mind", "duplicate_charge"]),
        money("refund_amount", "Amount refunded", 3, 700), flag("is_full_refund", "True when the whole order was refunded", 35)]),
    Source("shipments", "shipment", "Deliveries of orders from a warehouse.", "supply_chain", [
        pk("shipment_id", "shipment"), fk("order_id", "orders", "Order delivered", same=True), fk("warehouse_id", "warehouses", "Warehouse that shipped it"),
        day("shipped_date", "Date the parcel left the warehouse"), cat("carrier", "Delivery company", ["dhl", "fedex", "ups", "bluedart", "inhouse"]),
        qty("transit_days", "Days in transit", 1, 12), money("shipping_cost", "Cost paid to the carrier", 2, 40), flag("is_delayed", "True when delivered after the promise date", 14)]),
    Source("returns", "return", "Products sent back by customers.", "customer_service", [
        pk("return_id", "return"), fk("order_item_id", "order_items", "Order line returned"), fk("warehouse_id", "warehouses", "Warehouse that received it"),
        day("return_date", "Date the return was received"), cat("return_condition", "State of the returned item", ["unopened", "opened", "damaged", "defective"]),
        qty("returned_quantity", "Units returned", 1, 3), money("restocking_cost", "Cost of handling the return", 1, 25), flag("is_resellable", "True when it can be sold again", 58)]),
    Source("inventory_snapshots", "stock snapshot", "Stock of a product in a warehouse on a date.", "supply_chain", [
        pk("snapshot_id", "stock snapshot"), fk("product_id", "products", "Product counted"), fk("warehouse_id", "warehouses", "Warehouse counted"),
        day("snapshot_date", "Date of the count"), qty("on_hand_quantity", "Units physically in stock", 0, 800), qty("reserved_quantity", "Units held for open orders", 0, 120),
        qty("reorder_point", "Stock level at which to reorder", 20, 150), money("stock_value", "Value of the stock at cost", 0, 40000)]),
    Source("purchase_orders", "purchase order", "Orders placed with suppliers to replenish stock.", "supply_chain", [
        pk("purchase_order_id", "purchase order"), fk("supplier_id", "suppliers", "Supplier ordered from"), fk("warehouse_id", "warehouses", "Warehouse to deliver to"),
        fk("product_id", "products", "Product ordered"), day("po_date", "Date the purchase order was raised"), cat("po_status", "State of the purchase order", ["open", "received", "received", "received", "cancelled"]),
        qty("ordered_quantity", "Units ordered", 20, 2000), money("po_amount", "Value of the purchase order", 200, 60000), qty("days_to_receive", "Days until the goods arrived", 2, 60)]),
    Source("web_sessions", "web session", "Visits to the website and mobile app.", "marketing", [
        pk("session_id", "web session"), fk("customer_id", "customers", "Signed-in customer"), fk("campaign_id", "campaigns", "Campaign that brought the visit"),
        day("session_date", "Date of the visit"), cat("device_type", "Device used", ["desktop", "mobile", "tablet"]), cat("traffic_source", "Where the visit came from", ["direct", "search", "social", "email", "referral", "ads"]),
        qty("page_views", "Pages viewed", 1, 40), qty("duration_seconds", "Length of the visit in seconds", 5, 1800), flag("is_converted", "True when the visit ended in an order", 6), flag("is_bounce", "True when only one page was seen", 33)]),
    Source("support_tickets", "support ticket", "Customer service cases.", "customer_service", [
        pk("ticket_id", "support ticket"), fk("customer_id", "customers", "Customer who raised it"), fk("employee_id", "employees", "Agent who handled it"),
        day("opened_on", "Date the ticket was opened"), cat("ticket_category", "Subject of the ticket", ["delivery", "payment", "product", "return", "account"]),
        cat("priority", "Urgency", ["low", "medium", "high", "urgent"]), cat("ticket_status", "Current state", ["resolved", "resolved", "resolved", "open", "waiting"]),
        qty("resolution_hours", "Hours to resolve", 1, 240), rate("satisfaction_score", "Customer rating from 1 to 5", 1, 5), flag("is_escalated", "True when escalated to a supervisor", 8)]),
]
BY_NAME = {s.name: s for s in SOURCES}
