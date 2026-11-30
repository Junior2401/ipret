with borrower_versions as (
    select
        *,
        min(valid_from) over (partition by id_emprunteur) as first_valid_from
    from {{ ref('dim_emprunteur') }}
),
join_pret as (
    select
        p.id_pret,
        ca.id_dim_calendar,
        e.id_dim_emprunteur,
        p.dt_pret < e.first_valid_from as is_emprunteur_version_fallback,
        tp.id_dim_type_pret,
        sp.id_dim_statut_pret,
        pr.id_dim_periodicite_remboursement,
        p.mt_pret,
        p.nb_duree_remboursement,
        p.tx_interet_pret
    from {{ ref('stg_pret') }} p
    left outer join borrower_versions e
        on p.id_emprunteur = e.id_emprunteur
       and (
            (
                p.dt_pret >= e.valid_from
                and (p.dt_pret < e.valid_to or e.valid_to is null)
            )
            or (
                p.dt_pret < e.first_valid_from
                and e.valid_from = e.first_valid_from
            )
       )
    left outer join {{ ref('dim_type_pret') }} tp
        on p.cd_type_pret = tp.cd_type_pret
    left outer join {{ ref('dim_statut_pret') }} sp
        on p.cd_statut_pret = sp.cd_statut_pret
    left outer join {{ ref('dim_periodicite_remboursement') }} pr
        on p.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
    left outer join {{ ref('dim_calendar') }} ca
        on p.dt_pret = ca.dt_calendar
    qualify row_number() over (
        partition by p.id_pret
        order by e.valid_from desc
    ) = 1
)
select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    is_emprunteur_version_fallback,
    id_dim_type_pret,
    id_dim_statut_pret,
    id_dim_periodicite_remboursement,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    1 as pret_count
from join_pret
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
  and id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null