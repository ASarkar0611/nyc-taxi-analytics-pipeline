-- fct_daily_stats.sql
-- Pre-aggregated daily statistics for dashboard performance
-- Purpose: One row per day per borough with key business metrics
-- Grain: One row per pickup_date + pickup_borough
-- Depends on: fct_trips

with daily_borough_stats as (

    select
        pickup_date,
        pickup_borough                              as borough,
        pickup_month                                as month,
        day_of_week,
        day_type,

        -- volume
        count(*)                                    as total_trips,
        sum(passenger_count)                        as total_passengers,

        -- revenue
        round(sum(total_amount), 2)                 as total_revenue,
        round(avg(total_amount), 2)                 as avg_fare,
        round(sum(tip_amount), 2)                   as total_tips,
        round(avg(tip_percentage), 2)               as avg_tip_percentage,

        -- distance and duration
        round(sum(trip_distance), 2)                as total_miles,
        round(avg(trip_distance), 2)                as avg_distance,
        round(avg(trip_duration_minutes), 2)        as avg_duration_minutes,

        -- efficiency
        round(avg(revenue_per_mile), 2)             as avg_revenue_per_mile,
        round(avg(revenue_per_minute), 2)           as avg_revenue_per_minute,

        -- trip type breakdown
        sum(case when is_airport_trip then 1 
            else 0 end)                             as airport_trips,
        sum(case when is_pickup_manhattan then 1 
            else 0 end)                             as manhattan_pickups,
        sum(case when time_of_day_bucket = 'Morning Rush' 
            then 1 else 0 end)                      as morning_rush_trips,
        sum(case when time_of_day_bucket = 'Evening Rush' 
            then 1 else 0 end)                      as evening_rush_trips,
        sum(case when time_of_day_bucket = 'Late Night' 
            then 1 else 0 end)                      as late_night_trips,

        -- payment breakdown
        sum(case when payment_type = 1 
            then 1 else 0 end)                      as credit_card_trips,
        sum(case when payment_type = 2 
            then 1 else 0 end)                      as cash_trips

    from {{ ref('fct_trips') }}

    group by
        pickup_date,
        pickup_borough,
        pickup_month,
        day_of_week,
        day_type

)

select * from daily_borough_stats
-- ```

-- Save with **Ctrl+S**.

-- ---

-- ## Why this model exists separately

-- You might wonder — can't Tableau just query `fct_trips` directly and aggregate on the fly?

-- Technically yes. But here's why we pre-aggregate:
-- ```
-- fct_trips has 9+ million rows
-- fct_daily_stats has ~500 rows      (90 days × ~6 boroughs)

-- Tableau query against fct_trips    → scans millions of rows every time
-- Tableau query against fct_daily_stats → scans 500 rows instantly