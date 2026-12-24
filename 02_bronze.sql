use role accountadmin;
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

  CREATE OR REPLACE notification integration flow_bridge_notification_integratation_int
  enable=true
  type=queue
  notification_provider=azure_storage_queue
  azure_storage_queue_primary_uri=''
  azure_tenant_id='';
  desc integration flow_bridge_notification_integratation_int;
grant usage on integration flow_bridge_notification_integratation_int to role sysadmin;
grant usage on integration flowbridge_adls_integration to role sysadmin;
use role sysadmin;
use database flowbridge_dev_db;
use schema flowbridge_dev_db.bronze_sch;

create file format if not exists bronze_sch.json_file_format
type=json
strip_outer_array=true;

desc file format bronze_sch.json_file_format;

create stage if not exists bronze_sch.adls_raw_stg
url=''
storage_integration=flowbridge_adls_integration
file_format=json_file_format;

list @bronze_sch.adls_raw_stage;
create or replace transient table bronze_sch.raw_orders(
    row_data variant,
    ingested_at timestamp_ntz default CURRENT_TIMESTAMP(),
    file_name string,
    file_row_number number,
    load_id string default uuid_string()
);

create pipe if not exists bronze_Sch.supply_chain_pipe
    auto_ingest=true
    integration=flow_bridge_notification_integratation_int
as
    copy into bronze_sch.raw_orders(
        row_data,
        file_name,
        file_row_number
    )
from(
    select $1,
    metadata$filename,
    metadata$file_row_number
    from @bronze_sch.adls_raw_stg
)file_format=(format_name='bronze_sch.json_file_format');


select system$pipe_status('bronze_sch.supply_chain_pipe');
show pipes;

alter pipe bronze_sch.supply_chain_pipe refresh;

select * from bronze_sch.raw_orders;
select * from table(information_schema.copy_history(
        table_name => 'BRONZE_SCH.RAW_ORDERS',
        start_time => dateadd(hours, -1, current_timestamp())
));