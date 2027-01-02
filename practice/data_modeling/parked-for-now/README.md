# Parked for Now

*Your favorite lunch drove off overnight*

[Data Modeling · Medium · on DataDriven](https://datadriven.io/problems/parked_for_now)

## How it went

| | |
|---|---|
| Solved | 2027-01-02 |
| Accepted | on the first submission |
| Hints | none |
| Concepts | Dimension Tables, Fact Tables, Foreign Keys, Grain Definition, Junction Tables, Many-to-Many, Metric Additivity, One-to-Many, Primary Keys, Star Schema, Surrogate Keys |

## The design

```mermaid
erDiagram
    truck {
        unspecified truck_id PK
        unspecified truck_name
    }
    location {
        unspecified location_id PK
        unspecified location_name
        unspecified location_address
    }
    menu_item {
        unspecified menu_item_id PK
        unspecified truck_id FK
        unspecified dish_name
        unspecified current_price
    }
    orders {
        unspecified order_id PK
        unspecified truck_id FK
        unspecified location_id FK
        unspecified ordered_at
    }
    order_line {
        unspecified order_id FK
        unspecified line_no
        unspecified menu_item_id FK
        unspecified quantity
        unspecified unit_price
    }
    truck only one to zero or more menu_item : "menu_item_id = truck_id"
    truck only one optionally to zero or more orders : "truck_id"
    location only one optionally to zero or more orders : "location_id"
    orders only one optionally to zero or more order_line : "order_id"
    menu_item only one optionally to zero or more order_line : "menu_item_id"
```

The accepted design is in [`schema.sql`](./schema.sql) as DDL and in [`schema.json`](./schema.json) as JSON.
