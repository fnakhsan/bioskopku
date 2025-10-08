-- (users, cinemas, studios, movies, showtimes)
-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create ENUM types
CREATE TYPE user_status AS ENUM ('active', 'suspended', 'deleted');
CREATE TYPE booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'refunded', 'expired');
CREATE TYPE showtime_status AS ENUM ('draft', 'scheduled', 'booking_closed', 'ongoing', 'completed', 'cancelled');

-- Users table
CREATE TABLE users (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    date_of_birth DATE,
    status user_status NOT NULL DEFAULT 'active',
    email_verified BOOLEAN DEFAULT FALSE,
    phone_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE UNIQUE INDEX idx_users_email ON users(LOWER(email)) WHERE status != 'deleted';
CREATE UNIQUE INDEX idx_users_phone ON users(phone) WHERE status != 'deleted';
CREATE INDEX idx_users_status ON users(status);

-- Cinemas table
CREATE TABLE cinemas (
    cinema_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cinema_name VARCHAR(255) NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    province VARCHAR(100) NOT NULL,
    postal_code VARCHAR(10),
    latitude FLOAT8 NOT NULL CHECK (lat BETWEEN -90 AND 90),
    longitude FLOAT8 NOT NULL CHECK (lng BETWEEN -180 AND 180),
    phone VARCHAR(20),
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_cinemas_city_status ON cinemas(city, status);

-- Studios table
CREATE TABLE studios (
    studio_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    cinema_id UUID NOT NULL REFERENCES cinemas(cinema_id) ON DELETE CASCADE,
    studio_name VARCHAR(100) NOT NULL,
    total_seats INT NOT NULL,
    studio_type VARCHAR(50) NOT NULL DEFAULT 'regular',
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_studios_cinema_status ON studios(cinema_id, status);

-- Movies table
CREATE TABLE movies (
    movie_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    genre VARCHAR(100),
    duration_minutes INT NOT NULL,
    rating VARCHAR(10),
    release_date DATE NOT NULL,
    director VARCHAR(255),
    casts TEXT,
    language VARCHAR(50),
    poster_url VARCHAR(500),
    trailer_url VARCHAR(500),
    status VARCHAR(20) NOT NULL DEFAULT 'upcoming',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_movies_status_release ON movies(status, release_date);

-- Showtimes table
CREATE TABLE showtimes (
    showtime_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    movie_id UUID NOT NULL REFERENCES movies(movie_id) ON DELETE RESTRICT,
    studio_id UUID NOT NULL REFERENCES studios(studio_id) ON DELETE RESTRICT,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    show_datetime TIMESTAMPTZ NOT NULL,
    base_price NUMERIC(10,2) NOT NULL,
    total_seats INT NOT NULL,
    available_seats INT NOT NULL,
    status showtime_status NOT NULL DEFAULT 'draft',
    cancellation_reason TEXT,
    cancelled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version INT NOT NULL DEFAULT 0,
    
    CONSTRAINT positive_price CHECK (base_price > 0),
    CONSTRAINT valid_seats CHECK (total_seats > 0 AND available_seats >= 0 AND available_seats <= total_seats)
);

CREATE INDEX idx_showtimes_movie_date ON showtimes(movie_id, show_date, status);
CREATE INDEX idx_showtimes_studio_date ON showtimes(studio_id, show_date, status);
CREATE INDEX idx_showtimes_datetime ON showtimes(show_datetime) WHERE status = 'scheduled';

-- Auto-update trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_cinemas_updated_at BEFORE UPDATE ON cinemas
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_studios_updated_at BEFORE UPDATE ON studios
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_movies_updated_at BEFORE UPDATE ON movies
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_showtimes_updated_at BEFORE UPDATE ON showtimes
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
