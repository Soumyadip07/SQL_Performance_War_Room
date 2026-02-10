import csv
import random
from faker import Faker
import datetime

fake = Faker()

NUM_CUSTOMERS = 100000
NUM_ORDERS = 1000000

# Generate Customers
print(f"Generating {NUM_CUSTOMERS} customers...")
with open('customers.csv', 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    # Header
    writer.writerow(['CustomerID', 'Name', 'Email', 'Address', 'JoinDate'])
    
    for i in range(1, NUM_CUSTOMERS + 1):
        if i % 10000 == 0:
            print(f"Generated {i} customers...")
        writer.writerow([
            i,
            fake.name(),
            fake.email(),
            fake.address().replace('\n', ', '),
            fake.date_this_decade()
        ])

# Generate Orders
print(f"Generating {NUM_ORDERS} orders...")
with open('orders.csv', 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    # Header
    writer.writerow(['OrderID', 'CustomerID', 'OrderDate', 'Details', 'Total', 'Status'])
    
    for i in range(1, NUM_ORDERS + 1):
        if i % 100000 == 0:
            print(f"Generated {i} orders...")
        writer.writerow([
            i,
            random.randint(1, NUM_CUSTOMERS),
            fake.date_between(start_date='-2y', end_date='today'),
            fake.sentence(nb_words=10), # Random details for LIKE search
            round(random.uniform(10.0, 1000.0), 2),
            random.choice(['Pending', 'Shipped', 'Delivered', 'Cancelled'])
        ])

print("Data generation complete.")
