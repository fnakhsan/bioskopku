-- name: CreateUser :one
INSERT INTO users (
    email, phone, password_hash, full_name, date_of_birth
) VALUES (
    $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetUserByEmail :one
SELECT * FROM users
WHERE LOWER(email) = LOWER($1) AND status != 'deleted'
LIMIT 1;

-- name: GetUserByID :one
SELECT * FROM users
WHERE user_id = $1 AND status != 'deleted'
LIMIT 1;

-- name: GetUserByPhone :one
SELECT * FROM users
WHERE phone = $1 AND status != 'deleted'
LIMIT 1;

-- name: UpdateUserProfile :one
UPDATE users
SET full_name = COALESCE($2, full_name),
    date_of_birth = COALESCE($3, date_of_birth),
    phone = COALESCE($4, phone)
WHERE user_id = $1 AND status != 'deleted'
RETURNING *;

-- name: UpdateUserPassword :exec
UPDATE users
SET password_hash = $2
WHERE user_id = $1 AND status != 'deleted';

-- name: VerifyUserEmail :exec
UPDATE users
SET email_verified = true
WHERE user_id = $1;