select
    goal,
    coalesce(feeder_function, 'Not disclosed')                               as feeder_function,
    feeder_seniority_level,
    count(*)                                                                 as people,
    round(100 * count(*) / sum(count(*)) over (partition by goal), 1)        as pct_of_goal,
    countif(feeder_at_same_company)                                          as promoted_internally
from {{ ref('int_goal_entries') }}
where feeder_title is not null
group by 1, 2, 3