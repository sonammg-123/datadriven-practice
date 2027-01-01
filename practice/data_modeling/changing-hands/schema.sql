CREATE TABLE consumers (
    consumers_id TEXT,  /* no type on the canvas */
    name TEXT,  /* no type on the canvas */
    city TEXT,  /* no type on the canvas */
    created_at TEXT,  /* no type on the canvas */
    PRIMARY KEY (consumers_id)
);

CREATE TABLE merchants (
    merchant_id TEXT,  /* no type on the canvas */
    name TEXT,  /* no type on the canvas */
    city TEXT,  /* no type on the canvas */
    category TEXT,  /* no type on the canvas */
    PRIMARY KEY (merchant_id)
);

CREATE TABLE couriers (
    courier_id TEXT,  /* no type on the canvas */
    name TEXT,  /* no type on the canvas */
    vehichle_type TEXT,  /* no type on the canvas */
    joined_at TEXT,  /* no type on the canvas */
    PRIMARY KEY (courier_id)
);

CREATE TABLE orders (
    order_id TEXT,  /* no type on the canvas */
    consumer_id TEXT,  /* no type on the canvas */
    merchnat_id TEXT,  /* no type on the canvas */
    placed_at TEXT,  /* no type on the canvas */
    order_status TEXT,  /* no type on the canvas */
    order_revenue TEXT,  /* no type on the canvas */
    PRIMARY KEY (order_id)
);

CREATE TABLE delivery_attempts (
    attempt_id TEXT,  /* no type on the canvas */
    courier_id TEXT,  /* no type on the canvas */
    order_id TEXT,  /* no type on the canvas */
    attempt_number TEXT,  /* no type on the canvas */
    accepted_at TEXT,  /* no type on the canvas */
    picked_up_at TEXT,  /* no type on the canvas */
    cancelled_at TEXT,  /* no type on the canvas */
    dropped_off_at TEXT,  /* no type on the canvas */
    attempt_status TEXT,  /* no type on the canvas */
    cancellation_reason TEXT,  /* no type on the canvas */
    PRIMARY KEY (attempt_id),
    UNIQUE (order_id),
    UNIQUE (attempt_number)
);

ALTER TABLE orders
    ADD FOREIGN KEY (consumer_id) REFERENCES consumers (consumers_id);

ALTER TABLE orders
    ADD FOREIGN KEY (merchnat_id) REFERENCES merchants (merchant_id);

ALTER TABLE orders
    ADD FOREIGN KEY (order_id) REFERENCES delivery_attempts (order_id);

ALTER TABLE delivery_attempts
    ADD FOREIGN KEY (courier_id) REFERENCES couriers (courier_id);
