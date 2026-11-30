select
    ID_PRET,
    DT_PRET,
    MT_PRET,
    NB_DUREE_REMBOURSEMENT,
    TX_INTERET_PRET,
    CD_TYPE_PRET,
    ID_EMPRUNTEUR,
    CD_STATUT_PRET,
    CD_PERIODICITE_REMBOURSEMENT
from {{ ref('stg_pret_deduplicated') }}
where rn = 1
  and ID_PRET is not null
  and DT_PRET is not null
  and ID_EMPRUNTEUR is not null
