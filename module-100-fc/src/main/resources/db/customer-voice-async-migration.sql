-- ============================================================================
-- FC_고객_음성 — 분석 lazy async 전환 컬럼 추가 (2026-06-12, G)
--
-- 멱등성: COLUMNPROPERTY 가드. 베타 RDS 1회 적용 후 fresh install DDL 본체에도 반영 예정.
-- 운영 영향:
--   - 기존 행: 분석상태 = AI분석결과 채워졌으면 'R', 아니면 'I'
--   - 분석시작일시/분석실패사유는 NULL 시작
-- ============================================================================

SET NOCOUNT ON;

IF COLUMNPROPERTY(OBJECT_ID(N'FC_고객_음성'), N'분석상태', 'ColumnId') IS NULL
BEGIN
    ALTER TABLE FC_고객_음성 ADD 분석상태 NCHAR(1) NOT NULL CONSTRAINT df_FC_고객_음성_분석상태 DEFAULT N'I';
    PRINT '  added: 분석상태';
END;

IF COLUMNPROPERTY(OBJECT_ID(N'FC_고객_음성'), N'분석시작일시', 'ColumnId') IS NULL
BEGIN
    ALTER TABLE FC_고객_음성 ADD 분석시작일시 DATETIME2 NULL;
    PRINT '  added: 분석시작일시';
END;

IF COLUMNPROPERTY(OBJECT_ID(N'FC_고객_음성'), N'분석실패사유', 'ColumnId') IS NULL
BEGIN
    ALTER TABLE FC_고객_음성 ADD 분석실패사유 NVARCHAR(500) NULL;
    PRINT '  added: 분석실패사유';
END;
GO

-- 기존 행 백필 — AI분석결과 채워져있으면 READY, 아니면 IDLE
-- 별도 배치(GO)로 분리해야 ALTER 직후 신규 컬럼 참조 가능
UPDATE FC_고객_음성
SET 분석상태 = N'R'
WHERE 분석상태 = N'I' AND AI분석결과 IS NOT NULL AND LEN(AI분석결과) > 0;
GO

PRINT 'FC_고객_음성 async 컬럼 마이그레이션 완료';
