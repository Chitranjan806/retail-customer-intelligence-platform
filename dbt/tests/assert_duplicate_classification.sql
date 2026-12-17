SELECT *
FROM {{ ref('int_retail_transactions') }}
WHERE is_duplicate_candidate IS DISTINCT FROM
        (duplicate_rank > 1)
    OR is_duplicate_group_member IS DISTINCT FROM
        (duplicate_group_size > 1)
    OR duplicate_rank < 1
    OR duplicate_rank > duplicate_group_size