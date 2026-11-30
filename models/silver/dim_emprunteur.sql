
    select
        sc.dbt_scd_id as id_dim_emprunteur,
        sc.dbt_valid_from as valid_from,
        sc.dbt_valid_to as valid_to,
        case when sc.dbt_valid_to is null then 1 else 0 end as is_current_version,
        sc.id_emprunteur,
        sc.lb_civilite_emprunteur,
        sc.lb_prenom_emprunteur,
        sc.lb_nom_emprunteur,
        sc.lb_email_emprunteur,
        te.id_dim_type_emprunteur,
        ste.id_dim_statut_emprunteur,
        sc.dt_naissance_emprunteur,
        sc.cd_postal_emprunteur as cd_postal
    from {{ref('snap_emprunteur')}} sc
        left outer join {{ref('dim_type_emprunteur')}} te
            on sc.cd_type_emprunteur = te.cd_type_emprunteur
        left outer join {{ref('dim_statut_emprunteur')}} ste
            on sc.cd_statut_emprunteur = ste.cd_statut_emprunteur
        where exists (
            select 1
            from {{ ref('dim_postal_code') }} pc
            where pc.cd_postal = sc.cd_postal_emprunteur
        )
            and te.cd_type_emprunteur is not null
            and ste.cd_statut_emprunteur is not null