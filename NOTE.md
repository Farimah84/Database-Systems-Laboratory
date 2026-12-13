# Technical Notes on Database Code Review

These notes summarize important points from reviewing the project's PostgreSQL script. Duplicate content, speculative explanations, and items not essential for understanding or defending the code have been removed or shortened.

## 1. Implementation Differences in PostgreSQL

When converting some SQL Server commands to PostgreSQL, the following equivalents have been used:

| SQL Server Command | Equivalent or Approach in PostgreSQL |
|---|---|
| `EXEC` | `CALL` for executing a Procedure |
| `ALTER PROCEDURE` | This script uses `CREATE OR REPLACE PROCEDURE` |
| `DATEADD` | Using `INTERVAL` |
| `DATEDIFF` | Subtracting dates or times |
| `DATEPART` | Using `EXTRACT` |
| `DECLARE @Emp TABLE` | PostgreSQL has no table variable similar to SQL Server; the script uses a temporary table inside a function |

## 2. Aggregate Functions and Data Limitations

The key aggregate functions used in the exercise are:

| Command | Purpose |
|---|---|
| `COUNT()` | Counts rows or non-`NULL` values |
| `AVG()` | Calculates the average of numeric values |
| `MIN()` | Finds the minimum value |
| `MAX()` | Finds the maximum value |
| `SUM()` | Calculates the sum of numeric values |
| `GROUP BY` | Groups rows to compute separately per group |
| `HAVING` | Filters groups after grouping and aggregate calculations |

**Note on the current data structure:** The `leads` table does not have a suitable numeric column for representing a business metric such as the number of reviews. For this reason, `latitude` has been used in the `AVG`, `MIN`, `MAX`, and `SUM` examples. This is solely to cover the functions for educational purposes and is not a meaningful business analysis. If such analysis is genuinely needed, a meaningful numeric field such as the number of reviews could be added to the data model after defining the requirement.

The logical processing order of the main parts of an aggregate query:

`FROM` → `WHERE` → `GROUP BY` → aggregate calculations → `HAVING` → `SELECT` → `ORDER BY`

## 3. Indexes and Views

### Indexes (`INDEX`)

To improve search and filter performance, indexes have been considered on the following columns:

- `category_id`
- `business_name`
- `latitude` and `longitude`

### Views (`VIEW`)

Two views defined in the script:

- `v_leads_with_category`: Displays lead information along with the category name.
- `v_category_lead_summary`: Displays a summary of the number of leads and the number of leads with a website or phone, broken down by category.

## 4. Difference Between Function and Procedure

- **Function:** Used to compute or retrieve data and return a result; can be called within SQL expressions.
- **Procedure:** Executed with the `CALL` command and is typically used to perform operations or procedural logic. It can return a value through output parameters such as `OUT` or `INOUT`.

In this script's design, Functions are mostly used for retrieving data and Procedures for performing operations or procedural logic. This is a design choice within this project, not an absolute limitation in PostgreSQL.

## 5. Supplementary Concepts and Commands

| Term | Concept |
|---|---|
| `COALESCE(a, b, ...)` | Returns the first non-`NULL` value |
| `TRIM()` | Removes spaces or specified characters from the beginning and end of a string |
| `||` | String concatenation |
| `DECLARE` | Declares a variable in a procedural block |
| `RAISE NOTICE` | Displays an informational message during code execution |
| `INTO` | Places the result of a query into a variable or target structure, depending on context |
| `INOUT` | A parameter that both receives an input value and returns an output value |

### Variable and Parameter Naming Convention

- The `p_` prefix is typically used to identify parameters.
- The `v_` prefix is typically used to identify local variables.
- The `sp_` prefix is used in this script's naming for Stored Procedures.

These prefixes are naming conventions and are not required by PostgreSQL.

## 6. Difference Between CTE and TVF

- **CTE (`WITH`):** Used to name an intermediate result and make a query more readable; typically used within the scope of the same SQL statement.
- **TVF (Table-Valued Function):** A function that returns a set of rows and can be suitable for reusable logic or parameterized logic.

Therefore, a CTE is more of a query-structuring tool, while a TVF is a way to define reusable functionality in the form of a function.

## 7. Educational Note on Section 17 of the Script

In section 17, to simulate the `DECLARE @Emp TABLE` capability from SQL Server, a temporary table inside a function has been used, because PostgreSQL has no direct equivalent to SQL Server's table variable.

This approach is usable for covering the educational topic, but for updating a row and returning the updated values, the simpler PostgreSQL approach is usually the `UPDATE ... RETURNING` statement. Therefore, the temporary table in this section should be regarded as an educational workaround to demonstrate the concept, not necessarily the recommended design for real application logic.