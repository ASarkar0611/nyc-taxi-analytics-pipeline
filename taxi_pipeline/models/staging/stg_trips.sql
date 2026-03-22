-- stg_trips.sql
-- Staging model for raw NYC Yellow Taxi trip data
-- Purpose: Rename columns, cast data types, filter bad rows
-- Grain: One row per trip

with source as (

    select * from {{ source('raw', 'raw_trips') }}

),

renamed as (

    select
        -- identifiers
        VendorID                                    as vendor_id,
        PULocationID                                as pickup_location_id,
        DOLocationID                                as dropoff_location_id,
        RatecodeID                                  as rate_code_id,
        payment_type                                as payment_type,

        -- timestamps
        tpep_pickup_datetime                        as pickup_datetime,
        tpep_dropoff_datetime                       as dropoff_datetime,

        -- trip details
        passenger_count                             as passenger_count,
        trip_distance                               as trip_distance,
        store_and_fwd_flag                          as store_and_fwd_flag,

        -- financials
        fare_amount                                 as fare_amount,
        extra                                       as extra_charge,
        tip_amount                                  as tip_amount,
        tolls_amount                                as tolls_amount,
        congestion_surcharge                        as congestion_surcharge,
        airport_fee                                 as airport_fee,
        total_amount                                as total_amount,

        -- calculated fields
        datediff('minute', tpep_pickup_datetime, 
                 tpep_dropoff_datetime)             as trip_duration_minutes,

        case
            when airport_fee > 0 then true
            else false
        end                                         as is_airport_trip

    from source

),

filtered as (

    select * from renamed

    where
        -- remove rows with missing critical fields
        pickup_datetime is not null
        and dropoff_datetime is not null
        and trip_distance > 0
        and fare_amount > 0
        and total_amount > 0
        -- remove trips that are clearly data errors
        and trip_duration_minutes > 0
        and trip_duration_minutes < 300
        and passenger_count > 0
        and passenger_count <= 6

)

select * from filtered