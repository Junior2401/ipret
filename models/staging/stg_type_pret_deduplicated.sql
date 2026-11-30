with cleaned_type_pret as (
    select
        nullif(trim(CD_TYPE_PRET), '') as CD_TYPE_PRET,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_TYPE_PRET') }}), '\\s+', ' ')), '') as LB_TYPE_PRET
    from {{ source('bronze', 'TYPE_PRET') }}
)
select *,
       row_number() over (
            partition by CD_TYPE_PRET
            order by LB_TYPE_PRET
       ) as rn
from cleaned_type_pret
