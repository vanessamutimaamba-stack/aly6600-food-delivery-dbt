# Food Delivery Dimensional Modeling dbt Project (ALY6600 Milestone 3)

## Quick Start
1. Ensure your `~/.dbt/profiles.yml` has a `food_delivery_dbt` Snowflake profile configured.
2. Update `database` and `schema` in `models/staging/_sources.yml` if your raw tables live outside `FINAL_MILESTONE2.PUBLIC`.
3. Run the full pipeline:
   ```bash
   dbt snapshot
   dbt run
   dbt test
   dbt docs generate && dbt docs serve
   ```
