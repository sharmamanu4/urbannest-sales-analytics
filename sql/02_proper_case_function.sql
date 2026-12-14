-- ============================================================
-- UrbanNest Sales Analytics | 02_proper_case_function.sql
-- Purpose: Custom MySQL function to properly capitalize
-- multi-word text (e.g., "home decor" -> "Home Decor").
--
-- NOTE: current_char / prev_char MUST be VARCHAR(1), not CHAR(1).
-- MySQL's CHAR type silently strips trailing spaces on read,
-- which breaks both the space-detection logic and drops spaces
-- from the output entirely. This was a real bug hit during
-- development -- documented here as a debugging talking point.
-- ============================================================

USE urbannest_sales;

DROP FUNCTION IF EXISTS proper_case;

DELIMITER $$

CREATE FUNCTION proper_case(input_text VARCHAR(255))
RETURNS VARCHAR(255)
DETERMINISTIC
BEGIN
    DECLARE result VARCHAR(255) DEFAULT '';
    DECLARE i INT DEFAULT 1;
    DECLARE current_char VARCHAR(1);
    DECLARE prev_char VARCHAR(1) DEFAULT ' ';
    DECLARE cleaned VARCHAR(255);

    SET cleaned = LOWER(TRIM(input_text));

    WHILE i <= CHAR_LENGTH(cleaned) DO
        SET current_char = SUBSTRING(cleaned, i, 1);
        IF prev_char = ' ' THEN
            SET result = CONCAT(result, UPPER(current_char));
        ELSE
            SET result = CONCAT(result, current_char);
        END IF;
        SET prev_char = current_char;
        SET i = i + 1;
    END WHILE;

    RETURN result;
END$$

DELIMITER ;

-- Test
SELECT DISTINCT proper_case(category) AS category_fixed FROM sales_raw ORDER BY category_fixed;
SELECT DISTINCT proper_case(city) AS city_fixed FROM sales_raw ORDER BY city_fixed;
