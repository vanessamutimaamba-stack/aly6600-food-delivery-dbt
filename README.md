
# Food Delivery Analytics Warehouse & BI Dashboard (`aly6600-food-delivery-dbt`)

# 1. Project Overview
This project implements an end-to-end modern analytics stack for a multi-city food delivery platform using **Snowflake**, **dbt (data build tool)**, and **Power BI**. It transforms raw operational food-delivery tables into a tested, Kimball-style star schema and surfaces executive KPIs and interactive views that answer core questions about revenue, cuisine, and menu categories.

**Core Business Questions Answered:**
1. *How is delivered revenue trending month over month?*
2. *Which cuisines and restaurants generate the highest delivered revenue?*
3. *Which menu categories drive the most delivered revenue?*

---

## 2. Data Sources
Raw operational data is ingested into Snowflake (`ALY6600_FOOD_DELIVERY`) across five primary source entities, declared in `models/staging/sources.yml`:

| Source Table | Description | Key Attributes |
| :--- | :--- | :--- |
| `orders` / order items | Transactional order and line-item records | `order_id`, `customer_id`, `restaurant_id`, `driver_id`, `item_id`, `line_price`, `order_status`, order date |
| `customers` | Customer profile and location records | `customer_id`, `city`, `state`, `zip`, `signup_date` |
| `restaurants` | Partner restaurant metadata and commercial terms | `restaurant_id`, `restaurant_name`, `cuisine`, `commission_rate`, `city`, `state`, `is_active` |
| `menu_items` | Restaurant menu catalog and item classifications | `item_id`, `item_name`, `item_category`, `restaurant_id` |
| `drivers` | Delivery fleet roster and operational status | `driver_id`, `driver_name`, `hire_date`, `region`, `status`, `vehicle_type` |

---

## 3. Dimensional Model (Star Schema)
The mart layer (`ALY6600_FOOD_DELIVERY.ANALYTICS`) is modeled as a **Star Schema** centered on a single transactional fact table surrounded by five conformed dimension tables.

### Fact Table & Grain Decision
* **`FCT_ORDER_LINE_ITEMS`** — **Grain:** *One row per item ordered within a customer order (`ORDER_LINE_KEY`).*
* **Why Line-Item Grain over Order-Level Grain?** An order-level fact table would lose visibility into individual menu items and categories (`Dessert`, `Entree`, `Drink`, `Appetizer`, `Side`), making it impossible to answer menu-category revenue questions without re-joining raw tables. Storing data at the line-item grain preserves full item-level detail while still allowing exact order-level metrics via `DISTINCTCOUNT(ORDER_ID)`.

### Dimension Tables
* **`DIM_DATE`**: Conformed calendar dimension (`DATE_KEY`, `DATE_DAY`, `DAY_NAME`, `DAY_OF_MONTH`, `MONTH`, `MONTH_NAME`, `QUARTER`, `YEAR`, `IS_WEEKEND`).
* **`DIM_CUSTOMER`**: Customer dimension tracked with SCD Type 2 (`CUSTOMER_KEY`, `CUSTOMER_ID`, `CITY`, `STATE`, `ZIP`, `SIGNUP_DATE`, `VALID_FROM`, `VALID_TO`).
* **`DIM_RESTAURANT`**: Restaurant attributes (`RESTAURANT_ID`, `RESTAURANT_NAME`, `CUISINE`, `COMMISSION_RATE`, `CITY`, `STATE`, `ZIP`, `IS_ACTIVE`).
* **`DIM_MENU_ITEM`**: Menu catalog (`ITEM_ID`, `ITEM_NAME`, `ITEM_CATEGORY`, `RESTAURANT_ID`).
* **`DIM_DRIVER`**: Delivery fleet attributes (`DRIVER_ID`, `DRIVER_NAME`, `HIRE_DATE`, `REGION`, `STATUS`, `VEHICLE_TYPE`).

*(Note: In Power BI Model View, all five dimensions join directly to `FCT_ORDER_LINE_ITEMS` via active One-to-Many (`1:*`) relationships; no dimension-to-dimension joins are active, preventing ambiguous filter paths.)*

---

 4. Slowly Changing Dimension (SCD) Decisions
* **`DIM_CUSTOMER` — SCD Type 2 (via `snapshots/snap_customers.sql`):**
  * **Reasoning:** Customers move between cities and update profile attributes over time. Using **SCD Type 1** (overwriting in place) would retroactively attribute historical orders to a customer's *new* city, distorting regional revenue trends. Implementing **SCD Type 2** with `VALID_FROM`, `VALID_TO`, and a surrogate `CUSTOMER_KEY` preserves point-in-time accuracy so historical orders stay tied to the customer's city at the time of purchase.
* **`DIM_RESTAURANT`, `DIM_MENU_ITEM`, `DIM_DRIVER` — SCD Type 1:**
  * **Reasoning:** For operational reporting on current cuisine classifications, menu categories, and active fleet attributes, overwriting current state keeps the model lean and avoids unnecessary surrogate-key complexity where historical attribute drift is not required by current stakeholder questions.

---

 5. dbt Pipeline & DAG Architecture
The transformation pipeline follows a layered dbt architecture to separate raw ingestion, cleaning/standardization, historical tracking, and analytics-ready marts:

```text
Snowflake Raw Sources
   │
   ├──▶ Staging Layer (Views)
   │      ├── stg_customers
   │      ├── stg_drivers
   │      ├── stg_menu_items
   │      ├── stg_orders
   │      └── stg_restaurants
   │
   ├──▶ Snapshots (SCD Type 2)
   │      └── snap_customers
   │
   └──▶ Marts Layer (Star Schema Tables in ANALYTICS)
          ├── dim_customer
          ├── dim_date
          ├── dim_driver
          ├── dim_menu_item
          ├── dim_restaurant
          └── fct_order_line_items
