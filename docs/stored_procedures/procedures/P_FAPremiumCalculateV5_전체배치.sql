

CREATE PROC [dbo].[P_FAPremiumCalculateV5_전체배치]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V4/V5 - 배치 (전체)

-- EXEC P_FAPremiumCalculateV5_전체배치 '201611', '', ''
/*========================================================*/
 @업적년월			AS	NVARCHAR(6) =''
,@DT_SCHEDULE		AS	NVARCHAR(8) =''
,@작업자			AS  NVARCHAR(6) =''
	
AS
SET ANSI_WARNINGS OFF



BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


	--XXX 지급타입 백업
	--XXX 2013.09.26 주석처리
	--XXX EXEC USP_FAV4_CONTRACT_PAYTYPE_BACKUP_Batch01 'ADMIN'

	--통합FP수수료정산 신규지사 지점 자동생성 자료
	BEGIN
		IF @업적년월  = ''
			BEGIN
				SET @업적년월 = CONVERT(NVARCHAR(6), DATEADD(mm, -1, GETDATE()), 112); -- select CONVERT(NVARCHAR(6), DATEADD(mm, -1, GETDATE()), 112)
			END

		IF @작업자 = ''
		BEGIN
			SET @작업자 = 'BATCH';
		END
		
		SET @DT_SCHEDULE = CONVERT(NVARCHAR(8), GETDATE(), 112);
	

		--수수료 종류, 기타설정 등
		EXEC P_FAPremiumConfigurationV5_신규지사지점_수수료자동생성 @업적년월, @DT_SCHEDULE, @작업자;


	END

	--통합FP수수료정산V5, V4 배치작업
	BEGIN
		SET @DT_SCHEDULE = CONVERT(NVARCHAR(8), GETDATE(), 112);		-- select CONVERT(NVARCHAR(8), GETDATE(), 112)
		
		--XXX V5 정산자료생성
		--XXX 2014.05.22 자동생성 안함
		--XXX EXEC USP_FAPremiumLongShortInsDataV5_Batch00 @DT_SCHEDULE, 'BATCH';
	

		--V5 수수료정산
		EXEC P_FAPremiumCalculateV5_배치_0_자동정산 @DT_SCHEDULE, @작업자;

	
		--V5 수수료정산 마감 (지급기준 환경설정(본사) - 배치작업 에 등록시에만 작동)
		EXEC P_FAPremiumCalculateV5_배치_1_자동정산마감 @DT_SCHEDULE, @작업자;

	
		--XXX V4 정산자료생성 (V5 정산자료 를 사용함)
		--XXX EXEC USP_FAPremiumLongShortInsDataV4_Batch00 @DT_SCHEDULE, 'BATCH';
		

		--V4 수수료산출
		EXEC P_FAPremiumCalculateV4_배치 @DT_SCHEDULE, @작업자;


		--V4 유지마감
		EXEC P_FAPremiumCalculateV5_V4유지마감 @업적년월, '0000000001', 'T', @작업자


		--V5 총액 재계산
		EXEC P_FAPremiumCalculateV5_M2_총액_저장 @업적년월, '0000000001', '', @작업자

	END	
		

END

