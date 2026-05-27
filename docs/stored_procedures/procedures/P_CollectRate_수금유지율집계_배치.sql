

CREATE PROC [dbo].[P_CollectRate_수금유지율집계_배치]
/*========================================================*/
-- 작성일	:	2017.03.03
-- 작성자	:	BSPARK
-- 설명		:	수금율/유지율 배치

-- EXEC P_CollectRate_수금유지율집계_배치 '','ADMIN'

----------------------------------------------------------------------------------------------------------------------------------------------
-- 1	시점별 조직 및 재적인 생성 후 수금 및 유지 데이터 생성	Transact-SQL 스크립트(T-SQL)	이동할 단계: [2] 보유계약 보종 업데이트 및 보유계약 계약관리자 백업	다음 단계로 이동
----------------------------------------------------------------------------------------------------------------------------------------------
/*========================================================*/
 @업적년월			AS	NVARCHAR(6) =''
,@작업자			AS  NVARCHAR(6) =''
AS
SET ANSI_WARNINGS OFF

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

	DECLARE @ACCYYMM	NVARCHAR(6)
		,	@CURDATE	NVARCHAR(8)
		,	@ACCDAY		NVARCHAR(2)
		,	@P1_ACCYYMM	NVARCHAR(6)
		,	@P2_ACCYYMM	NVARCHAR(6)
		,	@P3_ACCYYMM	NVARCHAR(6)
		,	@ISRCORPCD	NVARCHAR(10)
		;


--오늘날짜
SET @CURDATE = CONVERT(NVARCHAR(8), GETDATE(), 112);

--시점별 조직 생성
SET @P1_ACCYYMM = CONVERT(NVARCHAR(6), DATEADD(mm, -1, GETDATE()), 112);		--전월
SET @P2_ACCYYMM = CONVERT(NVARCHAR(6), GETDATE(), 112);							--당월

--시점별 재적인 등록
--EXEC USP_ENROLLMENT_MONTHLY_CLOSE_Batch01 @CURDATE,'ADMIN';


--월초의 전월 수금 데이터를 올리는 경우 있으므로 전월 수금데이터 생성 후 당월 데이터를 생성한다.
--당월이 9월인 경우 생성할 수금월은 8월이면 전월은 7월을 의미함

	--SET @ACCDAY = SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112), 7, 2);
	--IF @ACCDAY > '11'

	IF @CURDATE BETWEEN @P1_ACCYYMM + '12' AND @P2_ACCYYMM + '11'
	BEGIN

	    --전월
		exec P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR101', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR102', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR103', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR104', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR105', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR106', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR107', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR108', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR109', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR110', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR111', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR112', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR113', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR114', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR115', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR116', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR117', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR118', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR119', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR120', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR121', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR122', 'ADMIN';

	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR201', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR202', 'ADMIN';
		-- MG손보(ISR203) 는 예외
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR204', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR205', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR206', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR207', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR208', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR209', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR210', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR211', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR212', 'ADMIN';
	END
	ELSE
	BEGIN
	    --전월	
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR101', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR102', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR103', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR104', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR105', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR106', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR107', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR108', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR109', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR110', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR111', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR112', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR113', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR114', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR115', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR116', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR117', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR118', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR119', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR120', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR121', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR122', 'ADMIN';

	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR201', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR202', 'ADMIN';
	    --EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR203', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR204', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR205', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR206', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR207', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR208', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR209', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR210', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR211', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR212', 'ADMIN';

	    --당월
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR101', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR102', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR103', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR104', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR105', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR106', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR107', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR108', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR109', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR110', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR111', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR112', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR113', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR114', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR115', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR116', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR117', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR118', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR119', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR120', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR121', 'ADMIN';
		EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR122', 'ADMIN';

	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR201', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR202', 'ADMIN';
	    --EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR203', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR204', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR205', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR206', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR207', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR208', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR209', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR210', 'ADMIN';
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR211', 'ADMIN';
	    --2016.05.26
	    EXEC P_CollectRate_수금율사원별_집계 @P2_ACCYYMM, 'ISR212', 'ADMIN';
	END

	--12일부터 25일 이전은 생성하지 않는다.
	--MG손보 당월생성
	IF @CURDATE > @P2_ACCYYMM + '25' OR @CURDATE < @P2_ACCYYMM + '12'
	BEGIN
		--전월
	    EXEC P_CollectRate_수금율사원별_집계 @P1_ACCYYMM, 'ISR203', 'ADMIN';
	END

END


--유지율 등록
BEGIN
	SET @ACCDAY = SUBSTRING(CONVERT(NVARCHAR(8), GETDATE(), 112), 7, 2);
	IF @ACCDAY > '11'
		SET @ACCYYMM = CONVERT(NVARCHAR(6), GETDATE(), 112);
	ELSE
		SET @ACCYYMM = REPLACE(LEFT(CONVERT(NVARCHAR(20), DATEADD(mm, -1, GETDATE()), 121), 7), '-', '');
	
--2013.12.02	사용안함
--	EXEC USP_ContractContinueRatePerBranch_Batch01 @ACCYYMM, 'ADMIN';
--2013.12.02
--	EXEC USP_ContractContinueRatePerBranchV3_Batch01 @ACCYYMM, 'ADMIN';
--2015.06.22	원수사별 생성
	-- EXEC USP_ContractContinueRatePerBranchV3_Batch02 @ACCYYMM, '', 'ADMIN';
	-- 2017.02.10 변경..

	EXEC P_ContractContinueRatePerV3_보유계약유지율_조직별_집계 @ACCYYMM, 'ADMIN';


	-- 일일, 수금내역 : 최종월도, 입금일 반영
	exec P_SY_일일작업_계약에수금반영;

	--원수사별 개별 생성 시 원수사코드 입력 후 생성
	--EXEC USP_ContractContinueRatePerBranchV3_Batch02 @ACCYYMM, 'ISR101', 'ADMIN';
	--
--2016.09.27 보종별 유지율 생성
	-- EXEC USP_SpecialContractContinueRate_Batch01 @ACCYYMM, 'ADMIN';
	-- 2017.02.10 반영.
	--EXEC P_SpecialContractContinueRate_보유계약유지율_보종별_집계 @ACCYYMM, 'ADMIN';

END


