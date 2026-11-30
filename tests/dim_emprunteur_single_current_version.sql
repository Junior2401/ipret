select
    id_emprunteur
from {{ ref('dim_emprunteur') }}
group by id_emprunteur
having count_if(is_current_version = 1) != 1
