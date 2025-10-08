-- Seed Cinemas
INSERT INTO cinemas (cinema_name, address, city, province, postal_code, phone)
VALUES
('CineStar Yogyakarta', 'Jl. Malioboro No. 12', 'Yogyakarta', 'DIY', '55213', '0274-123456'),
('CineStar Jakarta', 'Jl. Sudirman No. 45', 'Jakarta', 'DKI Jakarta', '10220', '021-789654');

-- Seed Movies
INSERT INTO movies (title, genre, duration_minutes, rating, release_date, status)
VALUES
('The Silent City', 'Drama', 120, 'PG-13', '2025-01-10', 'upcoming'),
('Lost in Orbit', 'Sci-Fi', 140, 'PG', '2025-02-01', 'upcoming');

-- Seed Price Configurations
INSERT INTO price_configurations (cinema_id, day_type, time_slot_start, time_slot_end, price_multiplier)
SELECT cinema_id, 'weekday', '10:00', '22:00', 1.0 FROM cinemas;

-- Seed Promotions
INSERT INTO promotions (promo_code, promo_name, discount_type, discount_value, status)
VALUES ('WELCOME50', 'Welcome Discount', 'percentage', 50, 'active');
