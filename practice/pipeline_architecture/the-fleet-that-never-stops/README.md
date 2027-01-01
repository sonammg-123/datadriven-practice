# The Fleet That Never Stops

*Wrong turns stay on record forever*

[Pipeline Architecture · Hard · on DataDriven](https://datadriven.io/problems/the_fleet_that_never_stops)

## How it went

| | |
|---|---|
| Solved | 2027-01-01 |
| Accepted | on the 2nd submission |
| Hints | 2 hints |
| Concepts | API Ingestion, Batch Processing, Batch vs Streaming, DAG Orchestration, Data Lake Architecture, Data Quality & Validation, Dead Letter Queues, Deduplication Strategies, ELT vs ETL, Event-Driven Architecture, Event Streaming Platforms, Full vs Incremental Load, Idempotency, Late-Arriving Data, Micro-Batch vs True Streaming, Pipeline Monitoring, Partitioning Strategies, Retry & Failure Handling, Schema Evolution, Stream Processing |

## The design

```mermaid
flowchart LR
    n1[("<b>Source</b><br/>Truck GPS device")]
    n2[/"<b>Queue</b><br/>ping stream"/]
    n3["<b>Transform</b><br/>Live stream processor"]
    n4[("<b>Storage</b><br/>latest_position-store")]
    n5("<b>Consumer</b><br/>Dispatches live map")
    n6{{"<b>Quality</b><br/>validate and deduplicate"}}
    n7[("<b>Storage</b><br/>Raw archive")]
    n8["<b>Transform</b><br/>hourly masking"]
    n9[("<b>Storage</b><br/>analytics archive")]
    n10("<b>Consumer</b><br/>data science")
    n11[("<b>Storage</b><br/>dead letter storage")]
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 --> n5
    n5 --> n6
    n6 --> n11
    n11 --> n7
    n7 --> n8
    n8 --> n9
    n9 --> n10
    n2 --> n6
    classDef source fill:#1B3D2E,stroke:#34D399,color:#34D399
    classDef transform fill:#1E3A5F,stroke:#5B8DEF,color:#5B8DEF
    classDef storage fill:#2A2348,stroke:#A78BFA,color:#A78BFA
    classDef quality_gate fill:#3A3020,stroke:#FBBF24,color:#FBBF24
    classDef consumer fill:#1E3A5F,stroke:#94A3B8,color:#94A3B8
    classDef queue fill:#1A3A40,stroke:#22D3EE,color:#22D3EE
    class n1 source
    class n3,n8 transform
    class n4,n7,n9,n11 storage
    class n6 quality_gate
    class n5,n10 consumer
    class n2 queue
    linkStyle 0 stroke:#3B82F6
    linkStyle 1 stroke:#3B82F6
    linkStyle 2 stroke:#3B82F6
    linkStyle 3 stroke:#3B82F6
    linkStyle 4 stroke:#3B82F6
    linkStyle 5 stroke:#3B82F6
    linkStyle 6 stroke:#3B82F6
    linkStyle 7 stroke:#3B82F6
    linkStyle 8 stroke:#3B82F6
    linkStyle 9 stroke:#3B82F6
    linkStyle 10 stroke:#3B82F6
```

The whole design, with every component's settings, the connections, the zones and where each sits on the canvas, is in [`architecture.json`](./architecture.json).
