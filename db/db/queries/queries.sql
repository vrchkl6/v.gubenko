-- 1. Мероприятия за первую неделю июня
SELECT
    title,
    event_date,
    start_time,
    end_time
FROM event
WHERE event_date >= '2026-06-01'
  AND event_date < '2026-06-08'
ORDER BY event_date, start_time, title;


-- 2. Вожатые по количеству отработанных смен
SELECT
    first_name,
    last_name,
    shifts_worked
FROM counselor
ORDER BY shifts_worked DESC, last_name, first_name;


-- 3. Уникальные возрастные группы отрядов
SELECT DISTINCT
    age_group
FROM squad
ORDER BY age_group;


-- 4. Площадки вместимостью от 100 человек
SELECT
    name,
    capacity,
    location_description
FROM venue
WHERE capacity >= 100
ORDER BY capacity DESC, name;


-- 5. Количество мероприятий по типам
SELECT
    et.name AS event_type,
    COUNT(e.event_id) AS event_count
FROM event_type et
LEFT JOIN event e ON et.event_type_id = e.event_type_id
GROUP BY et.event_type_id, et.name
ORDER BY event_count DESC, et.name;


-- 6. Количество мероприятий у каждого вожатого
SELECT
    c.first_name,
    c.last_name,
    COUNT(ea.event_id) AS event_count
FROM counselor c
LEFT JOIN event_assignment ea
    ON c.counselor_id = ea.counselor_id
GROUP BY c.counselor_id, c.first_name, c.last_name
ORDER BY event_count DESC, c.last_name;


-- 7. Средний балл отрядов
SELECT
    s.name AS squad,
    s.age_group,
    ROUND(AVG(ep.score), 2) AS average_score
FROM squad s
JOIN event_participation ep
    ON s.squad_id = ep.squad_id
WHERE ep.score IS NOT NULL
GROUP BY s.squad_id, s.name, s.age_group
ORDER BY average_score DESC, s.name;


-- 8. Вожатые с опытом выше среднего
WITH counselor_stats AS (
    SELECT
        first_name,
        last_name,
        shifts_worked,
        ROUND(AVG(shifts_worked) OVER (), 2) AS avg_shifts
    FROM counselor
)
SELECT
    first_name,
    last_name,
    shifts_worked,
    avg_shifts
FROM counselor_stats
WHERE shifts_worked > avg_shifts
ORDER BY shifts_worked DESC, last_name;


-- 9. Рейтинг отрядов по баллам
SELECT
    s.name AS squad,
    SUM(ep.score) AS total_score,
    RANK() OVER (ORDER BY SUM(ep.score) DESC) AS rating
FROM squad s
JOIN event_participation ep
    ON s.squad_id = ep.squad_id
WHERE ep.score IS NOT NULL
GROUP BY s.squad_id, s.name
ORDER BY rating, s.name;


-- 10. Свободные промежутки между мероприятиями
WITH event_schedule AS (
    SELECT
        event_date,
        title,
        end_time,
        LEAD(title) OVER (
            PARTITION BY event_date
            ORDER BY start_time, title
        ) AS next_event,
        LEAD(start_time) OVER (
            PARTITION BY event_date
            ORDER BY start_time, title
        ) AS next_start
    FROM event
),
free_time AS (
    SELECT
        event_date,
        title AS previous_event,
        next_event,
        end_time AS free_start,
        next_start AS free_end,
        next_start - end_time AS free_duration
    FROM event_schedule
    WHERE next_start IS NOT NULL
      AND next_start > end_time
)
SELECT
    event_date,
    previous_event,
    next_event,
    free_start,
    free_end,
    free_duration
FROM free_time
WHERE free_duration >= INTERVAL '30 minutes'
ORDER BY event_date, free_start;
