with cleaned_pret as (
    select
        nullif(trim(ID_PRET), '') as ID_PRET,
        {{ normalize_date('DT_PRET') }} as DT_PRET,
        {{ normalize_amount('MT_PRET') }} as MT_PRET,
        {{ normalize_integer('NB_DUREE_REMBOURSEMENT') }} as NB_DUREE_REMBOURSEMENT,
        {{ normalize_number('TX_INTERET_PRET') }} as TX_INTERET_PRET,
        nullif(trim(CD_TYPE_PRET), '') as CD_TYPE_PRET,
        nullif(trim(ID_EMPRUNTEUR), '') as ID_EMPRUNTEUR,
        nullif(trim(CD_STATUT_PRET), '') as CD_STATUT_PRET,
        nullif(trim(CD_PERIODICITE_REMBOURSEMENT), '') as CD_PERIODICITE_REMBOURSEMENT
    from {{ source('bronze', 'PRET') }}
)
select *,
       row_number() over (
            partition by ID_PRET
            order by
                DT_PRET,
                MT_PRET,
                NB_DUREE_REMBOURSEMENT,
                TX_INTERET_PRET,
                CD_TYPE_PRET,
                ID_EMPRUNTEUR,
                CD_STATUT_PRET,
                CD_PERIODICITE_REMBOURSEMENT
       ) as rn
from cleaned_pret
