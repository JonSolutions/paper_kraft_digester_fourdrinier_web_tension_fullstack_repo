-- [Fennoscandian Pulp & Paper Mill Automation & Web-Handling Drive Systems]
-- Architecture Paradigm: COUPLED_WEB_TENSION_CASCADE
-- Standard: TAPPI-T236-ISO-536-PAPTAC-QCS-2026 | Revision 04

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_domain;
CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_rollup;

-- Entity 1: TraversingBasisScanner (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    conditioned_grammage_gsm DOUBLE PRECISION NOT NULL,
    moisture_streak_pct DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_qcs_krypton_beta_gauge_r4_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_qcs_krypton_beta_gauge_r4_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_qcs_krypton_beta_gauge_r4_station_ts
    ON paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_qcs_krypton_beta_gauge_r4_breaker
    ON paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_qcs_krypton_beta_gauge_r4_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(conditioned_grammage_gsm) AS avg_conditioned_grammage_gsm,
    STDDEV_POP(conditioned_grammage_gsm) AS sd_conditioned_grammage_gsm,
    AVG(moisture_streak_pct) AS avg_moisture_streak_pct,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_qcs_krypton_beta_gauge_r4()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.conditioned_grammage_gsm - (75.0)) / GREATEST(ABS(75.0), 1e-6);
    IF v_rel_err > 45.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_qcs_krypton_beta_gauge_r4
    ON paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4;
CREATE TRIGGER tg_qcs_krypton_beta_gauge_r4
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_qcs_krypton_beta_gauge_r4();

INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-001', 1763600400200, 'BOUNDARY_GUARD',
    74.838525, 13.31102, -0.161475,
    0.6459, FALSE, 'sha256:paper_kr_qcs_kryp_r4_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-002', 1763600400400, 'STEADY_NOMINAL',
    74.856439, 13.296157, -0.143561,
    0.5742, FALSE, 'sha256:paper_kr_qcs_kryp_r4_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-003', 1763600400600, 'CALIBRATION_SWEEP',
    74.924502, 13.274006, -0.075498,
    0.302, FALSE, 'sha256:paper_kr_qcs_kryp_r4_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-004', 1763600400800, 'DYNAMIC_LOAD_STEP',
    75.018939, 13.248066, 0.018939,
    0.0758, FALSE, 'sha256:paper_kr_qcs_kryp_r4_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-005', 1763600401000, 'HARMONIC_MITIGATION',
    75.10676, 13.22243, 0.10676,
    0.427, FALSE, 'sha256:paper_kr_qcs_kryp_r4_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-006', 1763600401200, 'REDUNDANT_VOTING',
    75.157287, 13.201148, 0.157287,
    0.6291, FALSE, 'sha256:paper_kr_qcs_kryp_r4_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-007', 1763600401400, 'BOUNDARY_GUARD',
    75.152869, 13.187578, 0.152869,
    0.6115, FALSE, 'sha256:paper_kr_qcs_kryp_r4_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-008', 1763600401600, 'STEADY_NOMINAL',
    75.095049, 13.183863, 0.095049,
    0.3802, FALSE, 'sha256:paper_kr_qcs_kryp_r4_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-009', 1763600401800, 'CALIBRATION_SWEEP',
    75.004026, 13.19059, 0.004026,
    0.0161, FALSE, 'sha256:paper_kr_qcs_kryp_r4_009'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-010', 1763600402000, 'DYNAMIC_LOAD_STEP',
    74.911597, 13.206696, -0.088403,
    0.3536, FALSE, 'sha256:paper_kr_qcs_kryp_r4_010'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-011', 1763600402200, 'HARMONIC_MITIGATION',
    74.850049, 13.229639, -0.149951,
    0.5998, FALSE, 'sha256:paper_kr_qcs_kryp_r4_011'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-012', 1763600402400, 'REDUNDANT_VOTING',
    74.840884, 13.255797, -0.159116,
    0.6365, FALSE, 'sha256:paper_kr_qcs_kryp_r4_012'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-013', 1763600402600, 'BOUNDARY_GUARD',
    74.887302, 13.281039, -0.112698,
    0.4508, FALSE, 'sha256:paper_kr_qcs_kryp_r4_013'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-014', 1763600402800, 'STEADY_NOMINAL',
    74.973089, 13.301381, -0.026911,
    0.1076, FALSE, 'sha256:paper_kr_qcs_kryp_r4_014'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-015', 1763600403000, 'CALIBRATION_SWEEP',
    75.068277, 13.313611, 0.068277,
    0.2731, FALSE, 'sha256:paper_kr_qcs_kryp_r4_015'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-016', 1763600403200, 'DYNAMIC_LOAD_STEP',
    75.139614, 13.315799, 0.139614,
    0.5585, FALSE, 'sha256:paper_kr_qcs_kryp_r4_016'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-017', 1763600403400, 'HARMONIC_MITIGATION',
    75.162179, 13.307598, 0.162179,
    0.6487, FALSE, 'sha256:paper_kr_qcs_kryp_r4_017'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-018', 1763600403600, 'REDUNDANT_VOTING',
    75.128091, 13.290303, 0.128091,
    0.5124, FALSE, 'sha256:paper_kr_qcs_kryp_r4_018'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-019', 1763600403800, 'BOUNDARY_GUARD',
    75.049257, 13.266646, 0.049257,
    0.197, FALSE, 'sha256:paper_kr_qcs_kryp_r4_019'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-020', 1763600404000, 'STEADY_NOMINAL',
    74.953216, 13.240361, -0.046784,
    0.1871, FALSE, 'sha256:paper_kr_qcs_kryp_r4_020'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-021', 1763600404200, 'CALIBRATION_SWEEP',
    74.873518, 13.215597, -0.126482,
    0.5059, FALSE, 'sha256:paper_kr_qcs_kryp_r4_021'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-022', 1763600404400, 'DYNAMIC_LOAD_STEP',
    74.838004, 13.196265, -0.161996,
    0.648, FALSE, 'sha256:paper_kr_qcs_kryp_r4_022'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-023', 1763600404600, 'HARMONIC_MITIGATION',
    74.85908, 13.185417, -0.14092,
    0.5637, FALSE, 'sha256:paper_kr_qcs_kryp_r4_023'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-024', 1763600404800, 'REDUNDANT_VOTING',
    74.929383, 13.184764, -0.070617,
    0.2825, FALSE, 'sha256:paper_kr_qcs_kryp_r4_024'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-025', 1763600405000, 'BOUNDARY_GUARD',
    75.024355, 13.194412, 0.024355,
    0.0974, FALSE, 'sha256:paper_kr_qcs_kryp_r4_025'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-026', 1763600405200, 'STEADY_NOMINAL',
    75.110819, 13.212835, 0.110819,
    0.4433, FALSE, 'sha256:paper_kr_qcs_kryp_r4_026'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-027', 1763600405400, 'CALIBRATION_SWEEP',
    75.158571, 13.237126, 0.158571,
    0.6343, FALSE, 'sha256:paper_kr_qcs_kryp_r4_027'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-028', 1763600405600, 'DYNAMIC_LOAD_STEP',
    75.150929, 13.263449, 0.150929,
    0.6037, FALSE, 'sha256:paper_kr_qcs_kryp_r4_028'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-029', 1763600405800, 'HARMONIC_MITIGATION',
    75.090564, 13.287649, 0.090564,
    0.3623, FALSE, 'sha256:paper_kr_qcs_kryp_r4_029'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-030', 1763600406000, 'REDUNDANT_VOTING',
    74.998562, 13.305905, -0.001438,
    0.0058, FALSE, 'sha256:paper_kr_qcs_kryp_r4_030'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-031', 1763600406200, 'BOUNDARY_GUARD',
    74.907062, 13.315335, -0.092938,
    0.3718, FALSE, 'sha256:paper_kr_qcs_kryp_r4_031'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-032', 1763600406400, 'STEADY_NOMINAL',
    74.848028, 13.31445, -0.151972,
    0.6079, FALSE, 'sha256:paper_kr_qcs_kryp_r4_032'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-033', 1763600406600, 'CALIBRATION_SWEEP',
    74.842083, 13.30339, -0.157917,
    0.6317, FALSE, 'sha256:paper_kr_qcs_kryp_r4_033'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-034', 1763600406800, 'DYNAMIC_LOAD_STEP',
    74.891302, 13.2839, -0.108698,
    0.4348, FALSE, 'sha256:paper_kr_qcs_kryp_r4_034'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-035', 1763600407000, 'HARMONIC_MITIGATION',
    74.978493, 13.259059, -0.021507,
    0.086, FALSE, 'sha256:paper_kr_qcs_kryp_r4_035'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-036', 1763600407200, 'REDUNDANT_VOTING',
    75.073197, 13.232787, 0.073197,
    0.2928, FALSE, 'sha256:paper_kr_qcs_kryp_r4_036'
);
INSERT INTO paper_kraft_dige_domain.tbl_qcs_krypton_beta_gauge_r4 (
    station_code, captured_epoch_ms, operating_mode,
    conditioned_grammage_gsm, moisture_streak_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-TRAVER-R4-037', 1763600407400, 'BOUNDARY_GUARD',
    75.142331, 13.209233, 0.142331,
    0.5693, FALSE, 'sha256:paper_kr_qcs_kryp_r4_037'
);

-- Entity 2: SevenEffectFallingFilm (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    firing_solids_wt_pct DOUBLE PRECISION NOT NULL,
    tall_oil_soap_skimmed DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_black_liquor_evaporator_r4_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_black_liquor_evaporator_r4_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_black_liquor_evaporator_r4_station_ts
    ON paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_black_liquor_evaporator_r4_breaker
    ON paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_black_liquor_evaporator_r4_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(firing_solids_wt_pct) AS avg_firing_solids_wt_pct,
    STDDEV_POP(firing_solids_wt_pct) AS sd_firing_solids_wt_pct,
    AVG(tall_oil_soap_skimmed) AS avg_tall_oil_soap_skimmed,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_black_liquor_evaporator_r4()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.firing_solids_wt_pct - (74.2)) / GREATEST(ABS(74.2), 1e-6);
    IF v_rel_err > 63.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_black_liquor_evaporator_r4
    ON paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4;
CREATE TRIGGER tg_black_liquor_evaporator_r4
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_black_liquor_evaporator_r4();

INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-001', 1763600400200, 'BOUNDARY_GUARD',
    73.973935, 13.190468, -0.226065,
    0.6459, FALSE, 'sha256:paper_kr_black_li_r4_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-002', 1763600400400, 'STEADY_NOMINAL',
    73.999014, 13.175739, -0.200986,
    0.5742, FALSE, 'sha256:paper_kr_black_li_r4_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-003', 1763600400600, 'CALIBRATION_SWEEP',
    74.094303, 13.153789, -0.105697,
    0.302, FALSE, 'sha256:paper_kr_black_li_r4_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-004', 1763600400800, 'DYNAMIC_LOAD_STEP',
    74.226515, 13.128083, 0.026515,
    0.0758, FALSE, 'sha256:paper_kr_black_li_r4_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-005', 1763600401000, 'HARMONIC_MITIGATION',
    74.349464, 13.10268, 0.149464,
    0.427, FALSE, 'sha256:paper_kr_black_li_r4_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-006', 1763600401200, 'REDUNDANT_VOTING',
    74.420202, 13.08159, 0.220202,
    0.6291, FALSE, 'sha256:paper_kr_black_li_r4_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-007', 1763600401400, 'BOUNDARY_GUARD',
    74.414016, 13.068143, 0.214016,
    0.6115, FALSE, 'sha256:paper_kr_black_li_r4_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-008', 1763600401600, 'STEADY_NOMINAL',
    74.333069, 13.064462, 0.133069,
    0.3802, FALSE, 'sha256:paper_kr_black_li_r4_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_black_liquor_evaporator_r4 (
    station_code, captured_epoch_ms, operating_mode,
    firing_solids_wt_pct, tall_oil_soap_skimmed, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SEVENE-R4-009', 1763600401800, 'CALIBRATION_SWEEP',
