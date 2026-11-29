USE group_project;

CREATE INDEX idx_review_date_listing ON Review(date, listing_ID);