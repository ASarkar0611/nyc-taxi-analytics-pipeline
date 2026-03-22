-- dim_zones.sql
-- Zone performance dimension table
-- Purpose: One row per zone with aggregated performance metrics
-- Grain: One row per location_id
-- Depends on: fct_trips, stg_zones

with zone_stats as (

    select
        pickup_location_id                          as location_id,
        pickup_borough                              as borough,
        pickup_zone                                 as zone_name,
        pickup_service_zone                         as service_zone,
        is_pickup_manhattan                         as is_manhattan,
        is_pickup_airport                           as is_airport,

        -- volume metrics
        count(*)                                    as total_trips,
        sum(total_amount)                           as total_revenue,
        sum(trip_distance)                          as total_miles,

        -- average metrics
        round(avg(total_amount), 2)                 as avg_fare,
        round(avg(trip_distance), 2)                as avg_distance,
        round(avg(trip_duration_minutes), 2)        as avg_duration_minutes,
        round(avg(revenue_per_mile), 2)             as avg_revenue_per_mile,
        round(avg(tip_percentage), 2)               as avg_tip_percentage,
        round(avg(passenger_count), 2)              as avg_passenger_count,

        -- peak hour (most common pickup hour)
        mode(hour_of_day)                           as peak_hour,

        -- time pattern breakdown
        round(100.0 * sum(case when time_of_day_bucket = 'Morning Rush' 
              then 1 else 0 end) / count(*), 2)     as pct_morning_rush,
        round(100.0 * sum(case when time_of_day_bucket = 'Evening Rush' 
              then 1 else 0 end) / count(*), 2)     as pct_evening_rush,
        round(100.0 * sum(case when time_of_day_bucket = 'Late Night' 
              then 1 else 0 end) / count(*), 2)     as pct_late_night,
        round(100.0 * sum(case when day_type = 'Weekend' 
              then 1 else 0 end) / count(*), 2)     as pct_weekend

    from {{ ref('fct_trips') }}

    group by
        pickup_location_id,
        pickup_borough,
        pickup_zone,
        pickup_service_zone,
        is_pickup_manhattan,
        is_airport

),

-- add zone rank within each borough by total revenue
ranked as (

    select
        *,
        rank() over (
            partition by borough
            order by total_revenue desc
        )                                           as revenue_rank_in_borough,

        rank() over (
            order by total_trips desc
        )                                           as overall_trip_rank

    from zone_stats

)

select * from ranked
-- ```

-- Save with **Ctrl+S**.

-- ---

-- ## Why this model matters for your project

-- `dim_zones` is your **zone performance scorecard.** Every zone gets a single row summarizing everything that happened there across all 3 months:
-- ```
-- Zone: JFK Airport
-- ─────────────────────────────
-- total_trips:           45,231
-- total_revenue:        $892,441
-- avg_fare:              $71.20
-- avg_revenue_per_mile:  $8.43
-- peak_hour:             17 (5pm)
-- pct_late_night:        31.2%
-- revenue_rank_in_borough: 1