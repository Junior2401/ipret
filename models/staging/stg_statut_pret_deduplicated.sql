with cleaned_statut_pret as (
    select
        nullif(trim(CD_STATUT_PRET), '') as CD_STATUT_PRET,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_STATUT_PRET') }}), '\\s+', ' ')), '') as LB_STATUT_PRET
    from {{ source('bronze', 'STATUT_PRET') }}
)
select *,
       row_number() over (
            partition by CD_STATUT_PRET
            order by LB_STATUT_PRET
       ) as rn
from cleaned_statut_pret
