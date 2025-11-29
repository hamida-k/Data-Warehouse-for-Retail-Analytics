----------------- Business data schema tables ------------

COPY business_data.clients
FROM 'data\business_data_CLIENTS.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.employees
FROM 'data\business_data_EMPLOYEES.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.suppliers
FROM 'data\business_data_SUPPLIERS.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.categories
FROM 'data\business_data_CATEGORIES.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.products
FROM 'data\business_data_PRODUCTS.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.orders
FROM 'data\business_data_ORDERS.csv'
WITH (FORMAT csv, HEADER true);

COPY business_data.order_details
FROM 'data\business_data_ORDERS_DETAILS.csv'
WITH (FORMAT csv, HEADER true);

----------------- Geography schema tables ------------

COPY geography.countries
FROM 'data\geography_COUNTRIES.csv'
WITH (FORMAT csv, HEADER true);

----------------- After sales services schema tables ------------

INSERT INTO after_sales_services.service_orders (order_no, order_date, processing_delay)
SELECT 
    order_no,
    order_date,
    shipping_date - order_date AS processing_delay
FROM business_data.orders;


INSERT INTO after_sales_services.service_products (product_no, packaging, demand_frequency)
SELECT 
    product_ref,
    quantity,
    CASE
        WHEN product_ref BETWEEN 1 AND 20 THEN 'normal'
        WHEN product_ref BETWEEN 21 AND 40 THEN 'high'
        WHEN product_ref BETWEEN 41 AND 60 THEN 'rare'
        WHEN product_ref BETWEEN 61 AND 77 THEN 'occasional'
        ELSE 'unknown'
    END
FROM business_data.products;


COPY after_sales_services.service_agents
FROM 'data\after_sales_services_AGENTS.csv'
WITH (FORMAT csv, HEADER true);


WITH base_seed AS (
  SELECT
    ROW_NUMBER() OVER ()                               AS request_no,
    od.order_no,
    od.product_ref,
    (FLOOR(RANDOM()*10)::INT + 1)                      AS agent_no, -- 1..10
    odr.order_date + ((35 + FLOOR(RANDOM() * 11)) * INTERVAL '1 day') AS call_start,
    (RANDOM() > 0.5)::INT                              AS client_satisfaction,
    
    (ARRAY[
      'Package broken',
      'Missing parts',
      'Wrong product received',
      'Late delivery',
      'Color mismatch',
      'User manual not included'
    ])[FLOOR(RANDOM()*6)::INT + 1]                     AS request_description,
    
    (ARRAY[
      'product damaged',
      'product not working',
      'product expired',
      'product non-compliant'
    ])[FLOOR(RANDOM()*4)::INT + 1]                     AS request_type
  FROM business_data.order_details od
  JOIN business_data.orders odr ON odr.order_no = od.order_no
  JOIN after_sales_services.service_orders so ON od.order_no = so.order_no
  JOIN after_sales_services.service_products sp ON od.product_ref = sp.product_no
)
INSERT INTO after_sales_services.service_requests (
  request_no, call_start, call_end, client_satisfaction,
  request_description, request_type, order_no, product_no, agent_no
)
SELECT
  request_no,
  call_start,
  call_start + (RANDOM() * INTERVAL '10 minutes') AS call_end,
  client_satisfaction,
  request_description,
  request_type,
  order_no,
  product_ref,
  agent_no
FROM base_seed;


----------------- Analyst schema tables ------------

INSERT INTO analyst.analyst_categories (
    category_code,
    category_name
)
SELECT
    category_code,
    category_name
FROM business_data.categories;



INSERT INTO analyst.analyst_demand_frequencies (demand_frequency_label)
SELECT
    demand_frequency
FROM (
    SELECT DISTINCT demand_frequency
    FROM after_sales_services.service_products
    WHERE demand_frequency IS NOT NULL
) AS freqs;



INSERT INTO analyst.analyst_products (
    product_code,
    packaging,
    demand_frequency,
    price,
    category_code,
    demand_frequency_code
)
SELECT
    bp.product_ref AS product_code,
    sp.packaging,
    sp.demand_frequency,
    bp.unit_price AS price,
    bp.category_code,
    NULL  
FROM business_data.products bp
JOIN after_sales_services.service_products sp
    ON bp.product_ref = sp.product_no;

UPDATE analyst.analyst_products ap
SET demand_frequency_code = df.demand_frequency_code
FROM analyst.analyst_demand_frequencies df
WHERE ap.demand_frequency = df.demand_frequency_label;


INSERT INTO analyst.analyst_years (year, year_label)
SELECT
    extracted_year,
    'Year ' || extracted_year AS year_label
FROM (
    SELECT DISTINCT EXTRACT(YEAR FROM call_start)::INT AS extracted_year
    FROM after_sales_services.service_requests
    WHERE call_start IS NOT NULL
) AS years;



INSERT INTO analyst.analyst_months (month_name, year_code)
SELECT
    TRIM(TO_CHAR(month_start, 'Month')) AS month_name,
    ay.year_code
FROM (
    SELECT DISTINCT DATE_TRUNC('month', call_start)::DATE AS month_start
    FROM after_sales_services.service_requests sr
    WHERE call_start IS NOT NULL
) AS months
JOIN analyst.analyst_years ay
    ON ay.year = EXTRACT(YEAR FROM months.month_start)::INT;



INSERT INTO analyst.analyst_request_dates (request_date, month_code)
SELECT
    DISTINCT CAST(call_start AS DATE),
    m.month_code
FROM after_sales_services.service_requests s
JOIN analyst.analyst_years y
    ON y.year = EXTRACT(YEAR FROM s.call_start)
JOIN analyst.analyst_months m
    ON m.year_code = y.year_code
   AND LOWER(m.month_name) = LOWER(TO_CHAR(s.call_start, 'FMMonth'));



INSERT INTO analyst.analyst_services  (service_name)
SELECT
    s.department
FROM (
    SELECT DISTINCT department
    FROM after_sales_services.service_agents
    WHERE department IS NOT NULL
) AS s;



INSERT INTO analyst.analyst_agents (agent_no, last_name, first_name, years_of_service, service_no)
SELECT
    sa.agent_no,
    sa.last_name,
    sa.first_name,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, sa.hire_date))::INT AS years_of_service,
    s.service_no
FROM after_sales_services.service_agents sa
JOIN analyst.analyst_services s
    ON sa.department = s.service_name;



INSERT INTO analyst.analyst_zones (
    zone_name
)
SELECT DISTINCT gc.region
FROM geography.countries gc
JOIN business_data.clients c
    ON LOWER(TRIM(c.country)) = LOWER(TRIM(gc.country));



INSERT INTO analyst.analyst_countries (country_name, zone_no)
SELECT DISTINCT
    TRIM(cl.country) AS country_name,
    z.zone_no
FROM business_data.clients cl
JOIN geography.countries gc
    ON LOWER(TRIM(cl.country)) = LOWER(TRIM(gc.country))
JOIN analyst.analyst_zones z
    ON TRIM(gc.region) = TRIM(z.zone_name);



INSERT INTO analyst.analyst_cities (city_name, country_no)
SELECT DISTINCT cl.city , ac.country_no
FROM business_data.clients cl
JOIN analyst.analyst_countries ac
    ON LOWER(TRIM(ac.country_name)) = LOWER(TRIM(cl.country));



INSERT INTO analyst.analyst_clients (client_no ,client_address,city_no)
SELECT DISTINCT bc.client_code , bc.address , ac.city_no 
FROM business_data.clients bc
JOIN business_data.orders o
	ON bc.client_code = o.client_code
JOIN analyst.analyst_cities ac
    ON bc.city = ac.city_name;
	


INSERT INTO analyst.analyst_request_types (request_type)
SELECT DISTINCT request_type
FROM after_sales_services.service_requests
ORDER BY request_type;




