-- Kirim Cepat (BigQuery): Raw to analysis-ready delivery_events_clean

CREATE OR REPLACE TABLE kirim_cepat.delivery_events_dedup AS
WITH standardized AS (
  SELECT
    order_id,
    courier_partner,
    CASE LOWER(TRIM(city))
      WHEN 'jakarta'  THEN 'Jakarta'
      WHEN 'jkt'      THEN 'Jakarta'
      WHEN 'surabaya' THEN 'Surabaya'
      WHEN 'sby'      THEN 'Surabaya'
      WHEN 'bandung'  THEN 'Bandung'
      WHEN 'bdg'      THEN 'Bandung'
      WHEN 'medan'    THEN 'Medan'
      WHEN 'mdn'      THEN 'Medan'
      ELSE TRIM(city)
    END AS city,
    promised_time,
    actual_time,
    distance_km,
    package_type
  FROM delivery_events_raw
),
no_exact_dups AS (
  SELECT DISTINCT * FROM standardized
)
SELECT *
FROM no_exact_dups
WHERE TRUE
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY order_id
  ORDER BY actual_time ASC NULLS LAST
) = 1;

CREATE OR REPLACE TABLE kirim_cepat.delivery_events_clean AS
SELECT
  order_id,
  courier_partner,
  city,
  promised_time,
  actual_time,
  CASE WHEN distance_km <= 0 OR distance_km > 100 THEN NULL ELSE distance_km END AS distance_km,
  (distance_km <= 0 OR distance_km > 100) AS bad_distance,
  package_type,
  DIV(DATE_DIFF(DATE(promised_time), DATE '2026-06-01', DAY), 7) + 1 AS week,
  IF(
    DIV(DATE_DIFF(DATE(promised_time), DATE '2026-06-01', DAY), 7) + 1 <= 7,
    'Wk 1-7 (Baseline)',
    'Wk 8-13 (Recent)'
  ) AS period,
  (actual_time IS NULL) AS missing_scan,
  TIMESTAMP_DIFF(actual_time, promised_time, SECOND) / 60.0 AS delay_min,
  CASE
    WHEN actual_time IS NULL THEN NULL
    WHEN actual_time <= promised_time THEN 1
    ELSE 0
  END AS on_time,
  (actual_time IS NOT NULL AND actual_time <= promised_time) AS on_time_strict
FROM delivery_events_dedup;
