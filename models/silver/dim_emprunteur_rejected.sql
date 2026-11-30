SELECT
    se.id_emprunteur,
    se.lb_civilite_emprunteur,
    se.lb_nom_emprunteur,
    se.lb_prenom_emprunteur,
    se.dt_naissance_emprunteur,
    se.lb_email_emprunteur,
    se.cd_postal_emprunteur,
    se.cd_statut_emprunteur,
    se.cd_type_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
       when not exists (
           select 1
           from {{ ref('dim_postal_code') }} pc
           where pc.cd_postal = se.cd_postal_emprunteur
       ) then 'code postal inconnu'
       when ste.cd_statut_emprunteur is null then 'manque statut emprunteur'
       when te.cd_type_emprunteur is null then 'manque type emprunteur'
    end as rejected_reason
from {{ ref('snap_emprunteur') }} se
     left outer join {{ ref('dim_statut_emprunteur') }} ste
        on se.cd_statut_emprunteur = ste.cd_statut_emprunteur
     left outer join {{ ref('dim_type_emprunteur') }} te
        on se.cd_type_emprunteur = te.cd_type_emprunteur
where ste.cd_statut_emprunteur is null
   or not exists (
       select 1
       from {{ ref('dim_postal_code') }} pc
       where pc.cd_postal = se.cd_postal_emprunteur
   )
   or te.cd_type_emprunteur is null