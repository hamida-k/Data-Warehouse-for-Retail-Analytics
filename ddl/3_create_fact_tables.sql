CREATE TABLE analyst.analyst_satisfaction (
    product_code INTEGER,
    client_no CHAR(5),
    date_id INTEGER,
    request_type_no INTEGER,
    agent_no INTEGER,
    satisfied_calls_nbr INTEGER,
    satisfied_calls_duration INTEGER,
    satisfaction_nbr_rate NUMERIC(6,2),
    satisfaction_duration_rate NUMERIC(6,2),
    CONSTRAINT pk_analyst_satisfaction PRIMARY KEY (product_code, client_no, date_id, request_type_no, agent_no),

    CONSTRAINT fk_analyst_satisfaction_products FOREIGN KEY (product_code)
        REFERENCES analyst.analyst_products(product_code)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_analyst_satisfaction_clients FOREIGN KEY (client_no)
        REFERENCES analyst.analyst_clients(client_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_analyst_satisfaction_request_dates FOREIGN KEY (date_id)
        REFERENCES analyst.analyst_request_dates(date_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_analyst_satisfaction_request_types FOREIGN KEY (request_type_no)
        REFERENCES analyst.analyst_request_types(request_type_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    
    CONSTRAINT fk_analyst_satisfaction_agents FOREIGN KEY (agent_no)
        REFERENCES analyst.analyst_agents(agent_no)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);