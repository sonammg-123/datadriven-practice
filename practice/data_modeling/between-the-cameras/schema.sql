CREATE TABLE toll_sections (
    section_id TEXT,  /* no type on the canvas */
    section_name TEXT,  /* no type on the canvas */
    length TEXT,  /* no type on the canvas */
    PRIMARY KEY (section_id)
);

CREATE TABLE cameras (
    camera_id TEXT,  /* no type on the canvas */
    section_id TEXT,  /* no type on the canvas */
    camera_role TEXT,  /* no type on the canvas */
    PRIMARY KEY (camera_id)
);

CREATE TABLE vehicles (
    vehicle_id TEXT,  /* no type on the canvas */
    plate_number TEXT,  /* no type on the canvas */
    PRIMARY KEY (vehicle_id),
    UNIQUE (plate_number)
);

CREATE TABLE plate_reads (
    read_id TEXT,  /* no type on the canvas */
    camera_id TEXT,  /* no type on the canvas */
    vehicle_id TEXT,  /* no type on the canvas */
    read_at TEXT,  /* no type on the canvas */
    PRIMARY KEY (read_id)
);

CREATE TABLE crossings (
    crossing_id TEXT,  /* no type on the canvas */
    vehicle_id TEXT,  /* no type on the canvas */
    section_id TEXT,  /* no type on the canvas */
    entry_read_id TEXT,  /* no type on the canvas */
    exit_read_id TEXT,  /* no type on the canvas */
    entry_at TEXT,  /* no type on the canvas */
    exit_at TEXT,  /* no type on the canvas */
    crossing_status TEXT,  /* no type on the canvas */
    PRIMARY KEY (crossing_id),
    UNIQUE (entry_read_id),
    UNIQUE (exit_read_id)
);

ALTER TABLE cameras
    ADD FOREIGN KEY (camera_id) REFERENCES toll_sections (section_id);

ALTER TABLE crossings
    ADD FOREIGN KEY (section_id) REFERENCES toll_sections (section_id);

ALTER TABLE plate_reads
    ADD FOREIGN KEY (camera_id) REFERENCES cameras (camera_id);

ALTER TABLE plate_reads
    ADD FOREIGN KEY (vehicle_id) REFERENCES vehicles (vehicle_id);

ALTER TABLE crossings
    ADD FOREIGN KEY (vehicle_id) REFERENCES vehicles (vehicle_id);

ALTER TABLE plate_reads
    ADD FOREIGN KEY (read_id) REFERENCES crossings (entry_read_id);

ALTER TABLE plate_reads
    ADD FOREIGN KEY (read_id) REFERENCES crossings (exit_read_id);
