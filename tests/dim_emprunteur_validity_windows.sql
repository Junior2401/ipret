with version_windows as (
    select
        id_emprunteur,
        valid_from,
        valid_to,
        lead(valid_from) over (
            partition by id_emprunteur
            order by valid_from
        ) as next_valid_from
    from {{ ref('dim_emprunteur') }}
)
select *
from version_windows
where valid_from is null
   or (valid_to is not null and valid_to <= valid_from)
   or (
       next_valid_from is not null
       and (valid_to is null or valid_to > next_valid_from)
   )
