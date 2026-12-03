USE group_project;

CREATE INDEX idx_review_date_listing ON Review(date, listing_ID);
--- Makes time-based review queries load faster on the 3.24M-row Review table.

CREATE INDEX idx_listing_room_price_nbhd ON Listing(room_type, price, neighbourhood_id);
--- MySQL doesn't allow us to create indexes based on views so we created one on Listing instead of clean_listing.
--- Makes room-type and neighborhood price comparisons faster.

CREATE INDEX idx_listing_host_price ON Listing(host_ID, price); 
--— Makes host portfolio counts and average price aggregations load quicker.
