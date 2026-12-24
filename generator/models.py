"""The 100 models: 20 raw, 25 staging, 30 core (10 dimensions, 20 facts), 25 marts. Each carries its columns with descriptions."""
from dataclasses import dataclass, field
from sources import BY_NAME, SOURCES, C


@dataclass
class M:
    layer: str                # bronze silver gold mart (the schema is retail_<layer>)
    name: str
    sem: str                  # semantic model name, unique across the project
    one: str                  # what one row is
    desc: str
    domain: str
    cols: list
    keys: list
    sql: str
    parents: list = field(default_factory=list)

    @property
    def full(self):
        return f"retail_{self.layer}.{self.name}"

    def col(self, n):
        return next(c for c in self.cols if c.name == n)

    def has(self, n):
        return any(c.name == n for c in self.cols)


MODELS = {}


def add(m):
    assert m.full not in MODELS and len({c.name for c in m.cols}) == len(m.cols), m.full
    MODELS[m.full] = m
    return m


def copy(c, desc=None, name=None):
    return C(name or c.name, c.type, desc or c.desc, c.kind, ref=c.ref)


def select(cols, source, joins="", where=""):
    body = "SELECT\n" + ",\n".join((f"  {expr}::{c.type} AS {c.name}" if expr.replace(".", "").replace("_", "").isalnum() else f"  ({expr})::{c.type} AS {c.name}") for c, expr in cols) + f"\nFROM {source}"
    return body + joins + (f"\nWHERE {where}" if where else "")


# ---------- raw: one to one with the source tables
for s in SOURCES:
    add(M("bronze", s.name, f"raw_{s.name}", s.one, f"Raw {s.one} records as loaded from the source system. {s.desc}", s.domain,
          [copy(c) for c in s.cols], [s.cols[0].name], select([(copy(c), f"t.{c.name}") for c in s.cols], f"retail_src.{s.name} AS t")))

# ---------- staging: cleaned entities with time columns, value bands and the parent attributes people group by
ATTRS = {"categories": ["department", "category_name"], "brands": ["brand_name", "brand_tier"], "suppliers": ["supplier_country"],
         "stores": ["store_region", "store_format"], "customers": ["customer_region", "loyalty_tier"], "campaigns": ["campaign_channel", "objective"],
         "products": ["category_id", "brand_id"], "warehouses": ["warehouse_region"], "orders": ["customer_id", "sales_channel"],
         "employees": ["job_role"], "order_items": ["product_id", "order_id"]}


def stem(d):
    return d[:-5] if d.endswith("_date") else d[:-3] if d.endswith("_on") else d


def time_cols(c, expr):
    s = stem(c.name)
    return [(C(f"{s}_month", "TIMESTAMP", f"First day of the month of {c.name.replace('_', ' ')}", "date"), f"date_trunc('month', {expr})"),
            (C(f"{s}_weekday", "TEXT", f"Day of week of {c.name.replace('_', ' ')}", "cat"), f"trim(to_char({expr}, 'Day'))")]


for s in SOURCES:
    cols = [(copy(c), f"t.{c.name}") for c in s.cols]
    d = next((c for c in s.cols if c.kind == "date"), None)
    if d:
        cols += time_cols(d, f"t.{d.name}")
    mon = next((c for c in s.cols if c.kind == "money"), None)
    if mon:
        cols.append((C(f"{mon.name}_band", "TEXT", f"Size band of {mon.name.replace('_', ' ')}: low under 50, medium under 500, high otherwise", "cat"),
                     f"CASE WHEN t.{mon.name} < 50 THEN 'low' WHEN t.{mon.name} < 500 THEN 'medium' ELSE 'high' END"))
    joins, parents = "", [f"retail_bronze.{s.name}"]
    for i, f in enumerate([c for c in s.cols if c.kind == "fk" and c.ref in ATTRS]):
        p, alias = BY_NAME[f.ref], f"p{i}"
        wanted = [c for c in p.cols if c.name in ATTRS[f.ref] and c.name not in [x.name for x, _ in cols]]
        if wanted:
            joins += f"\nLEFT JOIN retail_bronze.{p.name} AS {alias} ON {alias}.{p.cols[0].name} = t.{f.name}"
            parents.append(f"retail_bronze.{p.name}")
            cols += [(copy(c, f"{c.desc} (from the {p.one})"), f"{alias}.{c.name}") for c in wanted]
    add(M("silver", s.name, f"stg_{s.name}", s.one, f"Cleaned {s.one} records with calendar columns, value bands and related attributes. {s.desc}",
          s.domain, [c for c, _ in cols], [s.cols[0].name], select(cols, f"retail_bronze.{s.name} AS t", joins), parents))


def joined(layer, name, sem, one, desc, domain, base, key, joins=(), derived=(), where=""):
    """base: a model; joins: (model, alias, on, [column names]); derived: (C, sql expression)."""
    b = MODELS[base]
    cols = [(copy(c), f"t.{c.name}") for c in b.cols]
    text, parents = "", [base]
    for model, alias, on, names in joins:
        p = MODELS[model]
        text += f"\nLEFT JOIN {model} AS {alias} ON {on}"
        parents.append(model)
        cols += [(copy(p.col(n), f"{p.col(n).desc.split(' (from')[0]} (from the {p.one})"), f"{alias}.{n}") for n in names if n not in [x.name for x, _ in cols]]
    cols += list(derived)
    return add(M(layer, name, sem, one, desc, domain, [c for c, _ in cols], [key], select(cols, f"{base} AS t", text, where), parents))


S = "retail_silver."
joined("silver", "order_lines", "stg_order_lines", "order line", "Every order line with its order, product and category context.", "sales", S + "order_items", "order_item_id",
       [(S + "orders", "o", "o.order_id = t.order_id", ["customer_id", "order_date", "order_month", "sales_channel", "order_status", "customer_region"]),
        (S + "products", "p", "p.product_id = t.product_id", ["category_id", "brand_id", "supplier_id", "unit_cost"]),
        (S + "categories", "c", "c.category_id = p.category_id", ["category_name", "department"])])
joined("silver", "order_payments", "stg_order_payments", "order", "Orders next to their payment outcome.", "finance", S + "orders", "order_id",
       [(S + "payments", "p", "p.order_id = t.order_id", ["payment_id", "payment_method", "payment_status", "paid_amount", "processing_fee"])])
joined("silver", "order_fulfilment", "stg_order_fulfilment", "shipment", "Shipments with the order they deliver.", "supply_chain", S + "shipments", "shipment_id",
       [(S + "orders", "o", "o.order_id = t.order_id", ["customer_id", "order_date", "sales_channel", "customer_region"])])
joined("silver", "product_catalog", "stg_product_catalog", "product", "The full product catalogue with category, brand and supplier.", "merchandising", S + "products", "product_id",
       [(S + "categories", "c", "c.category_id = t.category_id", ["category_name", "department", "target_margin_pct"]),
        (S + "brands", "b", "b.brand_id = t.brand_id", ["brand_name", "brand_tier", "is_private_label"]),
        (S + "suppliers", "s", "s.supplier_id = t.supplier_id", ["supplier_name", "supplier_country", "is_preferred"])])
joined("silver", "customer_contacts", "stg_customer_contacts", "customer", "Customers with their primary delivery address.", "customer", S + "customers", "customer_id",
       [(S + "addresses", "a", "a.customer_id = t.customer_id", ["city", "address_type", "is_remote_area"])])

# ---------- core dimensions
for name, base, domain, extra in (
        ("customer", "customer_contacts", "customer", [(C("age_band", "TEXT", "Age group of the customer", "cat"), "CASE WHEN t.age_years < 30 THEN '18-29' WHEN t.age_years < 45 THEN '30-44' WHEN t.age_years < 60 THEN '45-59' ELSE '60+' END")]),
        ("product", "product_catalog", "merchandising", [(C("unit_margin", "NUMERIC(14, 2)", "List price minus unit cost, in US dollars", "money"), "t.list_price - t.unit_cost")]),
        ("category", "categories", "merchandising", []), ("brand", "brands", "merchandising", []), ("supplier", "suppliers", "supply_chain", []),
        ("warehouse", "warehouses", "supply_chain", []), ("store", "stores", "store_operations", []), ("employee", "employees", "people", []),
        ("campaign", "campaigns", "marketing", [(C("click_through_pct", "NUMERIC(6, 2)", "Clicks as a percent of impressions", "rate"), "round(100.0 * t.clicks / NULLIF(t.impressions, 0), 2)"),
                                               (C("is_over_budget", "BOOLEAN", "True when spend exceeded the budget", "bool"), "t.spend_amount > t.budget_amount")])):
    src = MODELS[S + base]
    joined("gold", f"dim_{name}", f"dim_{name}", name, f"Conformed {name} dimension: one row per {name}, used to slice every fact.", domain, S + base, src.keys[0], derived=extra)
add(M("gold", "dim_date", "dim_date", "calendar day", "Calendar of every day on which an order was placed.", "sales",
      [C("date_day", "TIMESTAMP", "Calendar day", "date"), C("calendar_month", "TIMESTAMP", "First day of the month", "date"), C("calendar_quarter", "TIMESTAMP", "First day of the quarter", "date"),
       C("calendar_year", "INTEGER", "Calendar year", "num"), C("weekday_name", "TEXT", "Name of the weekday", "cat"), C("is_weekend", "BOOLEAN", "True on Saturday and Sunday", "bool")],
      ["date_day"], "SELECT DISTINCT\n  t.order_date::TIMESTAMP AS date_day,\n  date_trunc('month', t.order_date)::TIMESTAMP AS calendar_month,\n  date_trunc('quarter', t.order_date)::TIMESTAMP AS calendar_quarter,\n"
      "  extract(year FROM t.order_date)::INTEGER AS calendar_year,\n  trim(to_char(t.order_date, 'Day'))::TEXT AS weekday_name,\n  (extract(isodow FROM t.order_date) > 5)::BOOLEAN AS is_weekend\n"
      "FROM retail_silver.orders AS t", [S + "orders"]))

# ---------- core facts
M2 = "NUMERIC(14, 2)"
FACTS = [
    ("sales", "orders", "order_id", "sales", "Order fact with net revenue. Net revenue is gross amount minus discount; cancelled orders keep their rows with net revenue zero.",
     [(C("net_revenue", M2, "Gross amount minus discount, zero for cancelled orders, in US dollars", "money"), "CASE WHEN t.order_status = 'cancelled' THEN 0 ELSE t.gross_amount - t.discount_amount END")]),
    ("order_lines", "order_lines", "order_item_id", "sales", "Order line fact with revenue, cost and margin per line.",
     [(C("line_revenue", M2, "Quantity times unit price minus line discount, in US dollars", "money"), "t.quantity * t.unit_price - t.line_discount"),
      (C("line_cost", M2, "Quantity times unit cost, in US dollars", "money"), "t.quantity * t.unit_cost"),
      (C("line_margin", M2, "Line revenue minus line cost, in US dollars", "money"), "t.quantity * t.unit_price - t.line_discount - t.quantity * t.unit_cost")]),
    ("payments", "payments", "payment_id", "finance", "Payment fact: every payment attempt with its outcome.",
     [(C("is_failed", "BOOLEAN", "True when the payment failed", "bool"), "t.payment_status = 'failed'")]),
    ("refunds", "refunds", "refund_id", "finance", "Refund fact: money returned to customers.", []),
    ("shipments", "order_fulfilment", "shipment_id", "supply_chain", "Shipment fact: deliveries with carrier, cost and delay.", []),
    ("returns", "returns", "return_id", "customer_service", "Return fact: items sent back and what it cost to handle them.", []),
    ("inventory", "inventory_snapshots", "snapshot_id", "supply_chain", "Stock fact: counted stock per product and warehouse.",
     [(C("available_quantity", "INTEGER", "Units on hand minus units reserved", "qty"), "t.on_hand_quantity - t.reserved_quantity"),
      (C("is_below_reorder", "BOOLEAN", "True when available stock is below the reorder point", "bool"), "(t.on_hand_quantity - t.reserved_quantity) < t.reorder_point")]),
    ("purchasing", "purchase_orders", "purchase_order_id", "supply_chain", "Purchasing fact: purchase orders raised with suppliers.", []),
    ("web_sessions", "web_sessions", "session_id", "marketing", "Web and app visit fact.", []),
    ("support_tickets", "support_tickets", "ticket_id", "customer_service", "Customer service ticket fact.", []),
]
for name, base, key, domain, desc, derived in FACTS:
    joined("gold", f"fct_{name}", f"fct_{name}", MODELS[S + base].one, desc, domain, S + base, key, derived=derived)
G = "retail_gold."
for name, base, where, desc in (
        ("store_sales", "sales", "t.sales_channel = 'store'", "Orders taken in physical stores."),
        ("digital_sales", "sales", "t.sales_channel IN ('web', 'mobile_app')", "Orders placed on the website or mobile app."),
        ("marketplace_sales", "sales", "t.sales_channel = 'marketplace'", "Orders placed through marketplaces."),
        ("cancelled_orders", "sales", "t.order_status = 'cancelled'", "Orders that were cancelled."),
        ("high_value_orders", "sales", "t.gross_amount >= 1000", "Orders with a gross value of 1000 dollars or more."),
        ("failed_payments", "payments", "t.is_failed", "Payment attempts that failed."),
        ("delayed_shipments", "shipments", "t.is_delayed", "Shipments delivered after the promise date."),
        ("low_stock", "inventory", "t.is_below_reorder", "Stock counts below the reorder point."),
        ("open_tickets", "support_tickets", "t.ticket_status <> 'resolved'", "Support tickets that are still open or waiting."),
        ("converted_sessions", "web_sessions", "t.is_converted", "Visits that ended in an order.")):
    b = MODELS[G + f"fct_{base}"]
    joined("gold", f"fct_{name}", f"fct_{name}", b.one, desc, b.domain, G + f"fct_{base}", b.keys[0], where=where)

# ---------- marts: (name, fact, group by, metrics, description)
SALES = [("orders", "count", "*", "Number of orders"), ("net_revenue", "sum", "net_revenue", "Net revenue"), ("discounts", "sum", "discount_amount", "Discount given"),
         ("units", "sum", "item_count", "Units sold"), ("buyers", "distinct", "customer_id", "Distinct customers who ordered"), ("avg_order_value", "avg", "net_revenue", "Average net revenue per order")]
LINES = [("lines", "count", "*", "Number of order lines"), ("units", "sum", "quantity", "Units sold"), ("revenue", "sum", "line_revenue", "Line revenue"), ("margin", "sum", "line_margin", "Line margin"),
         ("orders", "distinct", "order_id", "Distinct orders")]
SHIP = [("shipments", "count", "*", "Number of shipments"), ("shipping_cost", "sum", "shipping_cost", "Cost paid to carriers"), ("avg_transit_days", "avg", "transit_days", "Average days in transit"),
        ("delayed", "countif", "is_delayed", "Shipments delivered late")]
STOCK = [("counts", "count", "*", "Number of stock counts"), ("available_units", "sum", "available_quantity", "Units available"), ("stock_value", "sum", "stock_value", "Value of stock at cost"),
         ("below_reorder", "countif", "is_below_reorder", "Counts below the reorder point")]
BUY = [("purchase_orders", "count", "*", "Number of purchase orders"), ("ordered_units", "sum", "ordered_quantity", "Units ordered"), ("po_value", "sum", "po_amount", "Value ordered"),
       ("avg_days_to_receive", "avg", "days_to_receive", "Average days to receive")]
WEB = [("sessions", "count", "*", "Number of visits"), ("page_views", "sum", "page_views", "Pages viewed"), ("conversions", "countif", "is_converted", "Visits that ended in an order"),
       ("bounces", "countif", "is_bounce", "Single page visits"), ("avg_duration_seconds", "avg", "duration_seconds", "Average visit length in seconds")]
CASES = [("tickets", "count", "*", "Number of tickets"), ("escalations", "countif", "is_escalated", "Tickets escalated"), ("avg_resolution_hours", "avg", "resolution_hours", "Average hours to resolve"),
         ("avg_satisfaction", "avg", "satisfaction_score", "Average customer rating")]
MARTS = [
    ("sales_daily", "sales", ["order_date", "sales_channel"], SALES, "Daily sales by channel."),
    ("sales_monthly", "sales", ["order_month"], SALES, "Monthly sales for the whole business."),
    ("sales_by_channel", "sales", ["order_month", "sales_channel"], SALES, "Monthly sales by channel."),
    ("sales_by_region", "sales", ["order_month", "customer_region"], SALES, "Monthly sales by customer region."),
    ("sales_by_store", "sales", ["store_id", "order_month"], SALES, "Monthly sales credited to each store."),
    ("customer_value", "sales", ["customer_id"], SALES, "Lifetime value of each customer."),
    ("loyalty_tier_sales", "sales", ["order_month", "loyalty_tier"], SALES, "Monthly sales by loyalty tier."),
    ("campaign_performance", "sales", ["campaign_id"], SALES, "Orders and revenue credited to each campaign."),
    ("product_performance", "order_lines", ["product_id"], LINES, "Sales and margin of each product."),
    ("category_sales", "order_lines", ["category_id", "order_month"], LINES, "Monthly sales and margin by category."),
    ("brand_sales", "order_lines", ["brand_id", "order_month"], LINES, "Monthly sales and margin by brand."),
    ("department_sales", "order_lines", ["department", "order_month"], LINES, "Monthly sales and margin by department."),
    ("payment_methods", "payments", ["payment_month", "payment_method"], [("payments", "count", "*", "Payment attempts"), ("paid_value", "sum", "paid_amount", "Amount paid"), ("fees", "sum", "processing_fee", "Provider fees"), ("failures", "countif", "is_failed", "Failed payments")], "Monthly payments by method."),
    ("refund_reasons", "refunds", ["refund_month", "refund_reason"], [("refunds", "count", "*", "Number of refunds"), ("refunded_value", "sum", "refund_amount", "Amount refunded"), ("full_refunds", "countif", "is_full_refund", "Full refunds")], "Monthly refunds by reason."),
    ("carrier_performance", "shipments", ["carrier", "shipped_month"], SHIP, "Monthly delivery performance by carrier."),
    ("warehouse_shipping", "shipments", ["warehouse_id", "shipped_month"], SHIP, "Monthly shipping by warehouse."),
    ("return_conditions", "returns", ["return_month", "return_condition"], [("returns", "count", "*", "Number of returns"), ("returned_units", "sum", "returned_quantity", "Units returned"), ("handling_cost", "sum", "restocking_cost", "Cost of handling")], "Monthly returns by item condition."),
    ("warehouse_stock", "inventory", ["warehouse_id", "snapshot_month"], STOCK, "Monthly stock position by warehouse."),
    ("product_stock", "inventory", ["product_id"], STOCK, "Stock position of each product."),
    ("supplier_purchasing", "purchasing", ["supplier_id", "po_month"], BUY, "Monthly purchasing by supplier."),
    ("purchase_status", "purchasing", ["po_month", "po_status"], BUY, "Monthly purchase orders by state."),
    ("web_traffic", "web_sessions", ["session_month", "traffic_source"], WEB, "Monthly visits by traffic source."),
    ("device_usage", "web_sessions", ["session_date", "device_type"], WEB, "Daily visits by device."),
    ("support_categories", "support_tickets", ["opened_month", "ticket_category"], CASES, "Monthly support workload by subject."),
    ("agent_performance", "support_tickets", ["employee_id"], CASES, "Workload and satisfaction per support agent."),
]
for name, fact, group, metrics, desc in MARTS:
    b = MODELS[G + f"fct_{fact}"]
    cols, exprs = [], []
    for g in group:
        cols.append(copy(b.col(g), b.col(g).desc.split(" (from")[0]))
        exprs.append(f"t.{g}")
    for col, fn, on, what in metrics:
        money = fn in ("sum", "avg") and b.col(on).kind == "money"
        kind = "money" if money else "rate" if fn == "avg" else "qty"
        typ = M2 if money or fn == "avg" or (fn == "sum" and b.col(on).type == M2) else "BIGINT"
        cols.append(C(col, typ, what + (", in US dollars" if money else ""), kind))
        exprs.append({"count": "count(*)", "sum": f"sum(t.{on})", "avg": f"round(avg(t.{on}), 2)", "distinct": f"count(DISTINCT t.{on})", "countif": f"count(*) FILTER (WHERE t.{on})"}[fn])
    body = select(list(zip(cols, exprs)), f"{b.full} AS t") + "\nGROUP BY " + ", ".join(str(i + 1) for i in range(len(group)))
    add(M("mart", name, f"mart_{name}", " and ".join(g.replace("_id", "").replace("_", " ") for g in group) + " combination", desc, b.domain, cols, list(group), body, [b.full]))
