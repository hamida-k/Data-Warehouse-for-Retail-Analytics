INSERT INTO analyst.analyst_satisfaction (
    product_code, client_no, date_id, request_type_no, agent_no , 
	satisfied_calls_nbr, satisfied_calls_duration,
	satisfaction_nbr_rate, satisfaction_duration_rate
    
)
SELECT r.product_no , bdo.client_code , ard.date_id ,rt.request_type_no ,r.agent_no ,
	COUNT(CASE WHEN r.client_satisfaction = 1 THEN 1 END) AS satisfied_calls_nbr,
    COALESCE(
    ROUND(
        SUM(
            CASE WHEN r.client_satisfaction = 1 
                 THEN EXTRACT(EPOCH FROM (r.call_end - r.call_start))
            END
        ), 
    2),
0) AS satisfied_calls_duration,



    COALESCE(
    ROUND(
        COUNT(
            CASE WHEN r.client_satisfaction = 1 THEN 1 END
        ) * 100.0 /
        (
            SELECT COUNT(*) 
            FROM after_sales_services.service_requests 
            WHERE client_satisfaction = 1
        ),
    2),
0) AS satisfaction_nbr_rate,



     COALESCE(
    ROUND(
        SUM(
            CASE WHEN r.client_satisfaction = 1 
                 THEN EXTRACT(EPOCH FROM (r.call_end - r.call_start))
            END
        ) * 100.0 /
        (
            SELECT SUM(
                EXTRACT(EPOCH FROM (call_end - call_start))
            )
            FROM after_sales_services.service_requests 
            WHERE client_satisfaction = 1
        ),
    2),
0) AS satisfaction_duration_rate

FROM after_sales_services.service_requests r
JOIN analyst.analyst_request_types rt
    ON rt.request_type = r.request_type
JOIN business_data.orders bdo
    ON bdo.order_no = r.order_no
JOIN analyst.analyst_request_dates ard
    ON ard.request_date = CAST(r.call_start AS DATE)
GROUP BY r.product_no, bdo.client_code, ard.date_id, rt.request_type_no, r.agent_no;



