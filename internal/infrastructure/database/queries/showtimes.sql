-- name: CreateShowtime :one
INSERT INTO showtimes (
    movie_id, studio_id, show_date, show_time, show_datetime,
    base_price, total_seats, available_seats, status
) VALUES (
    $1, $2, $3, $4, $5, $6, $7, $8, $9
) RETURNING *;

-- name: GetShowtimeByID :one
SELECT 
    s.*,
    m.title as movie_title,
    m.duration_minutes,
    m.rating as movie_rating,
    m.poster_url,
    st.studio_name,
    st.studio_type,
    c.cinema_name,
    c.city,
    c.address
FROM showtimes s
INNER JOIN movies m ON s.movie_id = m.movie_id
INNER JOIN studios st ON s.studio_id = st.studio_id
INNER JOIN cinemas c ON st.cinema_id = c.cinema_id
WHERE s.showtime_id = $1;

-- name: ListShowtimes :many
SELECT 
    s.*,
    m.title as movie_title,
    m.duration_minutes,
    m.rating as movie_rating,
    m.poster_url,
    st.studio_name,
    st.studio_type,
    c.cinema_name,
    c.city
FROM showtimes s
INNER JOIN movies m ON s.movie_id = m.movie_id
INNER JOIN studios st ON s.studio_id = st.studio_id
INNER JOIN cinemas c ON st.cinema_id = c.cinema_id
WHERE s.status = 'scheduled'
AND s.show_datetime > NOW()
AND ($1::uuid IS NULL OR s.movie_id = $1)
AND ($2::varchar IS NULL OR c.city = $2)
AND ($3::date IS NULL OR s.show_date = $3)
AND s.available_seats > 0
ORDER BY s.show_datetime
LIMIT $4 OFFSET $5;

-- name: CountShowtimes :one
SELECT COUNT(*) FROM showtimes s
INNER JOIN studios st ON s.studio_id = st.studio_id
INNER JOIN cinemas c ON st.cinema_id = c.cinema_id
WHERE s.status = 'scheduled'
AND s.show_datetime > NOW()
AND ($1::uuid IS NULL OR s.movie_id = $1)
AND ($2::varchar IS NULL OR c.city = $2)
AND ($3::date IS NULL OR s.show_date = $3)
AND s.available_seats > 0;

-- name: UpdateShowtime :one
UPDATE showtimes
SET show_date = COALESCE($2, show_date),
    show_time = COALESCE($3, show_time),
    show_datetime = COALESCE($4, show_datetime),
    base_price = COALESCE($5, base_price),
    status = COALESCE($6, status)
WHERE showtime_id = $1
RETURNING *;

-- name: DeleteShowtime :exec
UPDATE showtimes
SET status = 'cancelled',
    cancelled_at = NOW(),
    cancellation_reason = $2
WHERE showtime_id = $1;

-- name: DecreaseAvailableSeats :one
UPDATE showtimes
SET available_seats = available_seats - $2,
    version = version + 1
WHERE showtime_id = $1
AND available_seats >= $2
AND status = 'scheduled'
RETURNING *;