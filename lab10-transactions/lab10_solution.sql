-- Task 1

SELECT booking_id, flight_id, passenger_id, ticket_price FROM booking WHERE booking_id = 18;

BEGIN;
DELETE FROM booking WHERE booking_id = 18;
SELECT * FROM booking WHERE booking_id = 18;
COMMIT;

SELECT * FROM booking WHERE booking_id = 18;

BEGIN;
DELETE FROM booking WHERE booking_id = 34;
DO $$
BEGIN
    DELETE FROM booking WHERE booking_id = 99999999;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Booking with id 99999999 not found';
    END IF;
END $$;
ROLLBACK;

SELECT booking_id, flight_id, passenger_id, ticket_price FROM booking WHERE booking_id = 34;

-- ---------------------------------------------------------------------
-- Task 2

SELECT flight_id, flight_no, sch_departure_time, sch_arrival_time FROM flights WHERE flight_id = 5;

BEGIN;
UPDATE flights
SET sch_departure_time = sch_departure_time + INTERVAL '3 hours',
    sch_arrival_time   = sch_arrival_time   + INTERVAL '3 hours',
    updated_at         = now()
WHERE flight_id = 5;
COMMIT;

SELECT flight_id, flight_no, sch_departure_time, sch_arrival_time FROM flights WHERE flight_id = 5;

BEGIN;
UPDATE flights
SET sch_departure_time = sch_departure_time + INTERVAL '1 day',
    sch_arrival_time   = sch_arrival_time   + INTERVAL '1 day'
WHERE flight_id = 5;
DO $$
BEGIN
    UPDATE flights SET sch_departure_time = now() WHERE flight_id = 99999999;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Flight with id 99999999 not found';
    END IF;
END $$;
ROLLBACK;

SELECT flight_id, flight_no, sch_departure_time, sch_arrival_time FROM flights WHERE flight_id = 5;

-- ---------------------------------------------------------------------
-- Task 3

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 13);

BEGIN;
UPDATE booking
SET ticket_price    = ticket_price - 1000,
    ticket_discount = round((ticket_price - 1000) * CASE WHEN created_at >= '2024-01-01' THEN 0.05 ELSE 0.10 END, 2),
    updated_at      = now()
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 13);
COMMIT;

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 13);

BEGIN;
UPDATE booking
SET ticket_price    = ticket_price - 30000,
    ticket_discount = round((ticket_price - 30000) * CASE WHEN created_at >= '2024-01-01' THEN 0.05 ELSE 0.10 END, 2),
    updated_at      = now()
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 13);
ROLLBACK;

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 13);

-- ---------------------------------------------------------------------
-- Task 4

SELECT p.passenger_id, p.first_name, p.last_name, p.passport_number, p.country_of_residence,
       b.booking_id, b.updated_at
FROM passengers p
JOIN booking b ON b.passenger_id = p.passenger_id
WHERE p.passenger_id = 51412;

BEGIN;
UPDATE passengers
SET last_name            = 'Smith-Jones',
    passport_number      = 'C00051207',
    country_of_residence = 'Kazakhstan',
    updated_at           = now()
WHERE passenger_id = 51412;

UPDATE booking
SET updated_at = now()
WHERE passenger_id = 51412;
COMMIT;

SELECT p.passenger_id, p.first_name, p.last_name, p.passport_number, p.country_of_residence,
       b.booking_id, b.updated_at
FROM passengers p
JOIN booking b ON b.passenger_id = p.passenger_id
WHERE p.passenger_id = 51412;

-- ---------------------------------------------------------------------
-- Task 5

BEGIN;
WITH new_passenger AS (
    INSERT INTO passengers (first_name, last_name, date_of_birth, gender, country_of_citizenship,
                            country_of_residence, passport_number, created_at, updated_at)
    VALUES ('Nursultan', 'Bekov', '2000-01-15', 'Male', 'Kazakhstan', 'Kazakhstan', 'N9000001', now(), now())
    RETURNING passenger_id
), new_booking AS (
    INSERT INTO booking (flight_id, passenger_id, booking_platform, status, ticket_price, ticket_discount,
                         created_at, updated_at)
    SELECT 5, passenger_id, 'Website', 'Confirmed', 25000, round(25000 * 0.05, 2), now(), now()
    FROM new_passenger
    RETURNING booking_id, flight_id
)
INSERT INTO booking_flight (booking_id, flight_id, created_at, updated_at)
SELECT booking_id, flight_id, now(), now() FROM new_booking;
COMMIT;

SELECT p.passenger_id, p.first_name, p.last_name, b.booking_id, b.ticket_price, bf.flight_id
FROM passengers p
JOIN booking b         ON b.passenger_id = p.passenger_id
JOIN booking_flight bf ON bf.booking_id  = b.booking_id
WHERE p.passport_number = 'N9000001';

-- ---------------------------------------------------------------------
-- Task 6

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 10);

BEGIN;
UPDATE booking
SET ticket_price    = ticket_price + 2000,
    ticket_discount = round((ticket_price + 2000) * CASE WHEN created_at >= '2024-01-01' THEN 0.05 ELSE 0.10 END, 2),
    updated_at      = now()
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 10);
COMMIT;

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 10);

-- ---------------------------------------------------------------------
-- Task 7

SELECT baggage_id, booking_id, weight_in_kg, updated_at FROM baggage WHERE baggage_id = 92;

BEGIN;
UPDATE baggage
SET weight_in_kg = 19.50,
    updated_at   = now()
WHERE baggage_id = 92;
COMMIT;

SELECT baggage_id, booking_id, weight_in_kg, updated_at FROM baggage WHERE baggage_id = 92;

-- ---------------------------------------------------------------------
-- Task 8

SELECT bf.booking_id, bf.flight_id AS bf_flight, b.flight_id AS booking_flight
FROM booking_flight bf
JOIN booking b ON b.booking_id = bf.booking_id
WHERE bf.flight_id IN (31, 69);

BEGIN;
UPDATE booking
SET flight_id = 69, updated_at = now()
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 31);

UPDATE booking_flight
SET flight_id = 69, updated_at = now()
WHERE flight_id = 31;
COMMIT;

SELECT bf.booking_id, bf.flight_id AS bf_flight, b.flight_id AS booking_flight
FROM booking_flight bf
JOIN booking b ON b.booking_id = bf.booking_id
WHERE bf.flight_id IN (31, 69);

-- ---------------------------------------------------------------------
-- Task 9

SELECT flight_id, flight_no, status FROM flights WHERE flight_id IN (34, 21);
SELECT booking_id, flight_id FROM booking_flight WHERE flight_id IN (34, 21);

BEGIN;
UPDATE flights SET status = 'Cancelled', updated_at = now() WHERE flight_id = 34;
DELETE FROM booking_flight WHERE flight_id = 34;
COMMIT;

SELECT flight_id, flight_no, status FROM flights WHERE flight_id = 34;
SELECT COUNT(*) AS linked_bookings FROM booking_flight WHERE flight_id = 34;

BEGIN;
UPDATE flights SET status = 'Cancelled', updated_at = now() WHERE flight_id = 21;
DELETE FROM booking_flight WHERE flight_id = 21;
INSERT INTO booking_flight (booking_id, flight_id, created_at, updated_at)
VALUES (60, 99999999, now(), now());
ROLLBACK;

SELECT flight_id, flight_no, status FROM flights WHERE flight_id = 21;
SELECT booking_id, flight_id FROM booking_flight WHERE flight_id = 21;

-- ---------------------------------------------------------------------
-- Task 10

CREATE OR REPLACE PROCEDURE cancel_booking(p_booking_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM booking WHERE booking_id = p_booking_id) THEN
        RAISE EXCEPTION 'Booking with id % does not exist', p_booking_id;
    END IF;

    DELETE FROM boarding_pass  WHERE booking_id = p_booking_id;
    DELETE FROM baggage        WHERE booking_id = p_booking_id;
    DELETE FROM baggage_check  WHERE booking_id = p_booking_id;
    DELETE FROM booking_flight WHERE booking_id = p_booking_id;
    DELETE FROM booking        WHERE booking_id = p_booking_id;

    RAISE NOTICE 'Booking % cancelled', p_booking_id;
END;
$$;

SELECT (SELECT COUNT(*) FROM booking        WHERE booking_id = 10) AS booking,
       (SELECT COUNT(*) FROM boarding_pass  WHERE booking_id = 10) AS boarding_pass,
       (SELECT COUNT(*) FROM baggage        WHERE booking_id = 10) AS baggage,
       (SELECT COUNT(*) FROM baggage_check  WHERE booking_id = 10) AS baggage_check,
       (SELECT COUNT(*) FROM booking_flight WHERE booking_id = 10) AS booking_flight;

CALL cancel_booking(10);

SELECT (SELECT COUNT(*) FROM booking        WHERE booking_id = 10) AS booking,
       (SELECT COUNT(*) FROM boarding_pass  WHERE booking_id = 10) AS boarding_pass,
       (SELECT COUNT(*) FROM baggage        WHERE booking_id = 10) AS baggage,
       (SELECT COUNT(*) FROM baggage_check  WHERE booking_id = 10) AS baggage_check,
       (SELECT COUNT(*) FROM booking_flight WHERE booking_id = 10) AS booking_flight;

CALL cancel_booking(99999999);

-- ---------------------------------------------------------------------
-- Task 11

CREATE OR REPLACE PROCEDURE reschedule_flight(
    p_flight_id     INT,
    p_new_departure TIMESTAMP,
    p_new_arrival   TIMESTAMP
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_new_arrival < p_new_departure THEN
        RAISE EXCEPTION 'New arrival % is earlier than new departure %', p_new_arrival, p_new_departure;
    END IF;

    UPDATE flights
    SET sch_departure_time = p_new_departure,
        sch_arrival_time   = p_new_arrival,
        updated_at         = now()
    WHERE flight_id = p_flight_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Flight with id % does not exist', p_flight_id;
    END IF;

    RAISE NOTICE 'Flight % rescheduled', p_flight_id;
END;
$$;

CALL reschedule_flight(13, '2026-12-15 09:00', '2026-12-15 18:30');

SELECT flight_id, flight_no, sch_departure_time, sch_arrival_time FROM flights WHERE flight_id = 13;

CALL reschedule_flight(99999999, '2026-12-15 09:00', '2026-12-15 18:30');
CALL reschedule_flight(13, '2026-12-20 09:00', '2026-12-20 07:00');

SELECT flight_id, flight_no, sch_departure_time, sch_arrival_time FROM flights WHERE flight_id = 13;

-- ---------------------------------------------------------------------
-- Task 12

CREATE OR REPLACE PROCEDURE change_flight_price(
    p_flight_id INT,
    p_percent   NUMERIC,
    OUT p_updated INT
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_percent < -50 OR p_percent > 100 THEN
        RAISE EXCEPTION 'Percent must be between -50 and 100, got %', p_percent;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM flights WHERE flight_id = p_flight_id) THEN
        RAISE EXCEPTION 'Flight with id % does not exist', p_flight_id;
    END IF;

    BEGIN
        UPDATE booking
        SET ticket_price    = round(ticket_price * (1 + p_percent / 100), 2),
            ticket_discount = round(round(ticket_price * (1 + p_percent / 100), 2)
                                    * CASE WHEN created_at >= '2024-01-01' THEN 0.05 ELSE 0.10 END, 2),
            updated_at      = now()
        WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = p_flight_id);

        GET DIAGNOSTICS p_updated = ROW_COUNT;
    EXCEPTION
        WHEN numeric_value_out_of_range OR check_violation THEN
            RAISE EXCEPTION 'Price update for flight % failed, all changes rolled back: %', p_flight_id, SQLERRM;
    END;
END;
$$;

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 6);

CALL change_flight_price(6, 10, NULL);

SELECT booking_id, ticket_price, ticket_discount FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 6);

CALL change_flight_price(6, 150, NULL);

SELECT booking_id, ticket_price FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 3);

CALL change_flight_price(3, 100, NULL);

SELECT booking_id, ticket_price FROM booking
WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = 3);

-- ---------------------------------------------------------------------
-- Task 13

CREATE OR REPLACE PROCEDURE register_passenger_booking(
    p_first_name    VARCHAR,
    p_last_name     VARCHAR,
    p_date_of_birth DATE,
    p_gender        VARCHAR,
    p_country       VARCHAR,
    p_passport      VARCHAR,
    p_flight_id     INT,
    p_price         NUMERIC,
    OUT p_booking_id INT
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_passenger_id      INT;
    v_booking_flight_id INT;
BEGIN
    SELECT COALESCE(MAX(passenger_id), 0) + 1 INTO v_passenger_id FROM passengers;

    INSERT INTO passengers (passenger_id, first_name, last_name, date_of_birth, gender,
                            country_of_citizenship, country_of_residence, passport_number,
                            created_at, updated_at)
    VALUES (v_passenger_id, p_first_name, p_last_name, p_date_of_birth, p_gender,
            p_country, p_country, p_passport, now(), now());

    IF NOT EXISTS (SELECT 1 FROM flights WHERE flight_id = p_flight_id) THEN
        RAISE EXCEPTION 'Flight with id % does not exist, nothing saved', p_flight_id;
    END IF;

    SELECT COALESCE(MAX(booking_id), 0) + 1 INTO p_booking_id FROM booking;

    INSERT INTO booking (booking_id, flight_id, passenger_id, booking_platform, status,
                         ticket_price, ticket_discount, created_at, updated_at)
    VALUES (p_booking_id, p_flight_id, v_passenger_id, 'Website', 'Confirmed',
            p_price, round(p_price * 0.05, 2), now(), now());

    SELECT COALESCE(MAX(booking_flight_id), 0) + 1 INTO v_booking_flight_id FROM booking_flight;

    INSERT INTO booking_flight (booking_flight_id, booking_id, flight_id, created_at, updated_at)
    VALUES (v_booking_flight_id, p_booking_id, p_flight_id, now(), now());

    PERFORM setval(pg_get_serial_sequence('passengers', 'passenger_id'), v_passenger_id);
    PERFORM setval(pg_get_serial_sequence('booking', 'booking_id'), p_booking_id);
    PERFORM setval(pg_get_serial_sequence('booking_flight', 'booking_flight_id'), v_booking_flight_id);
END;
$$;

CALL register_passenger_booking('Aliya', 'Sadykova', '1999-04-02', 'Female', 'Kazakhstan', 'N9000002',
                                5, 28000, NULL);

SELECT p.passenger_id, p.first_name, p.last_name, b.booking_id, b.ticket_price, bf.booking_flight_id, bf.flight_id
FROM passengers p
JOIN booking b         ON b.passenger_id = p.passenger_id
JOIN booking_flight bf ON bf.booking_id  = b.booking_id
WHERE p.passport_number = 'N9000002';

CALL register_passenger_booking('Timur', 'Akhmetov', '1995-09-12', 'Male', 'Kazakhstan', 'N9000003',
                                99999999, 28000, NULL);

SELECT * FROM passengers WHERE passport_number = 'N9000003';

-- ---------------------------------------------------------------------
-- Task 14

CREATE OR REPLACE PROCEDURE move_bookings(p_old_flight_id INT, p_new_flight_id INT)
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT;
BEGIN
    IF p_old_flight_id = p_new_flight_id THEN
        RAISE EXCEPTION 'Old and new flight are the same (%)', p_old_flight_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM flights WHERE flight_id = p_old_flight_id) THEN
        RAISE EXCEPTION 'Flight with id % does not exist', p_old_flight_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM flights WHERE flight_id = p_new_flight_id) THEN
        RAISE EXCEPTION 'Flight with id % does not exist', p_new_flight_id;
    END IF;

    SELECT COUNT(*) INTO v_count FROM booking_flight WHERE flight_id = p_old_flight_id;
    IF v_count = 0 THEN
        RAISE EXCEPTION 'Flight % has no bookings to move', p_old_flight_id;
    END IF;

    UPDATE booking
    SET flight_id = p_new_flight_id, updated_at = now()
    WHERE booking_id IN (SELECT booking_id FROM booking_flight WHERE flight_id = p_old_flight_id);

    UPDATE booking_flight
    SET flight_id = p_new_flight_id, updated_at = now()
    WHERE flight_id = p_old_flight_id;

    RAISE NOTICE '% bookings moved from flight % to flight %', v_count, p_old_flight_id, p_new_flight_id;
END;
$$;

SELECT booking_id, flight_id FROM booking_flight WHERE flight_id IN (6, 82);

CALL move_bookings(6, 82);

SELECT booking_id, flight_id FROM booking_flight WHERE flight_id IN (6, 82);

CALL move_bookings(82, 82);
CALL move_bookings(82, 99999999);
CALL move_bookings(61, 82);

-- ---------------------------------------------------------------------
-- Task 15

CREATE OR REPLACE PROCEDURE apply_discount(p_passenger_id INT, p_discount_percent NUMERIC)
LANGUAGE plpgsql
AS $$
DECLARE
    v_count INT;
BEGIN
    IF p_discount_percent < 0 OR p_discount_percent > 100 THEN
        RAISE EXCEPTION 'Discount must be between 0 and 100, got %', p_discount_percent;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM passengers WHERE passenger_id = p_passenger_id) THEN
        RAISE EXCEPTION 'Passenger with id % does not exist', p_passenger_id;
    END IF;

    UPDATE booking
    SET ticket_price    = round(ticket_price * (1 - p_discount_percent / 100), 2),
        ticket_discount = round(round(ticket_price * (1 - p_discount_percent / 100), 2)
                                * CASE WHEN created_at >= '2024-01-01' THEN 0.05 ELSE 0.10 END, 2),
        updated_at      = now()
    WHERE passenger_id = p_passenger_id;

    GET DIAGNOSTICS v_count = ROW_COUNT;
    IF v_count = 0 THEN
        RAISE EXCEPTION 'Passenger % has no bookings, discount not applied', p_passenger_id;
    END IF;

    RAISE NOTICE '% bookings of passenger % discounted by % percent', v_count, p_passenger_id, p_discount_percent;
END;
$$;

SELECT booking_id, ticket_price, ticket_discount FROM booking WHERE passenger_id = 51413;

CALL apply_discount(51413, 10);

SELECT booking_id, ticket_price, ticket_discount FROM booking WHERE passenger_id = 51413;

CALL apply_discount(51413, 150);
CALL apply_discount(7, 10);
