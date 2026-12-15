EXECUTE IMMEDIATE $$
DECLARE
  kpi_mismatch EXCEPTION (-20001, 'Regional sales KPI mismatch');
  actual_rows NUMBER;
  north_matches NUMBER;
  south_matches NUMBER;
BEGIN
  SELECT COUNT(*),
         COUNT_IF(region = 'NORTH' AND order_count = 3 AND total_revenue = 230.00),
         COUNT_IF(region = 'SOUTH' AND order_count = 1 AND total_revenue = 50.00)
    INTO :actual_rows, :north_matches, :south_matches
    FROM MART_REVENUE_BY_REGION;
  IF (actual_rows <> 2 OR COALESCE(north_matches, 0) <> 1 OR COALESCE(south_matches, 0) <> 1) THEN
    RAISE kpi_mismatch;
  END IF;
  RETURN 'KPI PASS';
END;
$$;