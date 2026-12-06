
# Login Security and Fraud Detection Database

A MySQL project that stores and analyses login activity to spot suspicious
logins, failed attempts and fraud.

## Database
15 tables: users, devices, locations, network_info, login_events, login_risk,
fraud_reports, sessions, user_activity_summary, audit_log,
authentication_methods, security_alerts, blacklisted_ips, trusted_devices,
password_reset_requests. Primary and foreign keys connect them.

## What the queries cover
- Filtering, sorting, GROUP BY and HAVING
- Joins (inner, left, right)
- Subqueries
- CTEs
- Window functions (RANK, DENSE_RANK, ROW_NUMBER, LAG, LEAD, NTILE)
- Stored procedures

## Files
- mysqlproject.sql: creates all 15 tables (with primary and foreign keys) and has the 45 questions with queries
- login_*.sql: the data for each table, exported from MySQL

## How to run
1. Open MySQL Workbench.
2. Run mysqlproject.sql to create the tables.
3. Run each login_*.sql file to load the data.
4. Run the queries in mysqlproject.sql.
