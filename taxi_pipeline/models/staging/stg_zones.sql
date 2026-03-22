-- stg_zones.sql
-- Staging model for NYC Taxi Zone lookup table
-- Purpose: Rename columns, standardize values
-- Grain: One row per zone (265 zones total)

with source as (

    select * from {{ source('raw', 'raw_zones') }}

),

renamed as (

    select
        LocationID          as location_id,
        Borough             as borough,
        Zone                as zone_name,
        service_zone        as service_zone,

        -- useful boolean flags for filtering in analysis
        case
            when Borough = 'Manhattan' then true
            else false
        end                 as is_manhattan,

        case
            when service_zone = 'Airports' then true
            else false
        end                 as is_airport

    from source

    -- remove unknown zones that appear in trips but have no real meaning
    where Borough != 'Unknown'
      and Borough != 'N/A'

)

select * from renamed
