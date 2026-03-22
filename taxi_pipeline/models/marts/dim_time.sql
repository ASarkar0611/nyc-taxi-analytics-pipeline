-- dim_time.sql
-- Hourly demand and surge pattern analysis
-- Purpose: One row per hour_of_day + day_of_week combination
-- Grain: One row per hour-day combination (168 rows = 24 hours × 7 days)
-- Depends on: fct_trips

with hourly_patterns as (

    select
        hour_of_day,
        day_of_week,
        day_type,
        time_of_day_bucket,

        -- volume
        count(*)                                    as total_trips,
        round(avg(count(*)) over (
            partition by hour_of_day
        ), 2)                                       as avg_trips_this_hour,

        -- revenue
        round(avg(total_amount), 2)                 as avg_fare,
        round(avg(revenue_per_mile), 2)             as avg_revenue_per_mile,
        round(avg(tip_percentage), 2)               as avg_tip_percentage,

        -- trip characteristics
        round(avg(trip_distance), 2)                as avg_distance,
        round(avg(trip_duration_minutes), 2)        as avg_duration_minutes,

        -- surge indicator
        -- compares this hour's avg fare to overall avg fare
        round(avg(total_amount) / avg(avg(total_amount)) over () * 100, 2)
                                                    as fare_index,

        -- airport trip percentage this hour
        round(100.0 * sum(case when is_airport_trip 
            then 1 else 0 end) / count(*), 2)       as pct_airport_trips,

        -- borough breakdown for this hour
        round(100.0 * sum(case when is_pickup_manhattan 
            then 1 else 0 end) / count(*), 2)       as pct_manhattan_pickups

    from {{ ref('fct_trips') }}

    group by
        hour_of_day,
        day_of_week,
        day_type,
        time_of_day_bucket

),

-- add day name for readability
final as (

    select
        *,
        case day_of_week
            when 0 then 'Sunday'
            when 1 then 'Monday'
            when 2 then 'Tuesday'
            when 3 then 'Wednesday'
            when 4 then 'Thursday'
            when 5 then 'Friday'
            when 6 then 'Saturday'
        end                                         as day_name,

        -- rank hours within each day by trip volume
        rank() over (
            partition by day_of_week
            order by total_trips desc
        )                                           as busy_rank_in_day

    from hourly_patterns

)

select * from final
-- ```

-- Save with **Ctrl+S**.

-- ---

-- ## Why this model is the most analytically interesting

-- `dim_time` answers the question every ride-sharing company obsesses over: **when exactly do people need rides and how does pricing respond?**

-- The key column is `fare_index`:
-- ```
-- fare_index = 100  →  this hour charges exactly average fares
-- fare_index = 140  →  this hour charges 40% above average (surge!)
-- fare_index = 80   →  this hour charges 20% below average (quiet period)