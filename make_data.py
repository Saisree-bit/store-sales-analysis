import numpy as np
import pandas as pd
import random
from datetime import date, timedelta

np.random.seed(42)
random.seed(42)

# (name, category, cost price, selling price)
products = [
    ("Rice 1kg", "Staples", 48, 55),
    ("Wheat Flour 1kg", "Staples", 38, 44),
    ("Toor Dal 1kg", "Pulses", 120, 140),
    ("Sugar 1kg", "Staples", 42, 48),
    ("Sunflower Oil 1L", "Oil", 118, 130),
    ("Tea Powder 250g", "Beverages", 95, 110),
    ("Salt 1kg", "Staples", 18, 22),
    ("Biscuits Pack", "Snacks", 8, 10),
    ("Milk Packet 500ml", "Dairy", 25, 27),
    ("Soap Bar", "Personal Care", 30, 38),
    ("Detergent 1kg", "Household", 85, 105),
    ("Turmeric 100g", "Spices", 28, 40),
    ("Red Chilli 250g", "Spices", 60, 80),
    ("Noodles Pack", "Snacks", 12, 14),
    ("Cold Drink 600ml", "Beverages", 32, 40),
]
# how popular each product is (higher = sells more often)
weights = [10, 8, 7, 9, 8, 6, 5, 12, 11, 5, 4, 3, 3, 8, 7]

rows = []
bill_no = 1000
start = date(2026, 6, 1)

for d in range(183):                      # 1 Jun to 30 Nov 2026
    day = start + timedelta(days=d)
    n_bills = np.random.randint(50, 80)   # normal number of bills per day
    if day.weekday() in (5, 6):           # Saturday/Sunday are busier
        n_bills += 20
    if day.day <= 7:                      # month-start shopping
        n_bills += 15
    if date(2026, 11, 3) <= day <= date(2026, 11, 8):   # festival rush
        n_bills += 40

    for _ in range(n_bills):
        bill_no += 1
        customer = np.random.randint(1, 151)
        payment = random.choices(["Cash", "UPI", "Credit"], [0.5, 0.4, 0.1])[0]
        n_items = random.randint(1, 4)                  # items per bill
        chosen = set()
        while len(chosen) < n_items:                    # no product repeats within a bill
            chosen.add(random.choices(range(len(products)), weights=weights)[0])
        for i in chosen:
            name, cat, cost, price = products[i]
            qty = random.randint(1, 3)
            rows.append([bill_no, day, customer, name, cat, qty, cost, price, payment])
df = pd.DataFrame(rows, columns=[
    "bill_no", "date", "customer_id", "product", "category",
    "quantity", "cost_price", "selling_price", "payment_mode"])

# ---- add deliberate mess ----
df.loc[df.sample(150).index, "payment_mode"] = np.nan                        # missing values
idx = df.sample(200).index
df.loc[idx, "product"] = df.loc[idx, "product"].str.lower() + " "            # inconsistent names
df = pd.concat([df, df.sample(100)], ignore_index=True)                      # duplicate rows

df.to_csv("data/sales_raw.csv", index=False)
print("Done:", len(df), "rows saved to data/sales_raw.csv")