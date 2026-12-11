-- Let's identify the five expedited shipments outside the eligible routes. They may represent a separate opportunity for investigation.
SELECT
    v.shipment_id,
    v.route_id,
    v.customer_name,
    v.forwarder_name,
    ROUND(v.gross_weight_kg, 2) AS gross_weight_kg,
    ROUND(v.total_logistics_cost, 2) AS current_cost,
    ROUND(v.expedite_fee_usd, 2) AS expedite_fee,
    v.lead_time_days,
    DATEDIFF(v.promised_delivery_date, v.ship_date)
        - v.lead_time_days AS delivery_buffer_days,
    v.otif_flag
FROM vw_logistics_master v
WHERE v.transport_mode = 'Air'
  AND v.expedite_fee_usd > 0
  AND DATEDIFF(v.promised_delivery_date, v.ship_date)
      - v.lead_time_days >= 2
  AND v.route_id IN ('R04', 'R10', 'R11', 'R12')
ORDER BY v.expedite_fee_usd DESC;

-- Final SQL check
SELECT
    v.forwarder_name,

    CASE
        WHEN v.expedite_fee_usd > 0
        THEN 'Expedited'
        ELSE 'Non-Expedited'
    END AS shipment_type,

    COUNT(*) AS shipment_count,

    ROUND(
        SUM(v.total_logistics_cost) /
        NULLIF(SUM(v.gross_weight_kg), 0), 2
    ) AS cost_per_kg,

    ROUND(AVG(v.otif_flag) * 100, 2)
        AS otif_percentage,

    ROUND(AVG(v.lead_time_days), 2)
        AS avg_lead_time

FROM vw_logistics_master v

WHERE v.route_id = 'R11'

GROUP BY
    v.forwarder_name,
    shipment_type

ORDER BY
    v.forwarder_name,
    shipment_type;