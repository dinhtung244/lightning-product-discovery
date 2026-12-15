-- Offline Product Research data, separate from the existing filtering engine.
CREATE SCHEMA IF NOT EXISTS research;
CREATE TABLE IF NOT EXISTS research.categories (
    category_id text PRIMARY KEY,
    name text NOT NULL
);
CREATE TABLE IF NOT EXISTS research.tiktok_products (
    product_id text PRIMARY KEY,
    title text NOT NULL,
    search_title text NOT NULL,
    image_url text,
    price_vnd numeric(20,2),
    currency text,
    sold_count bigint,
    rating double precision,
    review_count bigint,
    shop_name text,
    seller_id text,
    product_url text,
    brand text,
    imported_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS research.tiktok_product_categories (
    product_id text NOT NULL REFERENCES research.tiktok_products ON DELETE CASCADE,
    category_id text NOT NULL REFERENCES research.categories,
    PRIMARY KEY (product_id, category_id)
);
CREATE TABLE IF NOT EXISTS research.product_clusters (
    cluster_id text PRIMARY KEY,
    category_id text NOT NULL REFERENCES research.categories,
    keyword text NOT NULL,
    UNIQUE (category_id, keyword)
);
CREATE TABLE IF NOT EXISTS research.product_cluster_members (
    cluster_id text NOT NULL REFERENCES research.product_clusters ON DELETE CASCADE,
    product_id text NOT NULL REFERENCES research.tiktok_products ON DELETE CASCADE,
    PRIMARY KEY (cluster_id, product_id)
);
CREATE TABLE IF NOT EXISTS research.facebook_ads (
    ad_id text PRIMARY KEY,
    page_id text NOT NULL,
    page_info jsonb NOT NULL,
    active boolean,
    start_date bigint,
    end_date bigint,
    format text,
    source_url text,
    link_url text,
    text text,
    title text,
    link_description text,
    media jsonb NOT NULL,
    creatives jsonb NOT NULL,
    landing_links jsonb NOT NULL,
    imported_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS research.product_ad_matches (
    cluster_id text NOT NULL REFERENCES research.product_clusters ON DELETE CASCADE,
    ad_id text NOT NULL REFERENCES research.facebook_ads ON DELETE CASCADE,
    semantic_score double precision,
    fuzzy_score double precision,
    evidence jsonb NOT NULL,
    PRIMARY KEY (cluster_id, ad_id)
);
CREATE INDEX IF NOT EXISTS research_category_products ON research.tiktok_product_categories (category_id, product_id);
CREATE INDEX IF NOT EXISTS research_products_sold ON research.tiktok_products (sold_count DESC NULLS LAST, product_id);
CREATE INDEX IF NOT EXISTS research_products_price ON research.tiktok_products (price_vnd, product_id);
CREATE INDEX IF NOT EXISTS research_product_memberships ON research.product_cluster_members (product_id, cluster_id);
CREATE INDEX IF NOT EXISTS research_matches_order ON research.product_ad_matches (cluster_id, semantic_score DESC NULLS LAST, fuzzy_score DESC NULLS LAST, ad_id);
CREATE INDEX IF NOT EXISTS research_ads_page ON research.facebook_ads (page_id);
