-- =============================================================
-- Fallback: INTERNAL stage named LANDING_STAGE
-- =============================================================
-- Use only while the Azure landing zone is unavailable.
-- Same name and <source_system>/<dataset>/ layout as the ADLS
-- stage, so 04_copy_into.sql and run_copy.py work unchanged.
-- Run BEFORE 03: 03's CREATE STAGE IF NOT EXISTS then skips
-- the external stage and only creates the file formats.
-- Files are uploaded by loaders/snowflake/put_to_landing_stage.py
-- =============================================================

USE ROLE PENSION_DEVELOPER;
USE WAREHOUSE PENSION_WH;
USE DATABASE PENSION_DEV;
USE SCHEMA RAW_ONCAP;

CREATE STAGE IF NOT EXISTS LANDING_STAGE
  COMMENT = 'Internal fallback stage; mirrors ADLS landing layout.';
