use role accountadmin;
create database if not exists flowbridge_dev_db;
create database if not exists flowbridge_prod_db;
create schema if not exists flowbridge_dev_db.bronze_sch;
create schema if not exists flowbridge_dev_db.silver_sch;
create schema if not exists flowbridge_dev_db.gold_sch;
create schema if not exists flowbridge_dev_db.serving_sch;

create schema if not exists flowbridge_prod_db.bronze_sch;
create schema if not exists flowbridge_prod_db.silver_sch;
create schema if not exists flowbridge_prod_db.gold_sch;
create schema if not exists flowbridge_prod_db.serving_sch;

CREATE warehouse if not exists flowbridge_pipeline_wh
warehouse_size='x-small'
auto_suspend=60
auto_resume=true;

CREATE OR REPLACE warehouse  flowbridge_analytics_wh
warehouse_size='x-small'
auto_suspend=60
auto_resume=true;

CREATE OR REPLACE RESOURCE monitor flowbridge_pipeline_rm
with credit_quota=20
frequency=monthly
start_timestamp=immediately
triggers 
    on 75 percent do notify
    on 90 percent do notify
    on 100 percent do suspend;

CREATE OR REPLACE RESOURCE monitor flowbridge_analytics_rm
with credit_quota=20
frequency=monthly
start_timestamp=immediately
triggers 
    on 75 percent do notify
    on 90 percent do notify
    on 100 percent do suspend;

ALTER warehouse flowbridge_pipeline_wh set resource_monitor=flowbridge_pipeline_rm;
ALTER warehouse flowbridge_analytics_wh set resource_monitor=flowbridge_analytics_rm;

use role accountadmin;

grant execute task on account to role sysadmin;
grant usage on warehouse flowbridge_pipeline_wh to role sysadmin;
grant usage on warehouse flowbridge_analytics_wh to role sysadmin;

grant all privileges on database flowbridge_dev_db to role sysadmin;
grant all privileges on database flowbridge_prod_db to role sysadmin;

grant all privileges on all schemas
 in database flowbridge_dev_db to role sysadmin;

grant all privileges on all schemas
 in database flowbridge_prod_db to role sysadmin;
show databases like 'flow%';
show resource monitors;