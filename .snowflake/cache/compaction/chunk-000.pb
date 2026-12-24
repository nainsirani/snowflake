
O
	README.md# snowflake
snowflake
*
®ù©Ù 15e8f4825d3021efafd0234846dc4369
Æ
02_bronze.sqlˆuse role accountadmin;
use database flowbridge_dev_db;

create storage integration if not exists flowbridge_adls_integration
  type = external_stage
  storage_provider = 'AZURE'
  enabled = true
  azure_tenant_id = '<your_tenant_id>'
  storage_allowed_locations = (
    'azure://<account>.blob.core.windows.net/<container1>/',
    'azure://<account>.blob.core.windows.net/<container2>/'
  );
*
‡«­Ù b03c3547f253b776c4514c9e03c0bff7
š
01_account_setup.sqlÕuse role accountadmin;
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
show resource monitors;*
ã™­Ù 1f3972f1c62a9acc41bcd95ee4f5c01d