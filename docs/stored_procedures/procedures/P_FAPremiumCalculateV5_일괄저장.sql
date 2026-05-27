

CREATE PROC [dbo].[P_FAPremiumCalculateV5_일괄저장]
/*========================================================*/
-- 작성일	:	2016.09.05
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 계산하기(전체)
-- 변경이력	:	2013.11.21
--				커서 사용 안함
-- (K-TAMS)
-- SELECT * FROM OG_DEPT WHERE NM_DEPT LIKE '%역삼%'
-- SELECT * FROM OG_DEPT WHERE CD_DEPT = 'A301000'
-- EXEC USP_FAPremiumCalculateV5_Batch01 '201405','A300000','A301000','A301008',''	,'ADMIN'
-- EXEC USP_FAPremiumCalculateV5_Batch01 '201601','','','',''	,'ADMIN'
-- EXEC USP_FAPremiumCalculateV5_Batch01 '201601','A900000','','',''	,'ADMIN'

-- EXEC P_FAPremiumCalculateV5_일괄저장 '201609','205669','','ADMIN'

/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)
,@사원코드			AS	NVARCHAR(10)
,@등록사원코드			AS	NVARCHAR(10)			
AS
SET ANSI_WARNINGS OFF

DECLARE @FA_DEPTCD			AS	NVARCHAR(10)
,		@FA_DEPTCD_JISA		AS	NVARCHAR(10)
,		@MESSAGE			AS  NVARCHAR(200)
,		@ACCITEMCODE		AS  NVARCHAR(10)
,		@본부				AS	NVARCHAR(10)
,		@지사				AS	NVARCHAR(10)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 수수료항목 순서대로 계산
-- 0. 모집수수료(F0101)
-- 0. 유지수수료(F0102)
-- 0. 유지수수료(수작업)(F0103)
-- 0. 성과수수료(F0104)(건별)
-- 0. 선지급수수료(F0105)(건별)

		-- 0. (생보)성과수수료(F0201)	사용안함
		-- 0. (손보)성과수수료(F0202)	사용안함
		-- 0. (생손보)성과수수료(F0204)	사용안함

-- 0. 표준FP수수료(F0208)

-- 0. 일반/화재/일시납(F0301)
		-- 0. 자동차비례수수료(F0401)
		-- 0. 자동차성과수수료(F0402)
-- 0. 자동차수수료(F0403)

-- 0. 부활수수료(F2001)
-- 0. 부활수수료(수작업)(F2002)

-- 0. 환수수수료(F3001)
-- 0. 환수수수료(수작업)(F3002)
-- 0. 일반/화재/일시납 환수(F3005)

		-- 0. (생보)성과 환수수수료(F3003)	사용안함
		-- 0. (손보)성과 환수수수료(F3004)	사용안함
		-- 0. (생손보)성과 환수(F3007)	사용안함

		-- 0. 자동차 비례환수(F3013)
		-- 0. 자동차 성과환수(F3014)

-- 0. 표준FP수수료 환수(F3015)
-- 0. 자동차수수료 환수(F3016)

-- 0. 신인 정착지원 수수료(F4001)
-- 0. 도입수수료(F4002)
/**********************************************************************************************************************/


	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE(nolock)
				WHERE	ACCYYMM = @업적년월
				AND		CD_BRANCH = @점포코드
				AND		YN_CLOSE = 'T'
				AND		YN_DISPLAY = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 정산할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END


	/**********************************************************************************************************************/
	--회사 전체 규정에 의거 수수료 정산
	/**********************************************************************************************************************/
	BEGIN
		
		--회사전체 규정
		/*-------------------------------------------------------------------------*/
		SET @FA_DEPTCD = '0000000001';
		/*-------------------------------------------------------------------------*/

		--지사별 등록 규정체크 없으면 상위소속 규정 적용
		/*-------------------------------------------------------------------------*/
		SELECT	@본부	=	본부, 
				@지사	=	지사
		FROM	F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB 
		WHERE	@업적년월 BETWEEN LEFT(BB.시작일,6) AND LEFT(BB.종료일,6)
		AND		ISNULL(팀,'') = ''
		
		--소속지점규정
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
					WHERE	CD_DEPT = @점포코드
					)
			SET @FA_DEPTCD_JISA = @점포코드;
		ELSE
			--소속지사규정
			IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @지사
						)
				SET @FA_DEPTCD_JISA = @지사;
			ELSE
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
							WHERE	CD_DEPT = @본부
							)
					SET @FA_DEPTCD_JISA = @본부;
				ELSE
					SET @FA_DEPTCD_JISA = '0000000001';
		/*-------------------------------------------------------------------------*/

			
		--2016.09.26
		--수수료 계산 순서 추가
		DECLARE BB CURSOR FOR

		SELECT ACCITEMCODE FROM FAV5_ACCOUNT_ITEM_ORDER WHERE EFFDATE = '99991231' ORDER BY RUNORDER

		OPEN BB;
	   
		FETCH NEXT FROM BB INTO  @ACCITEMCODE

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			

			

			--F0101 모집 수수료	
			IF @ACCITEMCODE = 'F0101'
			BEGIN
					
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
							WHERE	CD_DEPT = @FA_DEPTCD
							AND		ACCITEMCODE = @ACCITEMCODE
							AND		APPLY_YN = 'T'
							)
					EXEC P_FAPremiumCalculateV5_F0101_모집수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0102 유지 수수료
			IF @ACCITEMCODE = 'F0102'
			BEGIN
				
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
							WHERE	CD_DEPT = @FA_DEPTCD
							AND		ACCITEMCODE = 'F0102'
							AND		APPLY_YN = 'T'
							)
					EXEC P_FAPremiumCalculateV5_F0102_유지수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0103 유지 수수료(수작업)
			IF @ACCITEMCODE = 'F0103'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F0103'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0103_유지수수료수작업_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0104 성과 수수료(건별) *
			IF @ACCITEMCODE = 'F0104'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F0104'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0104_성과수수료건별_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0105 선지급 수수료(건별)
			IF @ACCITEMCODE = 'F0105'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F0105'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0105_선지급수수료건별_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0208 표준FP수수료
			IF @ACCITEMCODE = 'F0208'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F0208'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0208_표준FP수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0301 일반/화재/일시납 수수료
			IF @ACCITEMCODE = 'F0301'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F0301'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0301_일반화재일시납수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0403 자동차수수료
			IF @ACCITEMCODE = 'F0403'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F0403'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F0403_자동차수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F3001 환수 수수료
			-- 기 데이터가 있어야 가져올 수 있어서 검증을 위해서는 전데이터 필요 >> UFN_GET_VALUE_F01_PREMIUM_SUM_V5
			IF @ACCITEMCODE = 'F3001'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F3001'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F3001_환수수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F3002 환수 수수료(수작업)
			IF @ACCITEMCODE = 'F3002'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F3002'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F3002_환수수수료수작업_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END


			--F3005 일반/화재/일시납 환수
			IF @ACCITEMCODE = 'F3005'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F3005'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F3005_일반화재일시납환수_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F3015 표준FP수수료 환수
			IF @ACCITEMCODE = 'F3015'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F3015'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F3015_표준FP수수료환수_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F3016 자동차수수료 환수
			IF @ACCITEMCODE = 'F3016'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F3016'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F3016_자동차수수료환수_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END


			--F2001 부활 수수료
			IF @ACCITEMCODE = 'F2001'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F2001'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F2001_부활수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F2002 부활 수수료(수작업)
			IF @ACCITEMCODE = 'F2002'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD
						AND		ACCITEMCODE = 'F2002'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F2002_부활수수료수작업_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F4001 신인 정착지원 수수료
			IF @ACCITEMCODE = 'F4001'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F4001'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F4001_신인정착지원수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F4002 도입 수수료
			IF @ACCITEMCODE = 'F4002'
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F4002'
						AND		APPLY_YN = 'T'
						)
				EXEC P_FAPremiumCalculateV5_F4002_도입수수료_저장 @업적년월, @점포코드, @사원코드, @등록사원코드
			END

			--F0209 팀장OV 수수료(2016.09.06 추가)
			--※팀장OV는 사원별로 집계하지 않는다.(이유:팀전체 정산성적을 구해야 함으로)
			-- 팀장OV 생손보/생보/손보 구분 2016.10.20 이승열차장
			-- 구분값 에서 수수료항목으로 변경요청 2016.10.21 오정석팀장

			IF @ACCITEMCODE = 'F0205'		--생손보 팀장 OVER RIDE
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F0205'
						AND		APPLY_YN = 'T'
						)

				EXEC P_FAPremiumCalculateV5_F0205_생손보팀장OV수수료_저장 @업적년월, @점포코드, @등록사원코드
			END

			IF @ACCITEMCODE = 'F0206'		--생보 팀장 OVER RIDE
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F0206'
						AND		APPLY_YN = 'T'
						)

				EXEC P_FAPremiumCalculateV5_F0206_생보팀장OV수수료_저장 @업적년월, @점포코드, @등록사원코드
			END

			IF @ACCITEMCODE = 'F0207'		--손보 팀장 OVER RIDE
			BEGIN
				
				IF EXISTS	(
						SELECT	1
						FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
						WHERE	CD_DEPT = @FA_DEPTCD_JISA
						AND		ACCITEMCODE = 'F0207'
						AND		APPLY_YN = 'T'
						)

				EXEC P_FAPremiumCalculateV5_F0207_손보팀장OV수수료_저장 @업적년월, @점포코드, @등록사원코드
			END

			FETCH NEXT FROM BB INTO @ACCITEMCODE


		END

		CLOSE BB;
		DEALLOCATE BB; 

	END

	/********************************************************************************/
	--총액 등록
	EXEC P_FAPremiumCalculateV5_M2_총액_저장 @업적년월, @점포코드, @사원코드, @등록사원코드

END

/********************************************************************************/
--KTAMS 
/********************************************************************************/
		--F0401 자동차보험 비례수수료
--2015.03.07
		--IF EXISTS	(
		--			SELECT	1
		--			FROM	FAV5_ACCOUNT_ITEM_DEFINE
		--			WHERE	CD_DEPT = @FA_DEPTCD
		--			AND		ACCITEMCODE = 'F0401'
		--			AND		APPLY_YN = 'T'
		--			)
		--	EXEC USP_FAPremiumCalculateV5_Save01_F0401 @업적년월, @@본부코드, @지사코드, @지점코드, @사원코드, @등록사원코드

		--F0402 자동차보험 성과수수료
--2015.03.07
		--IF EXISTS	(
		--			SELECT	1
		--			FROM	FAV5_ACCOUNT_ITEM_DEFINE
		--			WHERE	CD_DEPT = @FA_DEPTCD
		--			AND		ACCITEMCODE = 'F0402'
		--			AND		APPLY_YN = 'T'
		--			)
		--	EXEC USP_FAPremiumCalculateV5_Save01_F0402 @업적년월, @@본부코드, @지사코드, @지점코드, @사원코드, @등록사원코드


		--F3013 자동차 비례환수
--2015.03.07
		--IF EXISTS	(
		--			SELECT	1
		--			FROM	FAV5_ACCOUNT_ITEM_DEFINE
		--			WHERE	CD_DEPT = @FA_DEPTCD
		--			AND		ACCITEMCODE = 'F3013'
		--			AND		APPLY_YN = 'T'
		--			)
		--	EXEC P_FAPremiumCalculateV5_F3013_저장 @업적년월, @본부코드, @지사코드, @지점코드, @사원코드, @등록사원코드

		--F3014 자동차 성과환수
--2015.03.07
		--IF EXISTS	(
		--			SELECT	1
		--			FROM	FAV5_ACCOUNT_ITEM_DEFINE
		--			WHERE	CD_DEPT = @FA_DEPTCD
		--			AND		ACCITEMCODE = 'F3014'
		--			AND		APPLY_YN = 'T'
		--			)
		--	EXEC P_FAPremiumCalculateV5_F3014_저장 @업적년월, @본부코드, @지사코드, @지점코드, @사원코드, @등록사원코드

