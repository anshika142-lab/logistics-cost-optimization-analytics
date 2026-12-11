CREATE database logistics_management;
USE logistics_management;

SHOW TABLES;

SELECT COUNT(*) AS total_shipments
FROM shipments;

SELECT COUNT(*) AS total_orders
FROM orders;

SELECT COUNT(*) AS total_customers
FROM customers;

SELECT COUNT(*) AS total_routes
FROM routes;

SELECT COUNT(*) AS total_forwarders
FROM forwarders;

-- Identify duplicate shipment records
SELECT
    shipment_id,
    COUNT(*) AS duplicate_count
FROM shipments
GROUP BY shipment_id
HAVING COUNT(*) > 1;

-- Duplicate identification across all tables
-- Orders
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Customers
SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Routes
SELECT route_id, COUNT(*) AS duplicate_count
FROM routes
GROUP BY route_id
HAVING COUNT(*) > 1;

-- Forwarders
SELECT forwarder_id, COUNT(*) AS duplicate_count
FROM forwarders
GROUP BY forwarder_id
HAVING COUNT(*) > 1;

-- Missing Value Analysis (NULLs)
SELECT
    COUNT(*) AS total_records,
    SUM(shipment_id IS NULL) AS missing_shipment_id,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(route_id IS NULL) AS missing_route_id,
    SUM(forwarder_id IS NULL) AS missing_forwarder_id,
    SUM(ship_date IS NULL) AS missing_ship_date,
    SUM(actual_delivery_date IS NULL) AS missing_delivery_date,
    SUM(gross_weight_kg IS NULL) AS missing_weight,
    SUM(freight_cost_usd IS NULL) AS missing_freight_cost
FROM shipments;

-- Customer data validation
SELECT
    COUNT(*) AS total_records,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(customer_name IS NULL) AS missing_customer_name,
    SUM(country IS NULL) AS missing_country
FROM customers;

-- Routes validation
SELECT
    COUNT(*) AS total_records,
    SUM(route_id IS NULL) AS missing_route_id,
    SUM(origin_hub IS NULL) AS missing_origin_city,
    SUM(destination_country IS NULL) AS missing_destination_country
FROM routes;

-- Forwarders validation
SELECT
    COUNT(*) AS total_records,
    SUM(forwarder_id IS NULL) AS missing_forwarder_id,
    SUM(forwarder_name IS NULL) AS missing_forwarder_name
FROM forwarders;

-- Referential integrity using LEFT JOIN
SELECT
    s.shipment_id,
    s.order_id
FROM shipments s
LEFT JOIN orders o
    ON s.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Validate customer, route and forwarder relationships
-- Orders without matching customers
SELECT
    o.order_id,
    o.customer_id
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Shipments without matching routes
SELECT
    s.shipment_id,
    s.route_id
FROM shipments s
LEFT JOIN routes r
    ON s.route_id = r.route_id
WHERE r.route_id IS NULL;

-- Shipments without matching forwarders
SELECT
    s.shipment_id,
    s.forwarder_id
FROM shipments s
LEFT JOIN forwarders f
    ON s.forwarder_id = f.forwarder_id
WHERE f.forwarder_id IS NULL;

-- Joining five tables
SELECT
    s.shipment_id,
    s.order_id,
    o.customer_id,
    c.customer_name,
    c.country,
    s.route_id,
    r.origin_hub,
    s.forwarder_id,
    f.forwarder_name,
    s.transport_mode,
    s.ship_date,
    s.actual_delivery_date,
    o.promised_delivery_date,
    s.gross_weight_kg,
    o.order_qty_pcs,
    s.delivered_qty_pcs,
    o.order_value_usd,
    s.freight_cost_usd,
    s.fuel_surcharge_usd,
    s.customs_clearance_usd,
    s.handling_lastmile_usd,
    s.insurance_usd,
    s.expedite_fee_usd

FROM shipments s

LEFT JOIN orders o
    ON s.order_id = o.order_id

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN routes r
    ON s.route_id = r.route_id

LEFT JOIN forwarders f
    ON s.forwarder_id = f.forwarder_id;
    
-- Calculate logistics KPIs
CREATE OR REPLACE VIEW vw_logistics_master AS

SELECT
    s.shipment_id,
    s.order_id,
    o.customer_id,
    c.customer_name,
    c.country,
    s.route_id,
    r.origin_hub,
    s.forwarder_id,
    f.forwarder_name,
    s.transport_mode,

    s.ship_date,
    s.actual_delivery_date,
    o.promised_delivery_date,

    s.gross_weight_kg,
    o.order_qty_pcs,
    s.delivered_qty_pcs,
    o.order_value_usd,

    s.freight_cost_usd,
    s.fuel_surcharge_usd,
    s.customs_clearance_usd,
    s.handling_lastmile_usd,
    s.insurance_usd,
    s.expedite_fee_usd,
    (
        s.freight_cost_usd
        + s.fuel_surcharge_usd
        + s.customs_clearance_usd
        + s.handling_lastmile_usd
        + s.insurance_usd
        + s.expedite_fee_usd
    ) AS total_logistics_cost,

    DATEDIFF(
        s.actual_delivery_date,
        s.ship_date
    ) AS lead_time_days,

    CASE
        WHEN s.actual_delivery_date <= o.promised_delivery_date
        THEN 1 ELSE 0
    END AS on_time_flag,

    CASE
        WHEN s.delivered_qty_pcs >= o.order_qty_pcs
        THEN 1 ELSE 0
    END AS in_full_flag,


    CASE
        WHEN s.actual_delivery_date <= o.promised_delivery_date
         AND s.delivered_qty_pcs >= o.order_qty_pcs
        THEN 1 ELSE 0
    END AS otif_flag,

    
    (
        s.freight_cost_usd
        + s.fuel_surcharge_usd
        + s.customs_clearance_usd
        + s.handling_lastmile_usd
        + s.insurance_usd
        + s.expedite_fee_usd
    ) / NULLIF(s.gross_weight_kg, 0) AS cost_per_kg,

    s.freight_cost_usd / NULLIF(o.order_value_usd, 0)
        AS freight_pct_revenue

FROM shipments s

LEFT JOIN orders o
    ON s.order_id = o.order_id

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN routes r
    ON s.route_id = r.route_id

LEFT JOIN forwarders f
    ON s.forwarder_id = f.forwarder_id;
    
-- Testing the created view
SELECT *
FROM vw_logistics_master
LIMIT 10;

-- Validate the record count
SELECT COUNT(*) AS total_records
FROM vw_logistics_master;

-- Inspect the calculated KPIs
SELECT
    shipment_id,
    total_logistics_cost,
    lead_time_days,
    on_time_flag,
    in_full_flag,
    otif_flag,
    cost_per_kg,
    freight_pct_revenue
FROM vw_logistics_master
LIMIT 10;

-- Rank logistics routes using SQL
WITH route_performance AS
(
    SELECT
        route_id,
        origin_hub,
        country,
        transport_mode,

        COUNT(shipment_id) AS total_shipments,

        SUM(total_logistics_cost) AS total_cost,

        SUM(gross_weight_kg) AS total_weight,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        origin_hub,
        country,
        transport_mode
),

ranked_routes AS
(
    SELECT
        *,
        RANK() OVER (
            ORDER BY cost_per_kg DESC
        ) AS cost_rank,

        RANK() OVER (
            ORDER BY otif_percentage ASC
        ) AS otif_risk_rank

    FROM route_performance
)

SELECT
    route_id,
    origin_hub,
    country,
    transport_mode,
    total_shipments,
    total_cost,
    total_weight,
    cost_per_kg,
    otif_percentage,
    cost_rank,
    otif_risk_rank,

    CASE
        WHEN otif_percentage < 95 THEN 'Below Target'
        ELSE 'Target Achieved'
    END AS otif_status

FROM ranked_routes

ORDER BY cost_rank;

-- Route performance ranking
WITH route_performance AS
(
    SELECT
        route_id,
        country,
        transport_mode,
        COUNT(shipment_id) AS total_shipments,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country,
        transport_mode
)

SELECT
    *,
    RANK() OVER (
        PARTITION BY transport_mode
        ORDER BY cost_per_kg DESC
    ) AS cost_rank_within_mode,

    RANK() OVER (
        PARTITION BY transport_mode
        ORDER BY otif_percentage ASC
    ) AS otif_risk_rank_within_mode

FROM route_performance

ORDER BY
    transport_mode,
    cost_rank_within_mode;
    
-- Identify routes with both cost and service problems
WITH route_performance AS
(
    SELECT
        route_id,
        country,
        transport_mode,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country,
        transport_mode
)

SELECT
    *,
    CASE
        WHEN cost_per_kg >= 9 AND otif_percentage < 95
            THEN 'High Cost + Low OTIF'

        WHEN cost_per_kg >= 9 AND otif_percentage >= 95
            THEN 'High Cost + Good OTIF'

        WHEN cost_per_kg < 9 AND otif_percentage < 95
            THEN 'Lower Cost + Low OTIF'

        ELSE 'Lower Cost + Good OTIF'
    END AS route_category

FROM route_performance

ORDER BY
    CASE
        WHEN cost_per_kg >= 9 AND otif_percentage < 95 THEN 1
        WHEN cost_per_kg >= 9 AND otif_percentage >= 95 THEN 2
        WHEN cost_per_kg < 9 AND otif_percentage < 95 THEN 3
        ELSE 4
    END;
    
-- Count routes in each category
WITH route_performance AS
(
    SELECT
        route_id,
        transport_mode,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        transport_mode
),

route_classification AS
(
    SELECT
        route_id,

        CASE
            WHEN cost_per_kg >= 9 AND otif_percentage < 95
                THEN 'High Cost + Low OTIF'

            WHEN cost_per_kg >= 9 AND otif_percentage >= 95
                THEN 'High Cost + Good OTIF'

            WHEN cost_per_kg < 9 AND otif_percentage < 95
                THEN 'Lower Cost + Low OTIF'

            ELSE 'Lower Cost + Good OTIF'
        END AS route_category

    FROM route_performance
)

SELECT
    route_category,
    COUNT(*) AS number_of_routes,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS percentage_of_routes

FROM route_classification

GROUP BY route_category
ORDER BY number_of_routes DESC;

-- Analyze forwarder performance by route
SELECT
    route_id,
    country,
    transport_mode,
    forwarder_name,

    COUNT(shipment_id) AS total_shipments,

    ROUND(
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0), 2
    ) AS cost_per_kg,

    ROUND(
        AVG(otif_flag) * 100, 2
    ) AS otif_percentage,

    ROUND(
        AVG(lead_time_days), 2
    ) AS average_lead_time

FROM vw_logistics_master

GROUP BY
    route_id,
    country,
    transport_mode,
    forwarder_name

ORDER BY
    route_id,
    cost_per_kg DESC;
    
-- Calculate potential savings from forwarder selection
WITH forwarder_performance AS
(
    SELECT
        route_id,
        country,
        transport_mode,
        forwarder_name,

        COUNT(shipment_id) AS total_shipments,

        SUM(total_logistics_cost) AS total_cost,
        SUM(gross_weight_kg) AS total_weight,

        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,

        AVG(otif_flag) * 100 AS otif_percentage

    FROM vw_logistics_master

    WHERE route_id IN ('R03', 'R17', 'R19')

    GROUP BY
        route_id,
        country,
        transport_mode,
        forwarder_name
),

ranked_forwarders AS
(
    SELECT
        *,
        RANK() OVER (
            PARTITION BY route_id
            ORDER BY
                CASE WHEN otif_percentage >= 95 THEN 0 ELSE 1 END,
                cost_per_kg ASC
        ) AS forwarder_rank

    FROM forwarder_performance
)

SELECT
    route_id,
    country,
    forwarder_name,
    total_shipments,
    ROUND(cost_per_kg, 2) AS cost_per_kg,
    ROUND(otif_percentage, 2) AS otif_percentage,
    forwarder_rank

FROM ranked_forwarders

ORDER BY route_id, forwarder_rank;

-- Estimate potential savings
WITH forwarder_performance AS
(
    SELECT
        route_id,
        forwarder_name,

        SUM(total_logistics_cost) AS total_cost,
        SUM(gross_weight_kg) AS total_weight,

        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,

        AVG(otif_flag) * 100 AS otif_percentage

    FROM vw_logistics_master

    WHERE route_id IN ('R03', 'R17', 'R19')

    GROUP BY
        route_id,
        forwarder_name
),

ranked_forwarders AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg
        ) AS cost_rank

    FROM forwarder_performance

    WHERE otif_percentage >= 95
),

route_baseline AS
(
    SELECT
        route_id,
        SUM(total_logistics_cost) AS actual_cost,
        SUM(gross_weight_kg) AS total_weight

    FROM vw_logistics_master

    WHERE route_id IN ('R03', 'R17', 'R19')

    GROUP BY route_id
)

SELECT
    b.route_id,
    r.forwarder_name AS selected_forwarder,

    ROUND(b.actual_cost, 2) AS actual_cost,

    ROUND(
        b.total_weight * r.cost_per_kg, 2
    ) AS hypothetical_cost,

    ROUND(
        b.actual_cost - (b.total_weight * r.cost_per_kg), 2
    ) AS potential_savings

FROM route_baseline b

JOIN ranked_forwarders r
    ON b.route_id = r.route_id

WHERE r.cost_rank = 1

ORDER BY potential_savings DESC;

-- Find the best forwarder for each route

-- Add a minimum shipment-volume requirement
WITH forwarder_performance AS
(
    SELECT
        route_id,
        country,
        transport_mode,
        forwarder_name,

        COUNT(shipment_id) AS shipments,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(
            AVG(otif_flag) * 100, 2
        ) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country,
        transport_mode,
        forwarder_name
),

eligible_forwarders AS
(
    SELECT *
    FROM forwarder_performance
    WHERE
        otif_percentage >= 95
        AND shipments >= 20
),

ranked_forwarders AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg ASC
        ) AS cost_rank

    FROM eligible_forwarders
)

SELECT
    route_id,
    country,
    transport_mode,
    forwarder_name,
    shipments,
    cost_per_kg,
    otif_percentage

FROM ranked_forwarders

WHERE cost_rank = 1

ORDER BY transport_mode, route_id;

-- Identify routes without an eligible forwarder
WITH forwarder_performance AS
(
    SELECT
        route_id,
        country,
        transport_mode,
        forwarder_name,

        COUNT(shipment_id) AS shipments,

        ROUND(
            SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0), 2
        ) AS cost_per_kg,

        ROUND(
            AVG(otif_flag) * 100, 2
        ) AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country,
        transport_mode,
        forwarder_name
),

route_eligibility AS
(
    SELECT
        route_id,

        MAX(
            CASE
                WHEN otif_percentage >= 95
                 AND shipments >= 20
                THEN 1
                ELSE 0
            END
        ) AS has_eligible_forwarder

    FROM forwarder_performance

    GROUP BY route_id
)

SELECT
    fp.route_id,
    fp.country,
    fp.transport_mode,
    fp.forwarder_name,
    fp.shipments,
    fp.cost_per_kg,
    fp.otif_percentage

FROM forwarder_performance fp

JOIN route_eligibility re
    ON fp.route_id = re.route_id

WHERE re.has_eligible_forwarder = 0

ORDER BY
    fp.route_id,
    fp.otif_percentage DESC;
    
-- Compare actual route cost with best eligible forwarder cost
WITH forwarder_performance AS
(
    SELECT
        route_id,
        forwarder_name,

        COUNT(shipment_id) AS shipments,

        SUM(total_logistics_cost) AS total_cost,
        SUM(gross_weight_kg) AS total_weight,

        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,

        AVG(otif_flag) * 100 AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        forwarder_name
),

eligible_forwarders AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg
        ) AS cost_rank

    FROM forwarder_performance

    WHERE
        shipments >= 20
        AND otif_percentage >= 95
),

route_baseline AS
(
    SELECT
        route_id,
        SUM(total_logistics_cost) AS actual_route_cost,
        SUM(gross_weight_kg) AS total_route_weight

    FROM vw_logistics_master

    GROUP BY route_id
)

SELECT
    b.route_id,
    e.forwarder_name,

    ROUND(b.actual_route_cost, 2) AS actual_route_cost,

    ROUND(
        b.total_route_weight * e.cost_per_kg, 2
    ) AS hypothetical_cost,

    ROUND(
        b.actual_route_cost -
        (b.total_route_weight * e.cost_per_kg), 2
    ) AS potential_savings

FROM route_baseline b

JOIN eligible_forwarders e
    ON b.route_id = e.route_id

WHERE e.cost_rank = 1

ORDER BY potential_savings DESC;

-- Savings opportunity by transport mode
WITH forwarder_performance AS
(
    SELECT
        route_id,
        transport_mode,
        forwarder_name,

        COUNT(shipment_id) AS shipments,

        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,

        AVG(otif_flag) * 100 AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        transport_mode,
        forwarder_name
),

eligible_forwarders AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg
        ) AS cost_rank

    FROM forwarder_performance

    WHERE
        shipments >= 20
        AND otif_percentage >= 95
),

route_baseline AS
(
    SELECT
        route_id,
        transport_mode,

        SUM(total_logistics_cost) AS actual_cost,
        SUM(gross_weight_kg) AS total_weight

    FROM vw_logistics_master

    GROUP BY
        route_id,
        transport_mode
),

route_savings AS
(
    SELECT
        b.route_id,
        b.transport_mode,

        b.actual_cost -
        (b.total_weight * e.cost_per_kg) AS potential_savings

    FROM route_baseline b

    JOIN eligible_forwarders e
        ON b.route_id = e.route_id

    WHERE e.cost_rank = 1
)

SELECT
    transport_mode,
    COUNT(*) AS eligible_routes,

    ROUND(SUM(potential_savings), 2) AS net_potential_savings,

    ROUND(
        AVG(potential_savings), 2
    ) AS average_savings_per_route

FROM route_savings

GROUP BY transport_mode;

-- Analyze savings opportunities by country
WITH forwarder_performance AS
(
    SELECT
        route_id,
        country,
        forwarder_name,

        COUNT(shipment_id) AS shipments,

        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,

        AVG(otif_flag) * 100 AS otif_percentage

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country,
        forwarder_name
),

eligible_forwarders AS
(
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg
        ) AS cost_rank

    FROM forwarder_performance

    WHERE
        shipments >= 20
        AND otif_percentage >= 95
),

route_baseline AS
(
    SELECT
        route_id,
        country,

        SUM(total_logistics_cost) AS actual_cost,
        SUM(gross_weight_kg) AS total_weight

    FROM vw_logistics_master

    GROUP BY
        route_id,
        country
),

route_savings AS
(
    SELECT
        b.route_id,
        b.country,

        b.actual_cost -
        (b.total_weight * e.cost_per_kg) AS potential_savings

    FROM route_baseline b

    JOIN eligible_forwarders e
        ON b.route_id = e.route_id

    WHERE e.cost_rank = 1
)

SELECT
    country,

    COUNT(*) AS eligible_routes,

    ROUND(
        SUM(potential_savings), 2
    ) AS net_potential_savings

FROM route_savings

GROUP BY country

ORDER BY net_potential_savings DESC;

-- Compare savings against the 12% reduction target
SELECT
    238357.96 AS required_savings_target,
    94638.57 AS identified_potential_savings,

    ROUND(
        94638.57 / 238357.96 * 100,
        2
    ) AS target_coverage_percentage,

    ROUND(
        238357.96 - 94638.57,
        2
    ) AS remaining_savings_gap;
    
-- Identify the biggest cost-saving opportunities
SELECT
    ROUND(SUM(freight_cost_usd), 2) AS freight_cost,
    ROUND(SUM(fuel_surcharge_usd), 2) AS fuel_cost,
    ROUND(SUM(customs_clearance_usd), 2) AS customs_cost,
    ROUND(SUM(handling_lastmile_usd), 2) AS handling_cost,
    ROUND(SUM(insurance_usd), 2) AS insurance_cost,
    ROUND(SUM(expedite_fee_usd), 2) AS expedite_cost,
    ROUND(SUM(total_logistics_cost), 2) AS total_cost
FROM vw_logistics_master;

-- Analyse freight cost by transport mode
SELECT
    transport_mode,
    COUNT(shipment_id) AS total_shipments,
    ROUND(SUM(gross_weight_kg), 2) AS total_weight_kg,
    ROUND(SUM(freight_cost_usd), 2) AS total_freight_cost,
    ROUND(
        SUM(freight_cost_usd) /
        NULLIF(SUM(gross_weight_kg), 0),
        2
    ) AS freight_cost_per_kg,
    ROUND(
        SUM(freight_cost_usd) /
        (SELECT SUM(freight_cost_usd)
         FROM vw_logistics_master) * 100,
        2
    ) AS freight_cost_share_pct
FROM vw_logistics_master
GROUP BY transport_mode
ORDER BY total_freight_cost DESC;

-- Identify Air shipments that could be candidates for Sea conversion
SELECT
    country,
    COUNT(shipment_id) AS air_shipments,
    ROUND(AVG(lead_time_days), 2) AS avg_lead_time_days,
    ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage,
    ROUND(SUM(total_logistics_cost), 2) AS total_logistics_cost,
    ROUND(
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0),
        2
    ) AS cost_per_kg
FROM vw_logistics_master
WHERE transport_mode = 'Air'
GROUP BY country
ORDER BY total_logistics_cost DESC;

-- Compare Air and Sea lead times by destination
SELECT
    country,
    transport_mode,
    COUNT(shipment_id) AS total_shipments,
    ROUND(AVG(lead_time_days), 2) AS avg_lead_time_days,
    ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage,
    ROUND(
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0),
        2
    ) AS logistics_cost_per_kg
FROM vw_logistics_master
GROUP BY
	country,
    transport_mode
ORDER BY
    country,
    transport_mode;
    
    
-- Identify customers who may be suitable for Sea freight
SELECT
    customer_name,
    country,
    COUNT(shipment_id) AS air_shipments,
    ROUND(AVG(lead_time_days), 2) AS avg_air_lead_time,
    ROUND(AVG(otif_flag) * 100, 2) AS air_otif_percentage,
    ROUND(SUM(gross_weight_kg), 2) AS total_air_weight,
    ROUND(SUM(total_logistics_cost), 2) AS total_air_logistics_cost
FROM vw_logistics_master
WHERE transport_mode = 'Air'
GROUP BY
    customer_name,
    country
HAVING COUNT(shipment_id) >= 20
ORDER BY total_air_logistics_cost DESC
LIMIT 15;

-- Compare Air and Sea usage by customer
SELECT
    customer_name,
    country,
    transport_mode,
    COUNT(shipment_id) AS total_shipments,
    ROUND(SUM(gross_weight_kg), 2) AS total_weight_kg,
    ROUND(
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0),
        2
    ) AS cost_per_kg,
    ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage,
    ROUND(AVG(lead_time_days), 2) AS avg_lead_time
FROM vw_logistics_master
WHERE customer_name IN (
    'Spilberk Telecom',
    'Bavaria MedTec',
    'Bohemia LightWorks',
    'Swabia Motion',
    'Zuider Energy Tech',
    'Baltica Devices',
    'Rhine Rail Signals',
    'Odra Controls',
    'Moravia Circuits',
    'Petrin Robotics'
)
GROUP BY
    customer_name,
    country,
    transport_mode
ORDER BY
    customer_name,
    transport_mode;
    
    
-- Estimate customer-level Air-to-Sea savings
WITH customer_mode AS
(
    SELECT
        customer_name,
        country,
        transport_mode,
        SUM(gross_weight_kg) AS total_weight,
        SUM(total_logistics_cost) AS total_cost,
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,
        AVG(otif_flag) * 100 AS otif_percentage
    FROM vw_logistics_master
    WHERE customer_name IN (
        'Baltica Devices',
        'Bohemia LightWorks',
        'Petrin Robotics',
        'Spilberk Telecom'
    )
    GROUP BY
        customer_name,
        country,
        transport_mode
),
air_sea_comparison AS
(
    SELECT
        a.customer_name,
        a.country,
        a.total_weight AS air_weight,
        a.total_cost AS actual_air_cost,
        a.cost_per_kg AS air_cost_per_kg,
        a.otif_percentage AS air_otif,
        s.cost_per_kg AS sea_cost_per_kg,
        s.otif_percentage AS sea_otif
    FROM customer_mode a
    JOIN customer_mode s
      ON a.customer_name = s.customer_name
     AND a.country = s.country
    WHERE a.transport_mode = 'Air'
      AND s.transport_mode = 'Sea'
)
SELECT
    customer_name,
    ROUND(actual_air_cost, 2) AS actual_air_cost,
    ROUND(air_weight * sea_cost_per_kg, 2)
        AS hypothetical_sea_cost,
    ROUND(
        actual_air_cost - (air_weight * sea_cost_per_kg),
        2
    ) AS potential_savings,
    ROUND(air_otif, 2) AS air_otif,
    ROUND(sea_otif, 2) AS sea_otif
FROM air_sea_comparison
ORDER BY potential_savings DESC;

-- Check customer delivery requirements
SELECT
    customer_name,
    country,
    COUNT(shipment_id) AS air_shipments,
    ROUND(AVG(lead_time_days), 2) AS avg_actual_lead_time,
    ROUND(
        AVG(DATEDIFF(promised_delivery_date, ship_date)),
        2
    ) AS avg_promised_lead_time,
    ROUND(
        AVG(
            DATEDIFF(promised_delivery_date, ship_date)
            - lead_time_days
        ),
        2
    ) AS avg_delivery_buffer_days,
    ROUND(AVG(otif_flag) * 100, 2) AS air_otif
FROM vw_logistics_master
WHERE transport_mode = 'Air'
AND customer_name IN (
    'Spilberk Telecom',
    'Bohemia LightWorks',
    'Baltica Devices',
    'Petrin Robotics'
)
GROUP BY customer_name, country
ORDER BY customer_name;

-- Calculate the required delivery buffer(Identify Air shipments with potential Sea-conversion flexibility)
SELECT
    shipment_id,
    customer_name,
    country,
    ship_date,
    promised_delivery_date,
    actual_delivery_date,
    lead_time_days,
    DATEDIFF(
        promised_delivery_date,
        ship_date
    ) AS promised_lead_time,
    DATEDIFF(
        promised_delivery_date,
        ship_date
    ) - lead_time_days AS delivery_buffer_days
FROM vw_logistics_master
WHERE transport_mode = 'Air'
ORDER BY delivery_buffer_days DESC
LIMIT 20;

-- Analyse the delivery-buffer distribution
SELECT
    delivery_buffer_days,
    COUNT(*) AS shipment_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM vw_logistics_master
         WHERE transport_mode = 'Air'),
        2
    ) AS percentage_of_air_shipments
FROM
(
    SELECT
        DATEDIFF(
            promised_delivery_date,
            ship_date
        ) - lead_time_days AS delivery_buffer_days
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
) AS air_buffer
GROUP BY delivery_buffer_days
ORDER BY delivery_buffer_days;

-- Analyse expedited shipment costs
SELECT
    country,
    COUNT(shipment_id) AS total_shipments,
    SUM(
        CASE WHEN expedite_fee_usd > 0
             THEN 1 ELSE 0 END
    ) AS expedited_shipments,
    ROUND(SUM(expedite_fee_usd), 2) AS total_expedite_cost,
    ROUND(AVG(expedite_fee_usd), 2) AS avg_expedite_fee,
    ROUND(
        SUM(expedite_fee_usd) /
        NULLIF(SUM(total_logistics_cost), 0) * 100,
        2
    ) AS expedite_cost_share_pct
FROM vw_logistics_master
GROUP BY country
ORDER BY total_expedite_cost DESC;

DESCRIBE shipments;

-- Identify which factors are associated with expedited shipments
SELECT
    s.delay_reason,
    COUNT(v.shipment_id) AS total_shipments,
    ROUND(SUM(v.expedite_fee_usd), 2) AS total_expedite_cost,
    ROUND(AVG(v.expedite_fee_usd), 2) AS avg_expedite_fee,
    ROUND(AVG(v.otif_flag) * 100, 2) AS otif_percentage
FROM vw_logistics_master v
JOIN shipments s
    ON v.shipment_id = s.shipment_id
WHERE v.expedite_fee_usd > 0
GROUP BY s.delay_reason
ORDER BY total_expedite_cost DESC;

-- Investigate expedited shipments with blank reasons
SELECT
    s.expedited_flag,
    COUNT(v.shipment_id) AS total_shipments,
    ROUND(AVG(v.total_logistics_cost), 2) AS avg_logistics_cost,
    ROUND(AVG(v.lead_time_days), 2) AS avg_lead_time,
    ROUND(AVG(v.otif_flag) * 100, 2) AS otif_percentage,
    ROUND(SUM(v.expedite_fee_usd), 2) AS total_expedite_cost
FROM vw_logistics_master v
JOIN shipments s
    ON v.shipment_id = s.shipment_id
WHERE s.delay_reason IS NULL
   OR TRIM(s.delay_reason) = ''
GROUP BY s.expedited_flag;

-- Compare expedited and non-expedited shipments by transport mode
SELECT
    s.expedited_flag,
    v.transport_mode,
    COUNT(v.shipment_id) AS total_shipments,
    ROUND(AVG(v.total_logistics_cost), 2) AS avg_logistics_cost,
    ROUND(AVG(v.cost_per_kg), 2) AS avg_cost_per_kg,
    ROUND(AVG(v.lead_time_days), 2) AS avg_lead_time,
    ROUND(AVG(v.otif_flag) * 100, 2) AS otif_percentage,
    ROUND(SUM(v.expedite_fee_usd), 2) AS total_expedite_cost
FROM vw_logistics_master v
JOIN shipments s
    ON v.shipment_id = s.shipment_id
WHERE s.delay_reason IS NULL
   OR TRIM(s.delay_reason) = ''
GROUP BY
    s.expedited_flag,
    v.transport_mode
ORDER BY
    s.expedited_flag,
    v.transport_mode;
    
-- Investigate whether expedited Air shipments are concentrated among particular customers
SELECT
    customer_name,
    COUNT(shipment_id) AS expedited_shipments,
    ROUND(SUM(expedite_fee_usd), 2) AS total_expedite_cost,
    ROUND(AVG(expedite_fee_usd), 2) AS avg_expedite_fee,
    ROUND(AVG(total_logistics_cost), 2) AS avg_logistics_cost,
    ROUND(AVG(lead_time_days), 2) AS avg_lead_time
FROM vw_logistics_master
WHERE transport_mode = 'Air'
  AND expedite_fee_usd > 0
GROUP BY customer_name
ORDER BY total_expedite_cost DESC
LIMIT 10;

-- Compare promised delivery time with actual lead time
SELECT
    customer_name,
    COUNT(shipment_id) AS expedited_shipments,
    ROUND(AVG(lead_time_days), 2) AS avg_actual_lead_time,
    ROUND(
        AVG(DATEDIFF(promised_delivery_date, ship_date)), 2
    ) AS avg_promised_lead_time,
    ROUND(
        AVG(DATEDIFF(promised_delivery_date, ship_date)
            - lead_time_days), 2
    ) AS avg_delivery_buffer,
    ROUND(SUM(expedite_fee_usd), 2) AS total_expedite_cost
FROM vw_logistics_master
WHERE transport_mode = 'Air'
  AND expedite_fee_usd > 0
GROUP BY customer_name
ORDER BY total_expedite_cost DESC
LIMIT 10;

-- Identify shipments with potentially avoidable expediting
SELECT
    shipment_id,
    customer_name,
    country,
    lead_time_days,
    DATEDIFF(promised_delivery_date, ship_date) AS promised_lead_time,
    DATEDIFF(promised_delivery_date, ship_date)
        - lead_time_days AS delivery_buffer_days,
    total_logistics_cost,
    expedite_fee_usd,
    otif_flag
FROM vw_logistics_master
WHERE transport_mode = 'Air'
  AND expedite_fee_usd > 0
  AND DATEDIFF(promised_delivery_date, ship_date)
      - lead_time_days >= 2
ORDER BY expedite_fee_usd DESC;

-- Quantify the opportunity
SELECT
    COUNT(shipment_id) AS qualifying_shipments,
    ROUND(SUM(expedite_fee_usd), 2) AS total_expedite_spend,
    ROUND(AVG(expedite_fee_usd), 2) AS avg_expedite_fee,
    ROUND(SUM(total_logistics_cost), 2) AS total_logistics_cost,
    ROUND(AVG(delivery_buffer_days), 2) AS avg_delivery_buffer
FROM (
    SELECT
        shipment_id,
        expedite_fee_usd,
        total_logistics_cost,
        DATEDIFF(promised_delivery_date, ship_date)
            - lead_time_days AS delivery_buffer_days
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND expedite_fee_usd > 0
) AS expedited_shipments
WHERE delivery_buffer_days >= 2;

-- Compare these shipments with non-expedited Air shipments
WITH qualifying_routes AS (
    SELECT DISTINCT route_id
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND expedite_fee_usd > 0
      AND DATEDIFF(promised_delivery_date, ship_date)
          - lead_time_days >= 2
),
route_comparison AS (
    SELECT
        route_id,
        SUM(CASE
            WHEN expedite_fee_usd > 0
             AND DATEDIFF(promised_delivery_date, ship_date)
                 - lead_time_days >= 2
            THEN total_logistics_cost
        END) AS expedited_cost,
        SUM(CASE
            WHEN expedite_fee_usd > 0
             AND DATEDIFF(promised_delivery_date, ship_date)
                 - lead_time_days >= 2
            THEN gross_weight_kg
        END) AS expedited_weight,
        SUM(CASE
            WHEN expedite_fee_usd = 0
            THEN total_logistics_cost
        END) AS standard_cost,
        SUM(CASE
            WHEN expedite_fee_usd = 0
            THEN gross_weight_kg
        END) AS standard_weight
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND route_id IN (SELECT route_id FROM qualifying_routes)
    GROUP BY route_id
)
SELECT
    route_id,
    ROUND(expedited_cost / NULLIF(expedited_weight, 0), 2)
        AS expedited_cost_per_kg,
    ROUND(standard_cost / NULLIF(standard_weight, 0), 2)
        AS standard_cost_per_kg
FROM route_comparison
ORDER BY route_id;

-- Estimate a conservative cost-saving scenario
WITH route_standard AS (
    SELECT
        route_id,
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS standard_cost_per_kg
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND expedite_fee_usd = 0
    GROUP BY route_id
),
qualifying_shipments AS (
    SELECT
        v.shipment_id,
        v.route_id,
        v.gross_weight_kg,
        v.total_logistics_cost,
        v.expedite_fee_usd,
        rs.standard_cost_per_kg
    FROM vw_logistics_master v
    JOIN route_standard rs
        ON v.route_id = rs.route_id
    WHERE v.transport_mode = 'Air'
      AND v.expedite_fee_usd > 0
      AND DATEDIFF(v.promised_delivery_date, v.ship_date)
          - v.lead_time_days >= 2
)
SELECT
    COUNT(shipment_id) AS qualifying_shipments,
    ROUND(SUM(total_logistics_cost), 2) AS current_cost,
    ROUND(SUM(gross_weight_kg * standard_cost_per_kg), 2)
        AS hypothetical_standard_cost,
    ROUND(
        SUM(total_logistics_cost)
        - SUM(gross_weight_kg * standard_cost_per_kg), 2
    ) AS hypothetical_savings
FROM qualifying_shipments;

-- Validate the opportunity by route
WITH route_standard AS (
    SELECT
        route_id,
        SUM(total_logistics_cost) /
        NULLIF(SUM(gross_weight_kg), 0) AS standard_cost_per_kg
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND expedite_fee_usd = 0
    GROUP BY route_id
),
qualifying_shipments AS (
    SELECT
        v.route_id,
        v.gross_weight_kg,
        v.total_logistics_cost,
        rs.standard_cost_per_kg
    FROM vw_logistics_master v
    JOIN route_standard rs
        ON v.route_id = rs.route_id
    WHERE v.transport_mode = 'Air'
      AND v.expedite_fee_usd > 0
      AND DATEDIFF(v.promised_delivery_date, v.ship_date)
          - v.lead_time_days >= 2
)
SELECT
    route_id,
    COUNT(*) AS shipment_count,
    ROUND(SUM(total_logistics_cost), 2) AS current_cost,
    ROUND(
        SUM(gross_weight_kg * standard_cost_per_kg), 2
    ) AS hypothetical_cost,
    ROUND(
        SUM(total_logistics_cost)
        - SUM(gross_weight_kg * standard_cost_per_kg), 2
    ) AS potential_savings
FROM qualifying_shipments
GROUP BY route_id
ORDER BY potential_savings DESC;

-- Savings opportunity by route
SELECT
    DATEDIFF(promised_delivery_date, ship_date)
        - lead_time_days AS delivery_buffer_days,
    COUNT(shipment_id) AS shipment_count,
    ROUND(SUM(expedite_fee_usd), 2) AS total_expedite_cost,
    ROUND(AVG(expedite_fee_usd), 2) AS avg_expedite_fee,
    ROUND(AVG(otif_flag) * 100, 2) AS otif_percentage
FROM vw_logistics_master
WHERE transport_mode = 'Air'
  AND expedite_fee_usd > 0
GROUP BY
    DATEDIFF(promised_delivery_date, ship_date)
        - lead_time_days
ORDER BY delivery_buffer_days;

-- Final SQL validation: Where should management act first?
SELECT
    CASE
        WHEN DATEDIFF(promised_delivery_date, ship_date)
             - lead_time_days < 0
            THEN 'Late Delivery'
        WHEN DATEDIFF(promised_delivery_date, ship_date)
             - lead_time_days = 0
            THEN 'Zero Buffer'
        WHEN DATEDIFF(promised_delivery_date, ship_date)
             - lead_time_days = 1
            THEN '1 Day Buffer'
        ELSE '2 Days Buffer'
    END AS buffer_category,

    COUNT(shipment_id) AS total_shipments,

    ROUND(SUM(total_logistics_cost), 2)
        AS total_logistics_cost,

    ROUND(SUM(expedite_fee_usd), 2)
        AS total_expedite_cost,

    ROUND(AVG(cost_per_kg), 2)
        AS avg_cost_per_kg,

    ROUND(AVG(otif_flag) * 100, 2)
        AS otif_percentage

FROM vw_logistics_master
WHERE transport_mode = 'Air'
  AND expedite_fee_usd > 0

GROUP BY buffer_category
ORDER BY
    CASE buffer_category
        WHEN 'Late Delivery' THEN 1
        WHEN 'Zero Buffer' THEN 2
        WHEN '1 Day Buffer' THEN 3
        WHEN '2 Days Buffer' THEN 4
    END;
    
-- Identify overlapping opportunities
WITH forwarder_performance AS (
    SELECT
        route_id,
        forwarder_id,
        COUNT(*) AS shipment_count,
        SUM(total_logistics_cost) /
            NULLIF(SUM(gross_weight_kg), 0) AS cost_per_kg,
        AVG(otif_flag) * 100 AS otif_pct
    FROM vw_logistics_master
    GROUP BY route_id, forwarder_id
),

eligible_forwarders AS (
    SELECT
        route_id,
        forwarder_id,
        cost_per_kg,
        ROW_NUMBER() OVER (
            PARTITION BY route_id
            ORDER BY cost_per_kg ASC
        ) AS rn
    FROM forwarder_performance
    WHERE shipment_count >= 20
      AND otif_pct >= 95
),

eligible_routes AS (
    SELECT DISTINCT route_id
    FROM eligible_forwarders
    WHERE rn = 1
),

expedited_shipments AS (
    SELECT
        shipment_id,
        route_id,
        total_logistics_cost,
        expedite_fee_usd
    FROM vw_logistics_master
    WHERE transport_mode = 'Air'
      AND expedite_fee_usd > 0
      AND DATEDIFF(promised_delivery_date, ship_date)
          - lead_time_days >= 2
)

SELECT
    COUNT(*) AS qualifying_expedited_shipments,

    SUM(
        CASE WHEN er.route_id IS NOT NULL
             THEN 1 ELSE 0 END
    ) AS shipments_on_eligible_routes,

    SUM(
        CASE WHEN er.route_id IS NULL
             THEN 1 ELSE 0 END
    ) AS shipments_outside_eligible_routes,

    ROUND(SUM(es.total_logistics_cost), 2)
        AS total_current_cost,

    ROUND(SUM(
        CASE WHEN er.route_id IS NOT NULL
             THEN es.expedite_fee_usd ELSE 0 END
    ), 2) AS overlapping_expedite_fees

FROM expedited_shipments es
LEFT JOIN eligible_routes er
    ON es.route_id = er.route_id;
    
