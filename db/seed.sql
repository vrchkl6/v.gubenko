CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE event_type (
    event_type_id integer GENERATED ALWAYS AS IDENTITY,
    name varchar(80) NOT NULL,
    description text,
    is_competitive boolean NOT NULL DEFAULT false,

    CONSTRAINT pk_event_type PRIMARY KEY (event_type_id),
    CONSTRAINT uq_event_type_name UNIQUE (name)
);

CREATE TABLE venue (
    venue_id integer GENERATED ALWAYS AS IDENTITY,
    name varchar(100) NOT NULL,
    capacity integer NOT NULL,
    location_description text,

    CONSTRAINT pk_venue PRIMARY KEY (venue_id),
    CONSTRAINT uq_venue_name UNIQUE (name),
    CONSTRAINT ck_venue_capacity CHECK (capacity > 0)
);

CREATE TABLE counselor (
    counselor_id integer GENERATED ALWAYS AS IDENTITY,
    first_name varchar(50) NOT NULL,
    last_name varchar(50) NOT NULL,
    shifts_worked integer NOT NULL DEFAULT 0,
    phone varchar(20),
    is_active boolean NOT NULL DEFAULT true,

    CONSTRAINT pk_counselor PRIMARY KEY (counselor_id),
    CONSTRAINT ck_counselor_experience CHECK (shifts_worked >= 0),
    CONSTRAINT uq_counselor_phone UNIQUE (phone)
);

CREATE TABLE event (
    event_id integer GENERATED ALWAYS AS IDENTITY,
    title varchar(100) NOT NULL,
    event_date date NOT NULL,
    start_time time NOT NULL,
    end_time time NOT NULL,
    event_type_id integer NOT NULL,
    venue_id integer NOT NULL,

    CONSTRAINT pk_event PRIMARY KEY (event_id),
    CONSTRAINT fk_event_type FOREIGN KEY (event_type_id)
        REFERENCES event_type(event_type_id),
    CONSTRAINT fk_event_venue FOREIGN KEY (venue_id)
        REFERENCES venue(venue_id),
    CONSTRAINT ck_event_time CHECK (start_time < end_time)
);

CREATE TABLE squad (
    squad_id integer GENERATED ALWAYS AS IDENTITY,
    name varchar(50) NOT NULL,
    age_group varchar(30) NOT NULL,
    capacity integer NOT NULL,
    shift_number integer NOT NULL,

    CONSTRAINT pk_squad PRIMARY KEY (squad_id),
    CONSTRAINT uq_squad_name UNIQUE (name),
    CONSTRAINT ck_squad_capacity CHECK (capacity > 0),
    CONSTRAINT ck_squad_shift CHECK (shift_number > 0)
);

CREATE TABLE event_assignment (
    event_assignment_id integer GENERATED ALWAYS AS IDENTITY,
    event_id integer NOT NULL,
    counselor_id integer NOT NULL,
    responsibility varchar(100) NOT NULL,
    assigned_at date NOT NULL DEFAULT CURRENT_DATE,

    CONSTRAINT pk_event_assignment PRIMARY KEY (event_assignment_id),
    CONSTRAINT fk_assignment_event FOREIGN KEY (event_id)
        REFERENCES event(event_id),
    CONSTRAINT fk_assignment_counselor FOREIGN KEY (counselor_id)
        REFERENCES counselor(counselor_id),
    CONSTRAINT uq_event_assignment UNIQUE (event_id, counselor_id)
);

CREATE TABLE event_participation (
    event_participation_id integer GENERATED ALWAYS AS IDENTITY,
    event_id integer NOT NULL,
    squad_id integer NOT NULL,
    score numeric(6,2),
    place integer,
    result_comment text,

    CONSTRAINT pk_event_participation PRIMARY KEY (event_participation_id),
    CONSTRAINT fk_participation_event FOREIGN KEY (event_id)
        REFERENCES event(event_id),
    CONSTRAINT fk_participation_squad FOREIGN KEY (squad_id)
        REFERENCES squad(squad_id),
    CONSTRAINT uq_event_participation UNIQUE (event_id, squad_id),
    CONSTRAINT ck_participation_score CHECK (score IS NULL OR score >= 0),
    CONSTRAINT ck_participation_place CHECK (place IS NULL OR place > 0)
);

ALTER TABLE event
ADD CONSTRAINT ex_event_no_overlap
EXCLUDE USING gist (
    venue_id WITH =,
    tsrange(
        event_date + start_time,
        event_date + end_time,
        '[)'
    ) WITH &&
);

CREATE INDEX ix_event_type_id ON event (event_type_id);
CREATE INDEX ix_event_venue_id ON event (venue_id);
CREATE INDEX ix_event_assignment_event_id ON event_assignment (event_id);
CREATE INDEX ix_event_assignment_counselor_id ON event_assignment (counselor_id);
CREATE INDEX ix_event_participation_event_id ON event_participation (event_id);
CREATE INDEX ix_event_participation_squad_id ON event_participation (squad_id);
