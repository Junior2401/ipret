select CD_STATUT_EMPRUNTEUR, LB_STATUT_EMPRUNTEUR
from {{ ref('stg_statut_emprunteur_deduplicated') }}
where rn = 1
  and CD_STATUT_EMPRUNTEUR is not null
  and LB_STATUT_EMPRUNTEUR is not null
