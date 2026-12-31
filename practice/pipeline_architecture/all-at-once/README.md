# All at Once

*Most of it never needed moving*

[Pipeline Architecture · Easy · on DataDriven](https://datadriven.io/problems/all_at_once)

## How it went

| | |
|---|---|
| Solved | 2026-12-31 |
| Accepted | on the 2nd submission |
| Hints | none |
| Concepts | Backfill Patterns, Batch Processing, Batch vs Streaming, Change Data Capture, Columnar vs Row Formats, Compression & Encoding, DAG Orchestration, Data Quality & Validation, Deduplication Strategies, Dependency Management, ELT vs ETL, File-Based Ingestion, Full vs Incremental Load, Idempotency, Pipeline Monitoring, Partitioning Strategies, Retry & Failure Handling, Schema Evolution, Small File Problem |

## The design

```mermaid
flowchart LR
    subgraph z1["Zone"]
        n1[("<b>Source</b><br/>Mongo DB")]
        n2["<b>Transform</b><br/>Get only changed documents"]
    end
    subgraph z2["Zone 2"]
        n3["<b>Transform</b><br/>Flatten documents"]
        n4{{"<b>Quality</b><br/>Qualtiy_check"}}
    end
    subgraph z3["Zone 3"]
        n5[("<b>Source</b><br/>RedShift")]
        n6[("<b>Source</b><br/>Staging")]
        n7["<b>Transform</b><br/>Transactional Merge"]
    end
    n1 --> n2
    n2 --> n3
    n3 --> n4
    n4 --> n6
    n6 --> n7
    n7 --> n5
    classDef source fill:#1B3D2E,stroke:#34D399,color:#34D399
    classDef transform fill:#1E3A5F,stroke:#5B8DEF,color:#5B8DEF
    classDef quality_gate fill:#3A3020,stroke:#FBBF24,color:#FBBF24
    class n1,n5,n6 source
    class n2,n3,n7 transform
    class n4 quality_gate
    style z1 fill:#CD7F3233,stroke:#A85A17,color:#A85A17,stroke-dasharray:6 4
    style z2 fill:#FFFFFF47,stroke:#5C6572,color:#5C6572,stroke-dasharray:6 4
    style z3 fill:#FFD70038,stroke:#9C7A00,color:#9C7A00,stroke-dasharray:6 4
    linkStyle 0 stroke:#3B82F6
    linkStyle 1 stroke:#3B82F6
    linkStyle 2 stroke:#3B82F6
    linkStyle 3 stroke:#3B82F6
    linkStyle 4 stroke:#3B82F6
    linkStyle 5 stroke:#3B82F6
```

The whole design, with every component's settings, the connections, the zones and where each sits on the canvas, is in [`architecture.json`](./architecture.json).
