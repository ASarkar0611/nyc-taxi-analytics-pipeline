-- fct_trips.sql
-- Core fact table for NYC Yellow Taxi trips
-- Purpose: One fully enriched row per trip joining trips with zone details
-- Grain: One row per trip
-- Depends on: stg_trips, stg_zones

with trips as (

    select * from {{ ref('stg_trips') }}

),

pickup_zones as (

    select * from {{ ref('stg_zones') }}

),

dropoff_zones as (

    select * from {{ ref('stg_zones') }}

),

final as (

    select
        -- trip identifiers
        trips.vendor_id,
        trips.rate_code_id,
        trips.payment_type,

        -- time dimensions
        trips.pickup_datetime,
        trips.dropoff_datetime,
        trips.trip_duration_minutes,
        date_trunc('day', trips.pickup_datetime)    as pickup_date,
        date_trunc('hour', trips.pickup_datetime)   as pickup_hour,
        dayofweek(trips.pickup_datetime)            as day_of_week,
        hour(trips.pickup_datetime)                 as hour_of_day,
        month(trips.pickup_datetime)                as pickup_month,

        -- pickup location
        trips.pickup_location_id,
        pickup_zones.borough                        as pickup_borough,
        pickup_zones.zone_name                      as pickup_zone,
        pickup_zones.service_zone                   as pickup_service_zone,
        pickup_zones.is_manhattan                   as is_pickup_manhattan,
        pickup_zones.is_airport                     as is_pickup_airport,

        -- dropoff location
        trips.dropoff_location_id,
        dropoff_zones.borough                       as dropoff_borough,
        dropoff_zones.zone_name                     as dropoff_zone,
        dropoff_zones.service_zone                  as dropoff_service_zone,
        dropoff_zones.is_manhattan                  as is_dropoff_manhattan,
        dropoff_zones.is_airport                    as is_dropoff_airport,

        -- trip details
        trips.passenger_count,
        trips.trip_distance,
        trips.is_airport_trip,

        -- financials
        trips.fare_amount,
        trips.extra_charge,
        trips.tip_amount,
        trips.tolls_amount,
        trips.congestion_surcharge,
        trips.airport_fee,
        trips.total_amount,

        -- calculated business metrics
        round(trips.total_amount / nullif(trips.trip_distance, 0), 2)
                                                    as revenue_per_mile,
        round(trips.total_amount / nullif(trips.trip_duration_minutes, 0), 2)
                                                    as revenue_per_minute,
        round(trips.tip_amount / nullif(trips.fare_amount, 0) * 100, 2)
                                                    as tip_percentage,

        -- trip classification
        case
            when hour(trips.pickup_datetime) between 7 and 9
                then 'Morning Rush'
            when hour(trips.pickup_datetime) between 17 and 19
                then 'Evening Rush'
            when hour(trips.pickup_datetime) between 22 and 23
                or hour(trips.pickup_datetime) between 0 and 4
                then 'Late Night'
            else 'Off Peak'
        end                                         as time_of_day_bucket,

        case
            when dayofweek(trips.pickup_datetime) in (0, 6)
                then 'Weekend'
            else 'Weekday'
        end                                         as day_type

    from trips

    left join pickup_zones
        on trips.pickup_location_id = pickup_zones.location_id

    left join dropoff_zones
        on trips.dropoff_location_id = dropoff_zones.location_id

)

select * from final


