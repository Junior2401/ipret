{{ config(alias='dim_emprunteur') }}

select
    e.id_dim_emprunteur,
    e.valid_from,
    e.valid_to,
    e.is_current_version,
    e.id_emprunteur,
    e.lb_civilite_emprunteur,
    e.lb_prenom_emprunteur,
    e.lb_nom_emprunteur,
    e.lb_email_emprunteur,
    e.dt_naissance_emprunteur,
    te.id_dim_type_emprunteur,
    te.lb_type_emprunteur,
    ste.id_dim_statut_emprunteur,
    ste.lb_statut_emprunteur,
    e.cd_postal,
    e.is_postal_code_mapped
from {{ ref('dim_emprunteur') }} e
inner join {{ ref('dim_statut_emprunteur') }} ste
    on e.id_dim_statut_emprunteur = ste.id_dim_statut_emprunteur
inner join {{ ref('dim_type_emprunteur') }} te
    on e.id_dim_type_emprunteur = te.id_dim_type_emprunteur
