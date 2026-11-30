with cleaned_statut_emprunteur as (
    select
        nullif(trim(CD_STATUT_EMPRUNTEUR), '') as CD_STATUT_EMPRUNTEUR,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_STATUT_EMPRUNTEUR') }}), '\\s+', ' ')), '') as LB_STATUT_EMPRUNTEUR
    from {{ source('bronze', 'STATUT_EMPRUNTEUR') }}
)
select *,
       row_number() over (
            partition by CD_STATUT_EMPRUNTEUR
            order by LB_STATUT_EMPRUNTEUR
       ) as rn
from cleaned_statut_emprunteur
