-- [Fennoscandian Pulp & Paper Mill Automation & Web-Handling Drive Systems]
-- Architecture Paradigm: COUPLED_WEB_TENSION_CASCADE
-- Standard: TAPPI-T236-ISO-536-PAPTAC-QCS-2026 | Revision 02

BEGIN TRANSACTION;

CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_domain;
CREATE SCHEMA IF NOT EXISTS paper_kraft_dige_rollup;

-- Entity 1: FormingBoardWaterLine (COUPLED_WEB_TENSION_CASCADE)
CREATE TABLE IF NOT EXISTS paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    entry_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    station_code VARCHAR(56) NOT NULL,
    captured_epoch_ms BIGINT NOT NULL,
    operating_mode VARCHAR(40) NOT NULL DEFAULT 'STEADY_NOMINAL',
    first_pass_retention_pct DOUBLE PRECISION NOT NULL,
    freeness_csf_ml DOUBLE PRECISION NOT NULL,
    estimator_residual DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    normalized_z_score DOUBLE PRECISION NOT NULL DEFAULT 0.0,
    trip_breaker_engaged BOOLEAN NOT NULL DEFAULT FALSE,
    audit_digest_sha256 VARCHAR(96) NOT NULL,
    attributes_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_fourdrinier_vacuum_foil_r2_ts CHECK (captured_epoch_ms > 0),
    CONSTRAINT ck_fourdrinier_vacuum_foil_r2_z CHECK (normalized_z_score >= 0.0)
);

CREATE INDEX IF NOT EXISTS ix_fourdrinier_vacuum_foil_r2_station_ts
    ON paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2
    (station_code, captured_epoch_ms DESC);

CREATE INDEX IF NOT EXISTS ix_fourdrinier_vacuum_foil_r2_breaker
    ON paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2
    (operating_mode, trip_breaker_engaged)
    WHERE trip_breaker_engaged = TRUE;

CREATE OR REPLACE VIEW
    paper_kraft_dige_rollup.vw_fourdrinier_vacuum_foil_r2_kpi AS
SELECT
    station_code,
    operating_mode,
    COUNT(*) AS total_frames,
    AVG(first_pass_retention_pct) AS avg_first_pass_retention_pct,
    STDDEV_POP(first_pass_retention_pct) AS sd_first_pass_retention_pct,
    AVG(freeness_csf_ml) AS avg_freeness_csf_ml,
    MAX(normalized_z_score) AS peak_z_score,
    SUM(CASE WHEN trip_breaker_engaged THEN 1 ELSE 0 END) AS breaker_trips
FROM paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2
GROUP BY station_code, operating_mode;

CREATE OR REPLACE FUNCTION
    paper_kraft_dige_domain.fn_guard_fourdrinier_vacuum_foil_r2()
RETURNS TRIGGER AS $$
DECLARE
    v_rel_err DOUBLE PRECISION;
BEGIN
    v_rel_err := ABS(NEW.first_pass_retention_pct - (82.4)) / GREATEST(ABS(82.4), 1e-6);
    IF v_rel_err > 81.000000 THEN
        NEW.trip_breaker_engaged := TRUE;
        NEW.operating_mode := 'PROTECTIVE_TRIP_ACTIVE';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS tg_fourdrinier_vacuum_foil_r2
    ON paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2;
CREATE TRIGGER tg_fourdrinier_vacuum_foil_r2
    BEFORE INSERT OR UPDATE
    ON paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2
    FOR EACH ROW
    EXECUTE FUNCTION
        paper_kraft_dige_domain.fn_guard_fourdrinier_vacuum_foil_r2();

INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-001', 1763600200200, 'HARMONIC_MITIGATION',
    82.550784, 14.426132, 0.150784,
    0.3351, FALSE, 'sha256:paper_kr_fourdrin_r2_001'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-002', 1763600200400, 'REDUNDANT_VOTING',
    82.382926, 14.410024, -0.017074,
    0.0379, FALSE, 'sha256:paper_kr_fourdrin_r2_002'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-003', 1763600200600, 'BOUNDARY_GUARD',
    82.221032, 14.386017, -0.178968,
    0.3977, FALSE, 'sha256:paper_kr_fourdrin_r2_003'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-004', 1763600200800, 'STEADY_NOMINAL',
    82.121656, 14.357903, -0.278344,
    0.6185, FALSE, 'sha256:paper_kr_fourdrin_r2_004'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-005', 1763600201000, 'CALIBRATION_SWEEP',
    82.119515, 14.330121, -0.280485,
    0.6233, FALSE, 'sha256:paper_kr_fourdrin_r2_005'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-006', 1763600201200, 'DYNAMIC_LOAD_STEP',
    82.215355, 14.307055, -0.184645,
    0.4103, FALSE, 'sha256:paper_kr_fourdrin_r2_006'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-007', 1763600201400, 'HARMONIC_MITIGATION',
    82.375696, 14.292348, -0.024304,
    0.054, FALSE, 'sha256:paper_kr_fourdrin_r2_007'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-008', 1763600201600, 'REDUNDANT_VOTING',
    82.544528, 14.288322, 0.144528,
    0.3212, FALSE, 'sha256:paper_kr_fourdrin_r2_008'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-009', 1763600201800, 'BOUNDARY_GUARD',
    82.662872, 14.295613, 0.262872,
    0.5842, FALSE, 'sha256:paper_kr_fourdrin_r2_009'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-010', 1763600202000, 'STEADY_NOMINAL',
    82.689387, 14.313068, 0.289387,
    0.6431, FALSE, 'sha256:paper_kr_fourdrin_r2_010'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-011', 1763600202200, 'CALIBRATION_SWEEP',
    82.614811, 14.337933, 0.214811,
    0.4774, FALSE, 'sha256:paper_kr_fourdrin_r2_011'
);
INSERT INTO paper_kraft_dige_domain.tbl_fourdrinier_vacuum_foil_r2 (
    station_code, captured_epoch_ms, operating_mode,
    first_pass_retention_pct, freeness_csf_ml, estimator_residual,
    normalized_z_score, trip_breaker_engaged, audit_digest_sha256
) VALUES (
    'STN-FORMIN-R2-012', 1763600202400, 'DYNAMIC_LOAD_STEP',
    82.465195, 14.366282, 0.065195,
    0.1449, FALSE, 'sha256:paper_kr_fourdrin_r2_012'
);
