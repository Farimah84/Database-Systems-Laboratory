```mermaid
erDiagram
    CATEGORIES ||--o{ LEADS : "has"

    CATEGORIES {
        serial category_id PK
        varchar(100) category_name "NOT NULL"
    }

    LEADS {
        serial lead_id PK
        varchar(200) business_name "NOT NULL"
        varchar(300) address
        varchar(40) phone "UNIQUE"
        varchar(200) website
        numeric(9,6) latitude
        numeric(9,6) longitude
        int category_id FK "REFERENCES categories(category_id) ON DELETE SET NULL ON UPDATE CASCADE"
        timestamp created_at "DEFAULT CURRENT_TIMESTAMP"
    }
```
