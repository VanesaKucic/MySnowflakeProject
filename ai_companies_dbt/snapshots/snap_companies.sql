{% snapshot snap_companies %}

{{
    config(
        target_schema='snapshots',
        unique_key='company_name',
        strategy='check',
        check_cols=['organization', 'company_type', 'product_domain']
    )
}}

SELECT
    company_name,
    organization,
    company_type,
    product_domain
FROM {{ ref('stg_ai_companies') }}

{% endsnapshot %}