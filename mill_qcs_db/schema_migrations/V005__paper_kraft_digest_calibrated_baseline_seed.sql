-- [Fennoscandian Pulp & Paper Mill Automation & Web-Handling Drive Systems]
-- Architecture Paradigm: COUPLED_WEB_TENSION_CASCADE
-- Standard: TAPPI-T236-ISO-536-PAPTAC-QCS-2026 | Revision 05

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_domain;
CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_rollup;

-- Entity 1: SmeltRecoveryBoiler (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    sulfidity_white_liquor DOUBLE PRECISION NOT NULL,
    reduction_efficiency_pct DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_tomlinson_recovery_boil_r5_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_tomlinson_recovery_boil_r5_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_tomlinson_recovery_boil_r5_station_ts
    ON paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_tomlinson_recovery_boil_r5_breaker
    ON paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_tomlinson_recovery_boil_r5_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(sulfidity_white_liquor) AS avg_sulfidity_white_liquor,
    STDDEV_POP(sulfidity_white_liquor) AS sd_sulfidity_white_liquor,
    AVG(reduction_efficiency_pct) AS avg_reduction_efficiency_pct,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_tomlinson_recovery_boil_r5()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.sulfidity_white_liquor - (94.5)) / GREATEST(ABS(94.5), 1e-6);
    IF v_rel_err > 36.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_tomlinson_recovery_boil_r5
    ON paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5;
CREATE TRIGGER tg_tomlinson_recovery_boil_r5
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_tomlinson_recovery_boil_r5();

INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-001', 1763600500200, 'STEADY_NOMINAL',
    94.417935, 16.249491, -0.082065,
    0.4103, FALSE, 'sha256:paper_kr_tomlinso_r5_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-002', 1763600500400, 'CALIBRATION_SWEEP',
    94.489198, 16.231346, -0.010802,
    0.054, FALSE, 'sha256:paper_kr_tomlinso_r5_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-003', 1763600500600, 'DYNAMIC_LOAD_STEP',
    94.564235, 16.204306, 0.064235,
    0.3212, FALSE, 'sha256:paper_kr_tomlinso_r5_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-004', 1763600500800, 'HARMONIC_MITIGATION',
    94.616832, 16.172638, 0.116832,
    0.5842, FALSE, 'sha256:paper_kr_tomlinso_r5_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-005', 1763600501000, 'REDUNDANT_VOTING',
    94.628617, 16.141344, 0.128617,
    0.6431, FALSE, 'sha256:paper_kr_tomlinso_r5_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-006', 1763600501200, 'BOUNDARY_GUARD',
    94.595472, 16.115363, 0.095472,
    0.4774, FALSE, 'sha256:paper_kr_tomlinso_r5_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-007', 1763600501400, 'STEADY_NOMINAL',
    94.528976, 16.098798, 0.028976,
    0.1449, FALSE, 'sha256:paper_kr_tomlinso_r5_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-008', 1763600501600, 'CALIBRATION_SWEEP',
    94.452358, 16.094263, -0.047642,
    0.2382, FALSE, 'sha256:paper_kr_tomlinso_r5_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-009', 1763600501800, 'DYNAMIC_LOAD_STEP',
    94.392383, 16.102475, -0.107617,
    0.5381, FALSE, 'sha256:paper_kr_tomlinso_r5_009'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-010', 1763600502000, 'HARMONIC_MITIGATION',
    94.370001, 16.122137, -0.129999,
    0.65, FALSE, 'sha256:paper_kr_tomlinso_r5_010'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-011', 1763600502200, 'REDUNDANT_VOTING',
    94.393032, 16.150144, -0.106968,
    0.5348, FALSE, 'sha256:paper_kr_tomlinso_r5_011'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-012', 1763600502400, 'BOUNDARY_GUARD',
    94.45343, 16.182076, -0.04657,
    0.2329, FALSE, 'sha256:paper_kr_tomlinso_r5_012'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-013', 1763600502600, 'STEADY_NOMINAL',
    94.530096, 16.212891, 0.030096,
    0.1505, FALSE, 'sha256:paper_kr_tomlinso_r5_013'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-014', 1763600502800, 'CALIBRATION_SWEEP',
    94.596249, 16.237724, 0.096249,
    0.4812, FALSE, 'sha256:paper_kr_tomlinso_r5_014'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-015', 1763600503000, 'DYNAMIC_LOAD_STEP',
    94.628779, 16.252654, 0.128779,
    0.6439, FALSE, 'sha256:paper_kr_tomlinso_r5_015'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-016', 1763600503200, 'HARMONIC_MITIGATION',
    94.616323, 16.255324, 0.116323,
    0.5816, FALSE, 'sha256:paper_kr_tomlinso_r5_016'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-017', 1763600503400, 'REDUNDANT_VOTING',
    94.563232, 16.245313, 0.063232,
    0.3162, FALSE, 'sha256:paper_kr_tomlinso_r5_017'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-018', 1763600503600, 'BOUNDARY_GUARD',
    94.488052, 16.2242, -0.011948,
    0.0597, FALSE, 'sha256:paper_kr_tomlinso_r5_018'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-019', 1763600503800, 'STEADY_NOMINAL',
    94.417046, 16.195321, -0.082954,
    0.4148, FALSE, 'sha256:paper_kr_tomlinso_r5_019'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-020', 1763600504000, 'CALIBRATION_SWEEP',
    94.375018, 16.163233, -0.124982,
    0.6249, FALSE, 'sha256:paper_kr_tomlinso_r5_020'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-021', 1763600504200, 'DYNAMIC_LOAD_STEP',
    94.37665, 16.133003, -0.12335,
    0.6168, FALSE, 'sha256:paper_kr_tomlinso_r5_021'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-022', 1763600504400, 'HARMONIC_MITIGATION',
    94.421372, 16.109403, -0.078628,
    0.3931, FALSE, 'sha256:paper_kr_tomlinso_r5_022'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-023', 1763600504600, 'REDUNDANT_VOTING',
    94.49356, 16.09616, -0.00644,
    0.0322, FALSE, 'sha256:paper_kr_tomlinso_r5_023'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-024', 1763600504800, 'BOUNDARY_GUARD',
    94.567999, 16.095363, 0.067999,
    0.34, FALSE, 'sha256:paper_kr_tomlinso_r5_024'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-025', 1763600505000, 'STEADY_NOMINAL',
    94.618683, 16.10714, 0.118683,
    0.5934, FALSE, 'sha256:paper_kr_tomlinso_r5_025'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-026', 1763600505200, 'CALIBRATION_SWEEP',
    94.627908, 16.12963, 0.127908,
    0.6395, FALSE, 'sha256:paper_kr_tomlinso_r5_026'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-027', 1763600505400, 'DYNAMIC_LOAD_STEP',
    94.592451, 16.159284, 0.092451,
    0.4623, FALSE, 'sha256:paper_kr_tomlinso_r5_027'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-028', 1763600505600, 'HARMONIC_MITIGATION',
    94.524698, 16.191418, 0.024698,
    0.1235, FALSE, 'sha256:paper_kr_tomlinso_r5_028'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-029', 1763600505800, 'REDUNDANT_VOTING',
    94.448318, 16.22096, -0.051682,
    0.2584, FALSE, 'sha256:paper_kr_tomlinso_r5_029'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-030', 1763600506000, 'BOUNDARY_GUARD',
    94.389991, 16.243247, -0.110009,
    0.55, FALSE, 'sha256:paper_kr_tomlinso_r5_030'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-031', 1763600506200, 'STEADY_NOMINAL',
    94.370094, 16.254758, -0.129906,
    0.6495, FALSE, 'sha256:paper_kr_tomlinso_r5_031'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-032', 1763600506400, 'CALIBRATION_SWEEP',
    94.395577, 16.253678, -0.104423,
    0.5221, FALSE, 'sha256:paper_kr_tomlinso_r5_032'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-033', 1763600506600, 'DYNAMIC_LOAD_STEP',
    94.457537, 16.240176, -0.042463,
    0.2123, FALSE, 'sha256:paper_kr_tomlinso_r5_033'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-034', 1763600506800, 'HARMONIC_MITIGATION',
    94.534332, 16.216384, 0.034332,
    0.1717, FALSE, 'sha256:paper_kr_tomlinso_r5_034'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-035', 1763600507000, 'REDUNDANT_VOTING',
    94.599133, 16.186059, 0.099133,
    0.4957, FALSE, 'sha256:paper_kr_tomlinso_r5_035'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-036', 1763600507200, 'BOUNDARY_GUARD',
    94.629304, 16.153987, 0.129304,
    0.6465, FALSE, 'sha256:paper_kr_tomlinso_r5_036'
);
INSERT INTO paper_kraft_dige_domain.tbl_tomlinson_recovery_boil_r5 (
    station_code, captured_epoch_ms, operating_mode,
    sulfidity_white_liquor, reduction_efficiency_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-SMELTR-R5-037', 1763600507400, 'STEADY_NOMINAL',
    94.614305, 16.125233, 0.114305,
    0.5715, FALSE, 'sha256:paper_kr_tomlinso_r5_037'
);

-- Entity 2: ZoneCrownCalender (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_calender_thermoroll_nip_r5 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    parker_print_surf_um DOUBLE PRECISION NOT NULL,
    caliper_thickness_um DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_calender_thermoroll_nip_r5_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_calender_thermoroll_nip_r5_z CHECK (normalized_z_score >= 0.0)
