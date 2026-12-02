-- [Fennoscandian Pulp & Paper Mill Automation & Web-Handling Drive Systems]
-- Architecture Paradigm: COUPLED_WEB_TENSION_CASCADE
-- Standard: TAPPI-T236-ISO-536-PAPTAC-QCS-2026 | Revision 03

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_domain;
CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_rollup;

-- Entity 1: ViscoelasticWebSpan (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    web_tension_n_per_m DOUBLE PRECISION NOT NULL,
    draw_strain_epsilon_pct DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_sectional_draw_tension_r3_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_sectional_draw_tension_r3_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_sectional_draw_tension_r3_station_ts
    ON paper_kraft_dige_domain.tbl_sectional_draw_tension_r3
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_sectional_draw_tension_r3_breaker
    ON paper_kraft_dige_domain.tbl_sectional_draw_tension_r3
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_sectional_draw_tension_r3_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(web_tension_n_per_m) AS avg_web_tension_n_per_m,
    STDDEV_POP(web_tension_n_per_m) AS sd_web_tension_n_per_m,
    AVG(draw_strain_epsilon_pct) AS avg_draw_strain_epsilon_pct,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_sectional_draw_tension_r3
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_sectional_draw_tension_r3()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.web_tension_n_per_m - (340.0)) / GREATEST(ABS(340.0), 1e-6);
    IF v_rel_err > 756.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_sectional_draw_tension_r3
    ON paper_kraft_dige_domain.tbl_sectional_draw_tension_r3;
CREATE TRIGGER tg_sectional_draw_tension_r3
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_sectional_draw_tension_r3
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_sectional_draw_tension_r3();

INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-001', 1763600300200, 'REDUNDANT_VOTING',
    338.791919, 53.244081, -1.208081,
    0.2876, FALSE, 'sha256:paper_kr_sectiona_r3_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-002', 1763600300400, 'BOUNDARY_GUARD',
    337.620598, 53.184627, -2.379402,
    0.5665, FALSE, 'sha256:paper_kr_sectiona_r3_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-003', 1763600300600, 'STEADY_NOMINAL',
    337.280471, 53.096025, -2.719529,
    0.6475, FALSE, 'sha256:paper_kr_sectiona_r3_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-004', 1763600300800, 'CALIBRATION_SWEEP',
    337.890353, 52.992262, -2.109647,
    0.5023, FALSE, 'sha256:paper_kr_sectiona_r3_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-005', 1763600301000, 'DYNAMIC_LOAD_STEP',
    339.237196, 52.889721, -0.762804,
    0.1816, FALSE, 'sha256:paper_kr_sectiona_r3_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-006', 1763600301200, 'HARMONIC_MITIGATION',
    340.850508, 52.804591, 0.850508,
    0.2025, FALSE, 'sha256:paper_kr_sectiona_r3_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-007', 1763600301400, 'REDUNDANT_VOTING',
    342.166713, 52.750311, 2.166713,
    0.5159, FALSE, 'sha256:paper_kr_sectiona_r3_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-008', 1763600301600, 'BOUNDARY_GUARD',
    342.726023, 52.735452, 2.726023,
    0.6491, FALSE, 'sha256:paper_kr_sectiona_r3_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-009', 1763600301800, 'STEADY_NOMINAL',
    342.333055, 52.762359, 2.333055,
    0.5555, FALSE, 'sha256:paper_kr_sectiona_r3_009'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-010', 1763600302000, 'CALIBRATION_SWEEP',
    341.125083, 52.826784, 1.125083,
    0.2679, FALSE, 'sha256:paper_kr_sectiona_r3_010'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-011', 1763600302200, 'DYNAMIC_LOAD_STEP',
    339.524088, 52.918557, -0.475912,
    0.1133, FALSE, 'sha256:paper_kr_sectiona_r3_011'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-012', 1763600302400, 'HARMONIC_MITIGATION',
    338.089342, 53.023187, -1.910658,
    0.4549, FALSE, 'sha256:paper_kr_sectiona_r3_012'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-013', 1763600302600, 'REDUNDANT_VOTING',
    337.322044, 53.124157, -2.677956,
    0.6376, FALSE, 'sha256:paper_kr_sectiona_r3_013'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-014', 1763600302800, 'BOUNDARY_GUARD',
    337.490233, 53.205525, -2.509767,
    0.5976, FALSE, 'sha256:paper_kr_sectiona_r3_014'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-015', 1763600303000, 'STEADY_NOMINAL',
    338.535156, 53.254445, -1.464844,
    0.3488, FALSE, 'sha256:paper_kr_sectiona_r3_015'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-016', 1763600303200, 'CALIBRATION_SWEEP',
    340.091791, 53.263194, 0.091791,
    0.0219, FALSE, 'sha256:paper_kr_sectiona_r3_016'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
    web_tension_n_per_m, draw_strain_epsilon_pct, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-VISCOE-R3-017', 1763600303400, 'DYNAMIC_LOAD_STEP',
    341.616361, 53.23039, 1.616361,
    0.3848, FALSE, 'sha256:paper_kr_sectiona_r3_017'
);
INSERT INTO paper_kraft_dige_domain.tbl_sectional_draw_tension_r3 (
    station_code, captured_epoch_ms, operating_mode,
