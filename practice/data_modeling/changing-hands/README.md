# Changing Hands

*Dinner is on its fourth courier*

[Data Modeling · Easy · on DataDriven](https://datadriven.io/problems/changing_hands)

## How it went

| | |
|---|---|
| Solved | 2027-01-01 |
| Accepted | on the first submission |
| Hints | none |
| Concepts | Attributes, Denormalization, Dimension Tables, Fact Tables, Foreign Keys, Grain Definition, Metric Additivity, One-to-Many, Primary Keys, Star Schema, Surrogate Keys |

## The design

```mermaid
erDiagram
    consumers {
        unspecified consumers_id PK
        unspecified name
        unspecified city
        unspecified created_at
    }
    merchants {
        unspecified merchant_id PK
        unspecified name
        unspecified city
        unspecified category
    }
    couriers {
        unspecified courier_id PK
        unspecified name
        unspecified vehichle_type
        unspecified joined_at
    }
    orders {
        unspecified order_id PK
        unspecified consumer_id FK
        unspecified merchnat_id FK
        unspecified placed_at
        unspecified order_status
        unspecified order_revenue
    }
    delivery_attempts {
        unspecified attempt_id PK
        unspecified courier_id FK
        unspecified order_id UK
        unspecified attempt_number UK
        unspecified accepted_at
        unspecified picked_up_at
        unspecified cancelled_at
        unspecified dropped_off_at
        unspecified attempt_status
        unspecified cancellation_reason
    }
    consumers only one optionally to zero or one orders : "consumer_id = consumers_id"
    merchants only one optionally to zero or one orders : "merchnat_id = merchant_id"
    delivery_attempts zero or one to zero or more orders : "order_id"
    couriers only one optionally to zero or one delivery_attempts : "courier_id"
```

The accepted design is in [`schema.sql`](./schema.sql) as DDL and in [`schema.json`](./schema.json) as JSON.
