use database flowbridge_dev_db;
use role accountadmin;
create storage integration if not exists flowbridge_adls_integratation
type=external_stage
storage_provider='azure'
enabled=true
azure_tenant_id=''
storage_allowed_location='{
    '',
    ''
}