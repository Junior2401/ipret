{{ config(alias='dim_calendar') }}
-- Aplatit les niveaux jour, mois, trimestre, semestre et année du calendrier Silver.
with dates_des_faits as (
    select id_dim_calendar as id_date from {{ ref('fact_pret') }}
    union all
    select id_dim_calendar from {{ ref('fact_remboursement') }}
),
select_min_max_date as (
    select min(id_date) as min_dt, max(id_date) as max_dt
    from dates_des_faits
)
select
    c.id_dim_calendar,
    c.dt_calendar,
    c.nb_jour as num_jour,
    c.lb_jour as lb_jour_semaine,
    to_number(to_char(c.dt_calendar, 'YYYYMM')) as id_dim_mois,
    c.nb_mois as num_mois,
    c.lb_mois,
    c.nb_trimestre as num_trimestre,
    c.lb_trimestre,
    c.nb_semestre as num_semestre,
    c.lb_semestre,
    c.nb_annee as annee
from {{ ref('dim_calendar') }} c
    inner join select_min_max_date mmd
        on c.id_dim_calendar between mmd.min_dt and mmd.max_dt
