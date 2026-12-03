-- [Fennoscandian Pulp & Paper Mill Automation & Web-Handling Drive Systems]
-- Architecture Paradigm: COUPLED_WEB_TENSION_CASCADE
-- Standard: TAPPI-T236-ISO-536-PAPTAC-QCS-2026 | Revision 01

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_domain;
CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_rollup;

-- Entity 1: IsothermalCookingZone (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    vroom_h_factor_accum DOUBLE PRECISION NOT NULL,
    blowline_kappa_number DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_kamyr_continuous_digest_r1_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_kamyr_continuous_digest_r1_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_kamyr_continuous_digest_r1_station_ts
    ON paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_kamyr_continuous_digest_r1_breaker
    ON paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_kamyr_continuous_digest_r1_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(vroom_h_factor_accum) AS avg_vroom_h_factor_accum,
    STDDEV_POP(vroom_h_factor_accum) AS sd_vroom_h_factor_accum,
    AVG(blowline_kappa_number) AS avg_blowline_kappa_number,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_kamyr_continuous_digest_r1()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.vroom_h_factor_accum - (24.5)) / GREATEST(ABS(24.5), 1e-6);
    IF v_rel_err > 63.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_kamyr_continuous_digest_r1
    ON paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1;
CREATE TRIGGER tg_kamyr_continuous_digest_r1
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_kamyr_continuous_digest_r1();

INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-001', 1763600100200, 'DYNAMIC_LOAD_STEP',
    24.727403, 5.701135, 0.227403,
    0.6497, FALSE, 'sha256:paper_kr_kamyr_co_r1_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-002', 1763600100400, 'HARMONIC_MITIGATION',
    24.683933, 5.694769, 0.183933,
    0.5255, FALSE, 'sha256:paper_kr_kamyr_co_r1_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-003', 1763600100600, 'REDUNDANT_VOTING',
    24.57621, 5.685282, 0.07621,
    0.2177, FALSE, 'sha256:paper_kr_kamyr_co_r1_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-004', 1763600100800, 'BOUNDARY_GUARD',
    24.441864, 5.674171, -0.058136,
    0.1661, FALSE, 'sha256:paper_kr_kamyr_co_r1_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-005', 1763600101000, 'STEADY_NOMINAL',
    24.327827, 5.663192, -0.172173,
    0.4919, FALSE, 'sha256:paper_kr_kamyr_co_r1_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-006', 1763600101200, 'CALIBRATION_SWEEP',
    24.273935, 5.654076, -0.226065,
    0.6459, FALSE, 'sha256:paper_kr_kamyr_co_r1_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-007', 1763600101400, 'DYNAMIC_LOAD_STEP',
    24.299014, 5.648264, -0.200986,
    0.5742, FALSE, 'sha256:paper_kr_kamyr_co_r1_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-008', 1763600101600, 'HARMONIC_MITIGATION',
    24.394303, 5.646673, -0.105697,
    0.302, FALSE, 'sha256:paper_kr_kamyr_co_r1_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-009', 1763600101800, 'REDUNDANT_VOTING',
    24.526515, 5.649554, 0.026515,
    0.0758, FALSE, 'sha256:paper_kr_kamyr_co_r1_009'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-010', 1763600102000, 'BOUNDARY_GUARD',
    24.649464, 5.656453, 0.149464,
    0.427, FALSE, 'sha256:paper_kr_kamyr_co_r1_010'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-011', 1763600102200, 'STEADY_NOMINAL',
    24.720202, 5.666279, 0.220202,
    0.6291, FALSE, 'sha256:paper_kr_kamyr_co_r1_011'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-012', 1763600102400, 'CALIBRATION_SWEEP',
    24.714016, 5.677483, 0.214016,
    0.6115, FALSE, 'sha256:paper_kr_kamyr_co_r1_012'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-013', 1763600102600, 'DYNAMIC_LOAD_STEP',
    24.633069, 5.688294, 0.133069,
    0.3802, FALSE, 'sha256:paper_kr_kamyr_co_r1_013'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-014', 1763600102800, 'HARMONIC_MITIGATION',
    24.505636, 5.697007, 0.005636,
    0.0161, FALSE, 'sha256:paper_kr_kamyr_co_r1_014'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-015', 1763600103000, 'REDUNDANT_VOTING',
    24.376235, 5.702245, -0.123765,
    0.3536, FALSE, 'sha256:paper_kr_kamyr_co_r1_015'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-016', 1763600103200, 'BOUNDARY_GUARD',
    24.290069, 5.703182, -0.209931,
    0.5998, FALSE, 'sha256:paper_kr_kamyr_co_r1_016'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-017', 1763600103400, 'STEADY_NOMINAL',
    24.277237, 5.699669, -0.222763,
    0.6365, FALSE, 'sha256:paper_kr_kamyr_co_r1_017'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-018', 1763600103600, 'CALIBRATION_SWEEP',
    24.342223, 5.692262, -0.157777,
    0.4508, FALSE, 'sha256:paper_kr_kamyr_co_r1_018'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-019', 1763600103800, 'DYNAMIC_LOAD_STEP',
    24.462325, 5.682129, -0.037675,
    0.1076, FALSE, 'sha256:paper_kr_kamyr_co_r1_019'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-020', 1763600104000, 'HARMONIC_MITIGATION',
    24.595588, 5.670871, 0.095588,
    0.2731, FALSE, 'sha256:paper_kr_kamyr_co_r1_020'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-021', 1763600104200, 'REDUNDANT_VOTING',
    24.695459, 5.660265, 0.195459,
    0.5585, FALSE, 'sha256:paper_kr_kamyr_co_r1_021'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-022', 1763600104400, 'BOUNDARY_GUARD',
    24.727051, 5.651985, 0.227051,
    0.6487, FALSE, 'sha256:paper_kr_kamyr_co_r1_022'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-023', 1763600104600, 'STEADY_NOMINAL',
    24.679327, 5.647339, 0.179327,
    0.5124, FALSE, 'sha256:paper_kr_kamyr_co_r1_023'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-024', 1763600104800, 'CALIBRATION_SWEEP',
    24.568959, 5.647059, 0.068959,
    0.197, FALSE, 'sha256:paper_kr_kamyr_co_r1_024'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-025', 1763600105000, 'DYNAMIC_LOAD_STEP',
    24.434502, 5.651191, -0.065498,
    0.1871, FALSE, 'sha256:paper_kr_kamyr_co_r1_025'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-026', 1763600105200, 'HARMONIC_MITIGATION',
    24.322925, 5.659082, -0.177075,
    0.5059, FALSE, 'sha256:paper_kr_kamyr_co_r1_026'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-027', 1763600105400, 'REDUNDANT_VOTING',
    24.273205, 5.669486, -0.226795,
    0.648, FALSE, 'sha256:paper_kr_kamyr_co_r1_027'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-028', 1763600105600, 'BOUNDARY_GUARD',
    24.302712, 5.68076, -0.197288,
    0.5637, FALSE, 'sha256:paper_kr_kamyr_co_r1_028'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-029', 1763600105800, 'STEADY_NOMINAL',
    24.401136, 5.691125, -0.098864,
    0.2825, FALSE, 'sha256:paper_kr_kamyr_co_r1_029'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-030', 1763600106000, 'CALIBRATION_SWEEP',
    24.534097, 5.698944, 0.034097,
    0.0974, FALSE, 'sha256:paper_kr_kamyr_co_r1_030'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-031', 1763600106200, 'DYNAMIC_LOAD_STEP',
    24.655147, 5.702983, 0.155147,
    0.4433, FALSE, 'sha256:paper_kr_kamyr_co_r1_031'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-032', 1763600106400, 'HARMONIC_MITIGATION',
    24.721999, 5.702604, 0.221999,
    0.6343, FALSE, 'sha256:paper_kr_kamyr_co_r1_032'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-033', 1763600106600, 'REDUNDANT_VOTING',
    24.711301, 5.697867, 0.211301,
    0.6037, FALSE, 'sha256:paper_kr_kamyr_co_r1_033'
);
INSERT INTO paper_kraft_dige_domain.tbl_kamyr_continuous_digest_r1 (
    station_code, captured_epoch_ms, operating_mode,
    vroom_h_factor_accum, blowline_kappa_number, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-ISOTHE-R1-034', 1763600106800, 'BOUNDARY_GUARD',
    24.626789, 5.68952, 0.126789,
    0.3623, FALSE, 'sha256:paper_kr_kamyr_co_r1_034'
);
