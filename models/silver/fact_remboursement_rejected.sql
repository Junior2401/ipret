with join_remboursement as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        r.cd_mode_remboursement,
        ca.id_dim_calendar,
        mr.id_dim_mode_remboursement,
        fp.id_pret as matched_id_pret
    from {{ ref('stg_remboursement') }} r
    left outer join {{ ref('dim_calendar') }} ca
        on r.dt_remboursement = ca.dt_calendar
    left outer join {{ ref('dim_mode_remboursement') }} mr
        on r.cd_mode_remboursement = mr.cd_mode_remboursement
    left outer join {{ ref('fact_pret') }} fp
        on r.id_pret = fp.id_pret
)
select
    id_remboursement,
    dt_remboursement,
    id_pret,
    cd_mode_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when matched_id_pret is null then 'pret introuvable'
        when id_dim_mode_remboursement is null then 'mode remboursement introuvable'
        when id_dim_calendar is null then 'date calendar introuvable'
    end as rejected_reason
from join_remboursement
where id_dim_calendar is null
   or id_dim_mode_remboursement is null
   or matched_id_pret is null