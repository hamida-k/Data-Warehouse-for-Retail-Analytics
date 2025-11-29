----------------- Business data schema tables ------------

CREATE TABLE business_data.clients (
    client_code     CHAR(5),
    company         VARCHAR(40) NOT NULL,
    address         VARCHAR(60) NOT NULL,
    city            VARCHAR(30) NOT NULL,
    postal_code     VARCHAR(10) NOT NULL,
    country         VARCHAR(15) NOT NULL,
    phone           VARCHAR(24) NOT NULL,
    fax             VARCHAR(24),
    CONSTRAINT pk_bd_clients PRIMARY KEY (client_code)
);

CREATE TABLE business_data.employees (
    employee_no      INTEGER ,
    reports_to       INTEGER,
    last_name        VARCHAR(40) NOT NULL,
    first_name       VARCHAR(30) NOT NULL,
    job_title        VARCHAR(30) NOT NULL,
    title            VARCHAR(5) NOT NULL,
    birth_date       DATE        NOT NULL,
    hire_date        DATE        NOT NULL DEFAULT CURRENT_DATE,
    salary           NUMERIC(8,2) NOT NULL,
    commission       NUMERIC(8,2),
    CONSTRAINT pk_bd_employees PRIMARY KEY (employee_no)
);

CREATE TABLE business_data.suppliers (
    supplier_no      INTEGER,
    company          VARCHAR(40) NOT NULL,
    address          VARCHAR(60) NOT NULL,
    city             VARCHAR(30) NOT NULL,
    postal_code      VARCHAR(10) NOT NULL,
    country          VARCHAR(15) NOT NULL,
    phone            VARCHAR(24) NOT NULL,
    fax              VARCHAR(24),
    CONSTRAINT pk_bd_suppliers PRIMARY KEY (supplier_no)
);

CREATE TABLE business_data.categories (
    category_code     INTEGER,
    category_name     VARCHAR(25) NOT NULL,
    description       VARCHAR(100) NOT NULL,
    CONSTRAINT pk_bd_categories PRIMARY KEY (category_code)
);

CREATE TABLE business_data.products (
    product_ref      INTEGER,
    product_name     VARCHAR(40) NOT NULL,
    supplier_no      INTEGER     NOT NULL,
    category_code    INTEGER     NOT NULL,
    quantity         VARCHAR(30),
    unit_price       NUMERIC(8,2) NOT NULL,
    units_in_stock   INTEGER,
    units_on_order   INTEGER,
    discontinued     BOOLEAN,
    CONSTRAINT pk_bd_product PRIMARY KEY (product_ref),

    CONSTRAINT fk_bd_products_suppliers FOREIGN KEY (supplier_no)
        REFERENCES business_data.suppliers (supplier_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_bd_products_categories FOREIGN KEY (category_code)
        REFERENCES business_data.categories (category_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
    
);

CREATE TABLE business_data.orders (
    order_no         INTEGER,
    client_code      CHAR(5)     NOT NULL,
    employee_no      INTEGER     NOT NULL,
    order_date       DATE        NOT NULL,
    shipping_date    DATE,
    shipping_fee     NUMERIC(8,2),
    CONSTRAINT pk_bd_orders PRIMARY KEY (order_no),

    CONSTRAINT fk_bd_orders_clients FOREIGN KEY (client_code)
        REFERENCES business_data.clients(client_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_bd_orders_employees FOREIGN KEY (employee_no)
        REFERENCES business_data.employees(employee_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE business_data.order_details (
    order_no         INTEGER     NOT NULL,
    product_ref      INTEGER     NOT NULL,
    unit_price       NUMERIC(8,2) NOT NULL,
    quantity         INTEGER      NOT NULL,
    discount         REAL         NOT NULL,
    CONSTRAINT pk_bd_order_details PRIMARY KEY (order_no, product_ref),

    CONSTRAINT fk_order_details_orders FOREIGN KEY (order_no)
        REFERENCES business_data.orders(order_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_order_details_products FOREIGN KEY (product_ref)
        REFERENCES business_data.products(product_ref)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


----------------- Geograpgy schema tables ------------

CREATE TABLE geography.countries (
    country VARCHAR(100),
    currency VARCHAR(50) NOT NULL,
    capital_city VARCHAR(50) NOT NULL,
    region VARCHAR(50),
    continent VARCHAR(20) NOT NULL,
    CONSTRAINT pk_geography_countries PRIMARY KEY (country)
);

----------------- After sales services schema tables ------------

CREATE TABLE after_sales_services.service_orders (
    order_no INTEGER,
    order_date DATE,
    processing_delay INTEGER,
    CONSTRAINT pk_asSERV_service_orders PRIMARY KEY (order_no)
);

CREATE TABLE after_sales_services.service_products (
    product_no INTEGER,
    packaging VARCHAR(30),
    demand_frequency VARCHAR(15),
    CONSTRAINT pk_asSERV_service_products PRIMARY KEY (product_no)
);

CREATE TABLE after_sales_services.service_agents (
    agent_no INTEGER,
    last_name VARCHAR(20),
    first_name VARCHAR(20),
    hire_date DATE,
    department VARCHAR(30),
    CONSTRAINT pk_asSERV_service_agents PRIMARY KEY (agent_no)
);

CREATE TABLE after_sales_services.service_requests (
    request_no INTEGER,
    call_start TIMESTAMP,
    call_end TIMESTAMP,
    client_satisfaction INTEGER,
    request_description VARCHAR(100),
    request_type VARCHAR(100),
    order_no INTEGER,
    product_no INTEGER,
    agent_no INTEGER ,

    CONSTRAINT pk_asSERV_service_requests PRIMARY KEY (request_no),

    CONSTRAINT fk_asSERV_requests_orders FOREIGN KEY (order_no)
        REFERENCES after_sales_services.service_orders(order_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_asSERV_requests_products FOREIGN KEY (product_no)
        REFERENCES after_sales_services.service_products(product_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_asSERV_requests_agents FOREIGN KEY (agent_no)
        REFERENCES after_sales_services.service_agents(agent_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE

);


----------------- Analyst schema tables ------------


CREATE TABLE analyst.analyst_categories (
    category_code INTEGER,
    category_name VARCHAR(25),
    CONSTRAINT pk_analyst_categories PRIMARY KEY (category_code)
);

CREATE TABLE analyst.analyst_demand_frequencies (
    demand_frequency_code INTEGER GENERATED ALWAYS AS IDENTITY,
    demand_frequency_label VARCHAR(15),
    CONSTRAINT pk_analyst_demand_frequencies PRIMARY KEY (demand_frequency_code)
);

CREATE TABLE analyst.analyst_products (
    product_code INTEGER,
    packaging VARCHAR(30),
    demand_frequency VARCHAR(15),
    price NUMERIC(8,2),
    category_code INTEGER,
    demand_frequency_code INTEGER,
    CONSTRAINT pk_analyst_products PRIMARY KEY (product_code),

    CONSTRAINT fk_analyst_products_categories FOREIGN KEY (category_code)
        REFERENCES analyst.analyst_categories(category_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_analyst_products_demand_frequencies FOREIGN KEY (demand_frequency_code)
        REFERENCES analyst.analyst_demand_frequencies(demand_frequency_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);





CREATE TABLE analyst.analyst_years (
    year_code INTEGER GENERATED ALWAYS AS IDENTITY,
    year INTEGER,
    year_label VARCHAR(50),
    CONSTRAINT pk_analyst_years PRIMARY KEY (year_code)
);

CREATE TABLE analyst.analyst_months (
    month_code INTEGER GENERATED ALWAYS AS IDENTITY,
    month_name VARCHAR(20),
    year_code INTEGER,
    CONSTRAINT pk_analyst_months PRIMARY KEY (month_code),

    CONSTRAINT fk_analyst_months_years FOREIGN KEY (year_code)
        REFERENCES analyst.analyst_years(year_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


CREATE TABLE analyst.analyst_request_dates (
    date_id INT GENERATED ALWAYS AS IDENTITY,
    request_date DATE,
    month_code INTEGER,
    CONSTRAINT pk_analyst_request_dates PRIMARY KEY (date_id),

    CONSTRAINT fk_analyst_request_dates_months FOREIGN KEY (month_code)
        REFERENCES analyst.analyst_months(month_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);



CREATE TABLE analyst.analyst_services (
    service_no INTEGER GENERATED ALWAYS AS IDENTITY,
    service_name VARCHAR(30),
    CONSTRAINT pk_analyst_services PRIMARY KEY (service_no)
);


CREATE TABLE analyst.analyst_agents (
    agent_no INTEGER,
    last_name VARCHAR(20),
    first_name VARCHAR(20),
    years_of_service INTEGER,
    service_no INTEGER,
    CONSTRAINT pk_analyst_agents PRIMARY KEY (agent_no),

    CONSTRAINT fk_analyst_agents_services FOREIGN KEY (service_no)
        REFERENCES analyst.analyst_services(service_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);




CREATE TABLE analyst.analyst_zones (
    zone_no INT GENERATED ALWAYS AS IDENTITY,
    zone_name VARCHAR(30),
    CONSTRAINT pk_analyst_zones PRIMARY KEY (zone_no)
);

CREATE TABLE analyst.analyst_countries (
    country_no INT GENERATED ALWAYS AS IDENTITY,
    country_name VARCHAR(15),
    zone_no INTEGER,
    CONSTRAINT pk_analyst_countries PRIMARY KEY (country_no),

    CONSTRAINT fk_analyst_countries_zones FOREIGN KEY (zone_no)
        REFERENCES analyst.analyst_zones(zone_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE analyst.analyst_cities (
    city_no INT GENERATED ALWAYS AS IDENTITY,
    city_name VARCHAR(30),
    country_no INTEGER,
    CONSTRAINT pk_analyst_cities PRIMARY KEY (city_no),

    CONSTRAINT fk_analyst_cities_countries FOREIGN KEY (country_no)
        REFERENCES analyst.analyst_countries(country_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);


CREATE TABLE analyst.analyst_clients (
    client_no CHAR(5),
    client_address VARCHAR(60),
    city_no INTEGER,
    CONSTRAINT pk_analyst_clients PRIMARY KEY (client_no),

    CONSTRAINT fk_analyst_clients_cities FOREIGN KEY (city_no)
        REFERENCES analyst.analyst_cities(city_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);



CREATE TABLE analyst.analyst_request_types (
    request_type_no INT GENERATED ALWAYS AS IDENTITY,
    request_type VARCHAR(50) NOT NULL,
    CONSTRAINT pk_analyst_request_types PRIMARY KEY (request_type_no)
);








