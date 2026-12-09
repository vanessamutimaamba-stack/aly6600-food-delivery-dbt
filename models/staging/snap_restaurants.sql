{% snapshot snap_restaurants %}

{{
    config(
      target_schema='snapshots',
      unique_key='restaurant_id',
      strategy='check',
      check_cols=['commission_rate', 'is_active']
    )
}}

SELECT
    restaurant_id,
    restaurant_name,
    cuisine,
    city,
    state,
    zip,
    commission_rate,
    is_active
FROM {{ ref('stg_restaurants') }}

{% endsnapshot %}
