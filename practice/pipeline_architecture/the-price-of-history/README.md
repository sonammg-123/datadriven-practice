# The Price of History

*One stock split rewrites 30 years*

[Pipeline Architecture · Medium · on DataDriven](https://datadriven.io/problems/the_price_of_history)

## How it went

| | |
|---|---|
| Solved | 2027-01-01 |
| Accepted | on the first submission |
| Hints | none |
| Concepts | Backfill Patterns, Batch Processing, Batch vs Streaming, DAG Orchestration, Data Quality & Validation, Full vs Incremental Load, Idempotency, Late-Arriving Data, Medallion Architecture, Partitioning Strategies, SCD in Pipelines, Stream Processing, Table Formats |

## The design

```mermaid
flowchart LR
    n1[("<b>Source</b><br/>Rating changes")]
    n2[/"<b>Queue</b><br/>Rating Stream"/]
    n3["<b>Transform</b><br/>live rating publishes"]
    n4["<b>Transform</b><br/>History Building rating"]
    n5[("<b>Storage</b><br/>Rating History")]
    n6("<b>Consumer</b><br/>Analysts")
    n7[("<b>Source</b><br/>prices and splits")]
    n8{{"<b>Quality</b><br/>validate prices"}}
    n9[("<b>Storage</b><br/>RawPrices and splitFactors")]
    n10["<b>Transform</b><br/>Adjust split stack only"]
    n11[("<b>Storage</b><br/>adjusted prices")]
    n12("<b>Consumer</b><br/>Bank Clients")
    n1 --> n2
    n2 --> n3
    n3 --> n12
    n2 --> n4
    n4 --> n5
    n5 --> n6
    n7 --> n8
    n8 --> n9
    n9 --> n10
    n10 --> n11
    n11 --> n6
    classDef source fill:#1B3D2E,stroke:#34D399,color:#34D399
    classDef transform fill:#1E3A5F,stroke:#5B8DEF,color:#5B8DEF
    classDef storage fill:#2A2348,stroke:#A78BFA,color:#A78BFA
    classDef quality_gate fill:#3A3020,stroke:#FBBF24,color:#FBBF24
    classDef consumer fill:#1E3A5F,stroke:#94A3B8,color:#94A3B8
    classDef queue fill:#1A3A40,stroke:#22D3EE,color:#22D3EE
    class n1,n7 source
    class n3,n4,n10 transform
    class n5,n9,n11 storage
    class n8 quality_gate
    class n6,n12 consumer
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
