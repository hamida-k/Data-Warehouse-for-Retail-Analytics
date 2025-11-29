# Data Warehouse for After-Sales Service Analytics

This project is a complete end-to-end **Data Warehouse** built with **PostgreSQL**, designed to analyze after-sales operations, customer satisfaction, agent performance, request patterns and product behavior.  
It follows a **star schema** with one central fact table and multiple conformed dimensions.

---

# Schema Overview


The warehouse integrates data from four main source domains:

- **`after_sales_services`** : raw operational call center data used as a base for transformations into the analytical model. 
- **`business_data`** :  transactional business dataset  
- **`analyst`** – cleaned, conformed dimensional model (star schema)  
- **`geography`** – external country/region reference dataset  

The warehouse follows a **star schema**, where the central **fact table** connects to several **dimension tables**.

---

### **Fact Table**

| Fact Table | Grain | Description |
|------------|--------|-------------|
| `analyst_satisfaction` | One record per **product × client × date × request_type × agent** | Measures satisfaction: call count, total duration, and satisfaction ratio |

This fact table enables in-depth KPIs including:

- Agent satisfaction performance  
- Product complaint analysis  
- Customer satisfaction by city/country/zone  
- Daily/monthly/yearly trends  
- Request type volumes and patterns  
- Average resolution time  
- Product category satisfaction  

---

This schema overview provides a complete documentation snapshot of the data warehouse structure.


---

## ⚙️ How to Run the Project

1. Open **psql**
2. Run the database creation script:
```bash
\i 'scripts/create_database.sql'
```
3. Connect to the new database:
```bash
\c analytics_warehouse
```
4. Run the full setup script (schemas, tables, loads):
```bash
\i 'scripts/full_setup.sql'
```