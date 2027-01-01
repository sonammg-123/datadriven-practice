# Between the Cameras

*Nobody saw that car leave*

[Data Modeling · Easy · on DataDriven](https://datadriven.io/problems/between_the_cameras)

## How it went

| | |
|---|---|
| Solved | 2027-01-01 |
| Accepted | on the first submission |
| Hints | none |
| Concepts | Attributes, Constraints, Data Types, Entities, Foreign Keys, Grain Definition, One-to-Many, Pre-Aggregation, Primary Keys |

## The design

```mermaid
erDiagram
    toll_sections {
        unspecified section_id PK
        unspecified section_name
        unspecified length
    }
    cameras {
        unspecified camera_id PK
        unspecified section_id FK
        unspecified camera_role
    }
    vehicles {
        unspecified vehicle_id PK
        unspecified plate_number UK
    }
    plate_reads {
        unspecified read_id PK
        unspecified camera_id FK
        unspecified vehicle_id FK
        unspecified read_at
    }
    crossings {
        unspecified crossing_id PK
        unspecified vehicle_id FK
        unspecified section_id FK
        unspecified entry_read_id UK
        unspecified exit_read_id UK
        unspecified entry_at
        unspecified exit_at
        unspecified crossing_status
    }
    toll_sections only one to one or more cameras : "camera_id = section_id"
    toll_sections only one optionally to zero or one crossings : "section_id"
    cameras only one optionally to zero or one plate_reads : "camera_id"
    vehicles only one optionally to zero or more plate_reads : "vehicle_id"
    vehicles only one optionally to zero or one crossings : "vehicle_id"
    crossings zero or one to zero or one plate_reads : "read_id = entry_read_id"
    crossings zero or one to zero or more plate_reads : "read_id = exit_read_id"
```

The accepted design is in [`schema.sql`](./schema.sql) as DDL and in [`schema.json`](./schema.json) as JSON.
