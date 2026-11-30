with cleaned_type_emprunteur as
(
    select 
        nullif(trim(CD_TYPE_EMPRUNTEUR), '') as CD_TYPE_EMPRUNTEUR,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_TYPE_EMPRUNTEUR') }}), '\\s+', ' ')), '') as LB_TYPE_EMPRUNTEUR
    from {{ source('bronze', 'TYPE_EMPRUNTEUR') }}
)
select *,
       row_number() over (
            partition by CD_TYPE_EMPRUNTEUR
            order by LB_TYPE_EMPRUNTEUR
       ) as rn
from cleaned_type_emprunteur