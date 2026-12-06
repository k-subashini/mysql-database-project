use login;

CREATE TABLE users (
    user_id             INT PRIMARY KEY,
    username            VARCHAR(50) ,
    email               VARCHAR(100) ,
    account_created_date DATE ,
    account_status      VARCHAR(20) 
);
CREATE TABLE locations (
    location_id INT PRIMARY KEY,
    country     VARCHAR(50) ,
    city        VARCHAR(50) ,
    timezone    VARCHAR(10) 
);
CREATE TABLE devices (
    device_id   INT PRIMARY KEY,
    device_type VARCHAR(20) ,
    browser     VARCHAR(20) ,
    os          VARCHAR(20) 
);
CREATE TABLE network_info (
    network_id INT PRIMARY KEY,
    ip_address VARCHAR(45) ,
    is_vpn     TINYINT(1) ,
    isp        VARCHAR(50) 
);
CREATE TABLE login_events (
    login_id        INT PRIMARY KEY,
    user_id         INT ,
    device_id       INT ,
    location_id     INT ,
    network_id      INT ,
    login_timestamp DATETIME ,
    login_status    VARCHAR(10) ,
    FOREIGN KEY (user_id)     REFERENCES users(user_id),
	FOREIGN KEY (device_id)   REFERENCES devices(device_id),
	FOREIGN KEY (location_id) REFERENCES locations(location_id),
	FOREIGN KEY (network_id)  REFERENCES network_info(network_id)
    );
 CREATE TABLE login_risk (
    login_id                    INT PRIMARY KEY,
    failed_attempts_last_hour   INT,
    minutes_since_last_login    INT ,
    risk_score                  INT ,
    is_fraud                    INT ,
    FOREIGN KEY (login_id) REFERENCES login_events(login_id)
    );
    CREATE TABLE fraud_reports (
    report_id         INT PRIMARY KEY,
    login_id          INT ,
    fraud_reason      VARCHAR(50) ,
    reported_date     DATETIME ,
    resolution_status VARCHAR(20),
    FOREIGN KEY (login_id) REFERENCES login_events(login_id)
);
CREATE TABLE sessions (
    session_id                INT PRIMARY KEY,
    login_id                  INT  ,
    session_start             DATETIME ,
    session_end               DATETIME,
    session_duration_minutes  INT,
     FOREIGN KEY (login_id) REFERENCES login_events(login_id)
);
CREATE TABLE user_activity_summary (
    user_id              INT PRIMARY KEY,
    total_logins         INT ,
    total_failed_logins  INT ,
    total_fraud_flags    INT ,
    last_login_date      DATETIME,
	FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE audit_log (
    log_id           INT PRIMARY KEY,
    login_id         INT ,
    action           VARCHAR(50) ,
    action_timestamp DATETIME ,
    performed_by     VARCHAR(20),
    FOREIGN KEY (login_id) REFERENCES login_events(login_id)
);
CREATE TABLE authentication_methods (
    auth_id         INT PRIMARY KEY,
    login_id        INT,
    auth_type       VARCHAR(20) ,
    auth_status     VARCHAR(10),
    auth_timestamp  DATETIME,
    FOREIGN KEY (login_id) REFERENCES login_events(login_id)
);
CREATE TABLE security_alerts (
    alert_id         INT PRIMARY KEY,
    login_id         INT ,
    alert_type       VARCHAR(50) ,
    severity         VARCHAR(10) ,
    alert_timestamp  DATETIME ,
    is_acknowledged  TINYINT(1) ,
    FOREIGN KEY (login_id) REFERENCES login_events(login_id)
);
CREATE TABLE blacklisted_ips (
    blacklist_id INT PRIMARY KEY,
    network_id   INT ,
    reason       VARCHAR(50) ,
    date_added   DATE ,
    is_active    INT ,
    FOREIGN KEY (network_id) REFERENCES network_info(network_id)
);
CREATE TABLE trusted_devices (
    trusted_device_id INT PRIMARY KEY,
    user_id           INT ,
    device_id         INT ,
    trusted_since     DATE ,
    last_used_date    DATE,
    is_trusted        INT ,
	FOREIGN KEY (user_id)   REFERENCES users(user_id),
	FOREIGN KEY (device_id) REFERENCES devices(device_id)
);
CREATE TABLE password_reset_requests (
    reset_id      INT PRIMARY KEY,
    user_id       INT ,
    request_date  DATETIME ,
    reset_method  VARCHAR(30) ,
    status        VARCHAR(15),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

select * from users;
select * from locations;
select * from devices; 
select * from network_info;
select * from login_events;
select * from login_risk;
select * from fraud_reports;
select * from sessions;
select * from user_activity_summary;
select * from audit_log;
select * from authentication_methods;
select * from security_alerts;
select * from blacklisted_ips;
select * from trusted_devices;
select * from password_reset_requests;


-- 1. Find users whose account stats is inactive
select * from users where account_status = 'inactive'; 

-- 2.Find login records with a risk score greater than 70
select * from login_risk where risk_score > 70;

-- 3.Display all devices using chrome
select * from devices where browser ='chrome';

-- 4.count how many logins used each auth_type 
select auth_type,count(*) from authentication_methods group by auth_type;

-- 5.Count critical security alerts 
select count(*) as critical_alerts from security_alerts where severity ='critical';

-- 6.Show password reset requests made using SMS OTP
select * from password_reset_requests where reset_method = 'SMS OTP';

-- 7. Show devices marked as not trusted 
select * from trusted_devices where is_trusted = 0;

-- 8. Count trusted devices for each user
select user_id ,count(*) as trusted_devices from trusted_devices group by user_id;

-- 9. Show username and auth_type for every OTP login 
select u.username,am.auth_type from authentication_methods am 
join login_events l on am.login_id = l.login_id
join users u on l.user_id = u.user_id where am.auth_type ='OTP';

-- 10. Display username,city and country for every login
select u.username,lo.city,lo.country from users u 
join login_events le on u.user_id = le.user_id
join locations lo on le.location_id = lo.location_id;

-- 11. Find users who have more than 3 login events 
select user_id ,count(*) as total_logins from login_events group by user_id having count(*) > 3;

-- 12. Find the average risk score
select avg(risk_score) as average_riskscore from login_risk;

-- 13. Count security alerts from each country 
select loc.country ,count(*) as alerts from security_alerts sa
join login_events le on sa.login_id = le.login_id 
join locations loc on loc.location_id = loc.location_id 
group by loc.country;

-- 14. Count failed and successful logins
select login_status , count(*) as logins
from login_events
group by login_status;

-- 15. Find the users with the highest number of fraud flags
 select u.username,ua.total_fraud_flags from users u 
 join user_activity_summary ua on u.user_id = ua.user_id 
 order by ua.total_fraud_flags desc 
 limit 1;
 
 -- 16. Logins with the highest risk score 
 select * from login_risk where risk_score = (select max(risk_score) from login_risk);
 
 -- 17. All users and their login events , incluidng users who never logged in 
 select u.username,le.login_id,le.login_timestamp from users u
 left join login_events le on u.user_id = le.user_id;

-- 18. All users and their login status
select u.username,le.login_id,le.login_status from login_events le 
 right join users u on le.user_id = u.user_id;

-- 19. Find users whose email ends with gmail.com 
select * from users where email like '%gmail.com';

-- 20. Find users whose account was created between january 01 and june 30,2025 
select * from users where account_created_date between '2025-01-01' and '2025-06-30';

-- 21. Rank users based on their total login count
select user_id ,total_logins, rank() 
over(order by total_logins desc) as login_rank from user_activity_summary;

-- 22. Rank users separately within each account status (oldest account first)
select username, account_status, account_created_date, rank()
over(partition by account_status order by account_created_date) as status_rank from users;

-- 23. Find top 3 users with highest number of failed
 select u.username, ua.total_failed_logins from users u 
 join user_activity_summary ua on u.user_id = ua.user_id 
 order by ua.total_failed_logins  desc
 limit 3;
 
-- 24. Find users whose account is suspended
select * from users where account_status = 'suspended'; 


-- 25. Find login events where VPN was used and the login failed
select l.login_id ,l.user_id,l.login_status,n.ip_address,n.is_vpn from login_events as l
join network_info as n on l.network_id = n.network_id 
where n.is_vpn =1  and l.login_status = 'failed';

-- 26. Find users where acounts were created after january 1,2025
select * from users where account_created_date > '2025-01-01';

-- 27. Find users who don't have any trusted devices 
select u.user_id ,u.username from users u 
left join trusted_devices td on u.user_id = td.user_id 
where td.device_id is null;

-- 28. Find active users whose username starts with 'u'
select * from users where account_status = 'active' and username like 'u%';

-- 29. Compare RANH() and DENSE_RANK() for risk scores 
select login_id,risk_score,
rank() over(order by risk_score desc) as risk,
dense_rank() over (order by risk_score desc) as dense_risk from login_risk;


-- 30. Count the number of logins made from each device type
select d.device_type, count(*) as logins from login_events le
join devices d on le.device_id = d.device_id
group by d.device_type;

 
 -- 31. Display the username and IP address for logins where the IP address starts with 192
 select u.username,n.ip_address from users u 
 join login_events le on u.user_id = le.user_id 
 join network_info n on le.network_id = n.network_id 
 where n.ip_address like '192%';
 
 -- 32. Assign a row number to each login for every user,order by login tome from newest to oldest
 select user_id,login_id ,login_timestamp ,row_number() 
 over(partition by user_id 
 order by login_timestamp desc) as login_number 
 from login_events;
 
 -- 33. display login events that occured betwwen specified dates and order them by login time
 select * from login_events where login_timestamp between'2025-01-01' and '2025-12-31 23:59:59'
 order by login_timestamp;
 
 
-- 34. Show all users and their password reset requests, including users with no requests (right join)
select p.reset_id, p.request_date, p.status, u.username from password_reset_requests p
right join users u on p.user_id = u.user_id;


-- 35. Which users have more failed logins than the average user?
with failed_per_user as (
    select user_id, count(*) as failed_logins
    from login_events
    where login_status = 'Failed'
    group by user_id
)
select u.username, f.failed_logins
from failed_per_user f
join users u on f.user_id = u.user_id
where f.failed_logins > (select avg(failed_logins) from failed_per_user)
order by f.failed_logins desc; 


-- 36. Show the 10 highest-risk logins with username, city, country and IP address.
with high_risk as (
    select login_id, risk_score
    from login_risk
    where risk_score > 80
)
select hr.login_id, u.username, lo.city, lo.country, n.ip_address, hr.risk_score
from high_risk hr
join login_events le on hr.login_id = le.login_id
join users u         on le.user_id = u.user_id
join locations lo    on le.location_id = lo.location_id
join network_info n  on le.network_id = n.network_id
order by hr.risk_score desc, hr.login_id
limit 10;


-- 37. CTE: Find users who have more failed logins than the average user
with failed_per_user as (
    select user_id, count(*) as failed_logins
    from login_events
    where login_status = 'Failed'
    group by user_id
)
select u.username, f.failed_logins
from failed_per_user f
join users u on f.user_id = u.user_id
where f.failed_logins > (select avg(failed_logins) from failed_per_user)
order by f.failed_logins desc;


-- 38. Show the total logins, failed logins and failure rate (%) for each country
with country_logins as (
    select lo.country,
           count(*) as total_logins,
           sum(case when le.login_status = 'Failed' then 1 else 0 end) as failed_logins
    from login_events le
    join locations lo on le.location_id = lo.location_id
    group by lo.country
)
select country, total_logins, failed_logins,
       round(failed_logins * 100.0 / total_logins, 2) as failure_rate_percent
from country_logins
order by failure_rate_percent desc;


-- 39. Show the logins with a risk score above 80 along with the username and city
with high_risk as (
    select login_id, risk_score
    from login_risk
    where risk_score > 80
)
select hr.login_id, u.username, lo.city, hr.risk_score
from high_risk hr
join login_events le on hr.login_id = le.login_id
join users u on le.user_id = u.user_id
join locations lo on le.location_id = lo.location_id
order by hr.risk_score desc;


-- 40. Find users who have received at least one critical security alert
select user_id, username
from users
where user_id in (
    select le.user_id
    from login_events le
    join security_alerts sa on le.login_id = sa.login_id
    where sa.severity = 'Critical'
);


-- 41. Find logins whose risk score is higher than the average risk score
select login_id, risk_score
from login_risk
where risk_score > (select avg(risk_score) from login_risk)
order by risk_score desc;


-- 42.  Show each user's login time along with their previous login time
select user_id, login_id, login_timestamp,
       lag(login_timestamp) over(partition by user_id order by login_timestamp) as previous_login
from login_events;


-- 43. Show each user's login time along with their next login time
select user_id, login_id, login_timestamp,
       lead(login_timestamp) over(partition by user_id order by login_timestamp) as next_login
from login_events;


-- 44.Show the login history of a user (user id is given when the procedure is called)
drop procedure if exists sp_user_login_history;
delimiter $$
create procedure sp_user_login_history(in p_user_id int)
begin
    select le.login_id, le.login_timestamp, le.login_status, lo.city, lo.country
    from login_events le
    join locations lo on le.location_id = lo.location_id
    where le.user_id = p_user_id
    order by le.login_timestamp desc;
end$$
delimiter ;

call sp_user_login_history(1000);


-- 45. Show the logins whose risk score is above a limit given by the user
drop procedure if exists sp_high_risk_logins;
delimiter $$
create procedure sp_high_risk_logins(in p_min_score int)
begin
    select lr.login_id, u.username, lr.risk_score, le.login_status
    from login_risk lr
    join login_events le on lr.login_id = le.login_id
    join users u on le.user_id = u.user_id
    where lr.risk_score > p_min_score
    order by lr.risk_score desc;
end$$
delimiter ;

call sp_high_risk_logins(90);




