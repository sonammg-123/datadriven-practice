CREATE TABLE truck (
    truck_id TEXT,  /* no type on the canvas */
    truck_name TEXT,  /* no type on the canvas */
    PRIMARY KEY (truck_id)
);

CREATE TABLE location (
    location_id TEXT,  /* no type on the canvas */
    location_name TEXT,  /* no type on the canvas */
    location_address TEXT,  /* no type on the canvas */
    PRIMARY KEY (location_id)
);

CREATE TABLE menu_item (
    menu_item_id TEXT,  /* no type on the canvas */
    truck_id TEXT,  /* no type on the canvas */
    dish_name TEXT,  /* no type on the canvas */
    current_price TEXT,  /* no type on the canvas */
    PRIMARY KEY (menu_item_id)
);

CREATE TABLE orders (
    order_id TEXT,  /* no type on the canvas */
    truck_id TEXT,  /* no type on the canvas */
    location_id TEXT,  /* no type on the canvas */
    ordered_at TEXT,  /* no type on the canvas */
    PRIMARY KEY (order_id)
);

CREATE TABLE order_line (
    order_id TEXT,  /* no type on the canvas */
    line_no TEXT,  /* no type on the canvas */
    menu_item_id TEXT,  /* no type on the canvas */
    quantity TEXT,  /* no type on the canvas */
    unit_price TEXT  /* no type on the canvas */
);

ALTER TABLE menu_item
    ADD FOREIGN KEY (menu_item_id) REFERENCES truck (truck_id);

ALTER TABLE orders
    ADD FOREIGN KEY (truck_id) REFERENCES truck (truck_id);

ALTER TABLE orders
    ADD FOREIGN KEY (location_id) REFERENCES location (location_id);

ALTER TABLE order_line
    ADD FOREIGN KEY (order_id) REFERENCES orders (order_id);

ALTER TABLE order_line
    ADD FOREIGN KEY (menu_item_id) REFERENCES menu_item (menu_item_id);
