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
- login_project_complete.sql: tables and data
- login_project_queries.sql: 45 questions with queries

## How to run
1. Open MySQL Workbench.
2. Run login_project_complete.sql to create the tables and load the data.
3. Run login_project_queries.sql to see the queries.
