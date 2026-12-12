CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE event_type (
    event_type_id bigint GENERATED ALWAYS AS IDENTITY,
    name text NOT NULL,
    description text,
    is_competitive boolean NOT NULL DEFAULT false,

    CONSTRAINT pk_event_type PRIMARY KEY (event_type_id),
    CONSTRAINT uq_event_type_name UNIQUE (name),
    CONSTRAINT ck_event_type_name_len CHECK (char_length(trim(name)) BETWEEN 1 AND 80)
);

CREATE TABLE venue (
    venue_id bigint GENERATED ALWAYS AS IDENTITY,
    name text NOT NULL,
    capacity integer NOT NULL,
    location_description text,

    CONSTRAINT pk_venue PRIMARY KEY (venue_id),
    CONSTRAINT uq_venue_name UNIQUE (name),
    CONSTRAINT ck_venue_name_len CHECK (char_length(trim(name)) BETWEEN 1 AND 100),
    CONSTRAINT ck_venue_capacity CHECK (capacity > 0)
);

CREATE TABLE counselor (
    counselor_id bigint GENERATED ALWAYS AS IDENTITY,
    first_name text NOT NULL,
    last_name text NOT NULL,
    shifts_worked integer NOT NULL DEFAULT 0,
    phone text,
    is_active boolean NOT NULL DEFAULT true,

    CONSTRAINT pk_counselor PRIMARY KEY (counselor_id),
    CONSTRAINT ck_counselor_first_name_len CHECK (char_length(trim(first_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_counselor_last_name_len CHECK (char_length(trim(last_name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_counselor_experience CHECK (shifts_worked >= 0),
    CONSTRAINT uq_counselor_phone UNIQUE (phone),
    CONSTRAINT ck_counselor_phone_len CHECK (phone IS NULL OR char_length(trim(phone)) BETWEEN 7 AND 20)
);

CREATE TABLE event (
    event_id bigint GENERATED ALWAYS AS IDENTITY,
    title text NOT NULL,
    event_date date NOT NULL,
    start_time time NOT NULL,
    end_time time NOT NULL,
    event_type_id bigint NOT NULL,
    venue_id bigint NOT NULL,

    CONSTRAINT pk_event PRIMARY KEY (event_id),
    CONSTRAINT ck_event_title_len CHECK (char_length(trim(title)) BETWEEN 1 AND 100),
    CONSTRAINT fk_event_type FOREIGN KEY (event_type_id)
        REFERENCES event_type(event_type_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_event_venue FOREIGN KEY (venue_id)
        REFERENCES venue(venue_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_event_time CHECK (start_time < end_time),
    CONSTRAINT ex_event_no_overlap EXCLUDE USING gist (
        venue_id WITH =,
        tsrange(
            event_date + start_time,
            event_date + end_time,
            '[)'
        ) WITH &&
    )
);

CREATE TABLE squad (
    squad_id bigint GENERATED ALWAYS AS IDENTITY,
    name text NOT NULL,
    age_group text NOT NULL,
    capacity integer NOT NULL,
    shift_number integer NOT NULL,

    CONSTRAINT pk_squad PRIMARY KEY (squad_id),
    CONSTRAINT uq_squad_name UNIQUE (name),
    CONSTRAINT ck_squad_name_len CHECK (char_length(trim(name)) BETWEEN 1 AND 50),
    CONSTRAINT ck_squad_age_group CHECK (age_group IN ('7–9 лет', '10–12 лет', '13–15 лет')),
    CONSTRAINT ck_squad_capacity CHECK (capacity > 0),
    CONSTRAINT ck_squad_shift CHECK (shift_number > 0)
);

CREATE TABLE event_assignment (
    event_assignment_id bigint GENERATED ALWAYS AS IDENTITY,
    event_id bigint NOT NULL,
    counselor_id bigint NOT NULL,
    responsibility text NOT NULL,
    assigned_date date NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT pk_event_assignment PRIMARY KEY (event_assignment_id),
    CONSTRAINT ck_assignment_resp_len CHECK (char_length(trim(responsibility)) BETWEEN 1 AND 100),
    CONSTRAINT fk_assignment_event FOREIGN KEY (event_id)
        REFERENCES event(event_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_assignment_counselor FOREIGN KEY (counselor_id)
        REFERENCES counselor(counselor_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_event_assignment UNIQUE (event_id, counselor_id)
);

CREATE TABLE event_participation (
    event_participation_id bigint GENERATED ALWAYS AS IDENTITY,
    event_id bigint NOT NULL,
    squad_id bigint NOT NULL,
    score numeric(6,2),
    place integer,
    result_comment text,

    CONSTRAINT pk_event_participation PRIMARY KEY (event_participation_id),
    CONSTRAINT fk_participation_event FOREIGN KEY (event_id)
        REFERENCES event(event_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_participation_squad FOREIGN KEY (squad_id)
        REFERENCES squad(squad_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT uq_event_participation UNIQUE (event_id, squad_id),
    CONSTRAINT ck_participation_score CHECK (score IS NULL OR score >= 0),
    CONSTRAINT ck_participation_place CHECK (place IS NULL OR place > 0)
);

CREATE INDEX ix_event_type_id ON event (event_type_id);
CREATE INDEX ix_event_venue_id ON event (venue_id);
CREATE INDEX ix_event_date_start ON event (event_date, start_time);
CREATE INDEX ix_event_assignment_event_id ON event_assignment (event_id);
CREATE INDEX ix_event_assignment_counselor_id ON event_assignment (counselor_id);
CREATE INDEX ix_event_participation_event_id ON event_participation (event_id);
CREATE INDEX ix_event_participation_squad_id ON event_participation (squad_id);
