with cleaned_emprunteur as (
    select
        nullif(trim(ID_EMPRUNTEUR), '') as ID_EMPRUNTEUR,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_CIVILITE_EMPRUNTEUR') }}), '\\s+', ' ')), '') as LB_CIVILITE_EMPRUNTEUR,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_NOM_EMPRUNTEUR') }}), '\\s+', ' ')), '') as LB_NOM_EMPRUNTEUR,
        nullif(trim(regexp_replace(initcap({{ normalize_utf8_text('LB_PRENOM_EMPRUNTEUR') }}), '\\s+', ' ')), '') as LB_PRENOM_EMPRUNTEUR,
        {{ normalize_date('DT_NAISSANCE_EMPRUNTEUR') }} as DT_NAISSANCE_EMPRUNTEUR,
        nullif(trim({{ normalize_utf8_text('LB_EMAIL_EMPRUNTEUR') }}), '') as LB_EMAIL_EMPRUNTEUR,
        nullif(lpad(trim(CD_POSTAL_EMPRUNTEUR), 5, '0'),  '') as CD_POSTAL_EMPRUNTEUR,
        nullif(trim(CD_TYPE_EMPRUNTEUR), '') as CD_TYPE_EMPRUNTEUR,
        nullif(trim(CD_STATUT_EMPRUNTEUR), '') as CD_STATUT_EMPRUNTEUR
    from {{ source('bronze', 'EMPRUNTEUR') }}
)
select *,
       row_number() over (
            partition by ID_EMPRUNTEUR
            order by
                LB_CIVILITE_EMPRUNTEUR,
                LB_NOM_EMPRUNTEUR,
                LB_PRENOM_EMPRUNTEUR,
                DT_NAISSANCE_EMPRUNTEUR,
                LB_EMAIL_EMPRUNTEUR,
                CD_POSTAL_EMPRUNTEUR,
                CD_TYPE_EMPRUNTEUR,
                CD_STATUT_EMPRUNTEUR
       ) as rn
from cleaned_emprunteur
