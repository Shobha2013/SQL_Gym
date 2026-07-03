select * from member_payment_history
select * from Gym
select * from members
select * from membership_plans



SELECT * FROM member_payment_history
WHERE payment_method IS NULL
   OR payment_type IS NULL
   OR date_of_payment IS NULL
   OR member_id IS NULL
   OR payment_amt IS NULL
   OR plan_id IS NULL;
   


   SELECT COUNT(*) AS TotalRows,
       COUNT(DISTINCT payment_id) AS UniquePayments
FROM member_payment_history;

--Window functions
SELECT
    member_id,
    plan_id,
    payment_amt,
    RANK() OVER (
        PARTITION BY plan_id
        ORDER BY payment_amt DESC
    ) AS payment_rank
FROM member_payment_history;

---Stored Procedure
CREATE OR REPLACE PROCEDURE add_new_member(
    p_member_name TEXT,
    p_start_date DATE,
    p_address TEXT,
    p_phone BIGINT,
    p_gym_id SMALLINT
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO members (
        member_name,
        membership_start_date,
        member_address,
        member_phone,
        gym_id
    )
    VALUES (
        p_member_name,
        p_start_date,
        p_address,
        p_phone,
        p_gym_id
    );
END;
$$;

CALL add_new_member(
    'Sophia Miller'::TEXT,
    '2024-07-01'::DATE,
    'Miami, Miami-Dade County'::TEXT,
    9095550145::BIGINT,
    1010::SMALLINT
);
SELECT *
FROM members
WHERE member_name = 'Sophia Miller';

--Recursive queries

WITH RECURSIVE months AS (
    SELECT DATE '2024-01-01' AS month_start

    UNION ALL

    SELECT (month_start + INTERVAL '1 month')::DATE
    FROM months
    WHERE month_start < DATE '2024-12-01'
)
SELECT month_start
FROM months;

WITH RECURSIVE months AS (
    SELECT DATE '2024-01-01' AS month_start

    UNION ALL

    SELECT (month_start + INTERVAL '1 month')::DATE
    FROM months
    WHERE month_start < DATE '2024-12-01'
)
SELECT
    TO_CHAR(months.month_start, 'Mon') AS month_name,
    COUNT(m.member_id) AS members_joined
FROM months
LEFT JOIN members m
    ON DATE_TRUNC('month', m.membership_start_date)::DATE = months.month_start
GROUP BY months.month_start
ORDER BY months.month_start;

--cross tab

CREATE EXTENSION IF NOT EXISTS tablefunc;


SELECT *
FROM crosstab(
$$
SELECT
    plan_id,
    TO_CHAR(date_of_payment, 'Mon') AS month,
    SUM(payment_amt) AS total_payment
FROM member_payment_history
GROUP BY plan_id, TO_CHAR(date_of_payment, 'Mon')
ORDER BY plan_id, TO_DATE(TO_CHAR(date_of_payment,'Mon'),'Mon')
$$,
$$
VALUES
('Jan'),
('Feb'),
('Mar'),
('Apr'),
('May'),
('Jun'),
('Jul'),
('Aug'),
('Sep'),
('Oct'),
('Nov'),
('Dec')
$$
) AS ct (
    plan_id SMALLINT,
    Jan INT,
    Feb INT,
    Mar INT,
    Apr INT,
    May INT,
    Jun INT,
    Jul INT,
    Aug INT,
    Sep INT,
    Oct INT,
    Nov INT,
    Dec INT
);