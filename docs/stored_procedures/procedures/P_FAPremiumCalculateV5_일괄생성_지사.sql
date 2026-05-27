

CREATE PROC [dbo].[P_FAPremiumCalculateV5_일괄생성_지사]
/*========================================================*/
-- 작성일	:	2016.11.08
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 - 계산하기
-- 변경이력	:	CHASU 추가
--				팀장OR는 2차에서 정산한다.(1차 정산결과를 참조하므로)
--				2013.11.21
--				커서 사용하지 않고 정산처리
-- SELECT * FROM OG_DEPT WHERE NM_DEPT LIKE '%서산%'
-- EXEC USP_FAPremiumCalculateV4_Save01 '201407','A304004','202018','1','ADMIN'
/*========================================================*/
 @업적년월		AS	NVARCHAR(6)
,@점포코드		AS	NVARCHAR(10)
,@사원코드		AS	NVARCHAR(10)

,@차수			AS	NVARCHAR(1)

,@작업자		AS	NVARCHAR(10)			
AS

DECLARE @FA_DEPTCD			AS	NVARCHAR(10)
,		@본부				AS	NVARCHAR(10)
,		@지사				AS	NVARCHAR(10)
,		@지점				AS	NVARCHAR(10)
,		@CUR_CD_DEPT		AS	NVARCHAR(10)
,		@CUR_ACCITEMCODE	AS	NVARCHAR(10)
,		@CUR_APPLY_YN		AS	NVARCHAR(1)

,		@MESSAGE			AS  NVARCHAR(200)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 수수료항목 순서대로 계산
-- 1. 모집수수료(F0101)
-- 2. 유지수수료(F0102)		<<<<<<<<<<<<<<<<<<<<<	계산
-- 4. 성과수수료(F0104)(건별)
-- 5. 선지급수수료(F0105)(건별)

-- 3. (생보)성과수수료(F0201)
-- 4. (손보)성과수수료(F0202)
-- 5. 분기환산우수 수수료(F0203)
-- 6. (생손보)성과수수료(F0204)
-- 6. 생손보팀장 OVER RIDE(F0205)
-- 6. 생보팀장 OVER RIDE(F0206)
-- 6. 손보팀장 OVER RIDE(F0207)

-- 7. 일반/화재보험수수료(F0301)
-- 8. 자동차비례수수료(F0401)
-- 8. 자동차성과수수료(F0402)

-- 9. 부활수수료(F2001)

-- 10. 환수수수료(F3001)		<<<<<<<<<<<<<<<<<<<<<	계산
-- 11. (생보)성과 환수(F3003)
-- 12. (손보)성과 환수(F3004)
-- 13. 일반/화재 환수(F3005)
-- 14. 추가 성과 환수(F3006)

--2013.11.01	신설
-- 15. (생손보)성과 환수(F3007)

--2013.11.13	신설
-- 16. (생손보)팀장 OVER RIDE 환수(F3010)
-- 16. (생보)팀장 OVER RIDE 환수(F3011)
-- 16. (손보)팀장 OVER RIDE 환수(F3012)

-- 16. 자동차비례환수(F3013)
-- 16. 자동차성과환수(F3014)

-- 17. 신인 정착지원 수수료(F4001)
-- 18. 도입수수료(F4002)

/**********************************************************************************************************************/

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE (NOLOCK)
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

	/*-------------------------------------------------------------------------*/
	SELECT	@본부		= BB.본부
	,		@지사		= BB.지사
	,		@지점		= BB.지점
	FROM	사원마스터				HU	WITH(NOLOCK)
			--LEFT OUTER JOIN OG_DEPT	BR	WITH(NOLOCK)	ON	HU.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT	DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN OG_DEPT	RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
			--※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON HU.점포코드 = BB.점포코드
	WHERE	사원코드 = @사원코드
	;

	IF @차수 = '1'
	BEGIN
		/**********************************************************************************************************************/
		--FP별 수수료종류가 존재하는 경우
		/**********************************************************************************************************************/
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_ACCOUNT_ITEM_DEFINE	A (NOLOCK)
							LEFT OUTER JOIN 사원마스터  B (NOLOCK) ON B.사원코드 = @사원코드 AND A.CD_DEPT = B.점포코드
					WHERE	B.사원코드 IS NOT NULL
					)
			BEGIN
				--통합FP정산 FP별 수수료종류
				
				----F0101 모집 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0101'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0101 @업적년월, @사원코드, @작업자;
				--END

				--F0102 유지 수수료
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE	A(NOLOCK)
									LEFT OUTER JOIN 사원마스터  B (NOLOCK) ON B.사원코드 = @사원코드 AND A.CD_DEPT = B.점포코드
							WHERE	A.ACCITEMCODE = 'F0102'
							AND		A.APPLY_YN = 'T'
							)
				BEGIN
					EXEC P_FAPremiumCalculateV4_F0102_유지수수료_저장 @업적년월, @사원코드, @작업자;
				END

				----F0103 유지 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0103'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0103 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0104 성과수수료(건별)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0104'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0104 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0105 선지급수수료(건별)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0105'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0105 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0201 (생보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0201'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0201 @업적년월, @사원코드, @작업자;
				--END
				--	
				----F0202 (손보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0202'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0202 @업적년월, @사원코드, @작업자;
				--END
				--	
				----F0203 (생보)분기환산우수 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0203'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0203 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0204 (생손보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0204'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0204 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0301 일반/화재보험 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0301'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0301 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0401 자동차보험 비례수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0401'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0401 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0402 자동차보험 성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F0402'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0402 @업적년월, @사원코드, @작업자;
				--END

				--F3001 환수 수수료
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE	A(NOLOCK)
									LEFT OUTER JOIN 사원마스터  B (NOLOCK) ON B.사원코드 = @사원코드 AND A.CD_DEPT = B.점포코드
							WHERE	A.ACCITEMCODE = 'F3001'
							AND		A.APPLY_YN = 'T'
							)
				BEGIN
					EXEC P_FAPremiumCalculateV4_F3001_환수수수료_저장 @업적년월, @사원코드, @작업자;
				END

				----F3002 환수 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3002 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3003 (생보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3003'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	BEGIN TRAN;
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3003 @업적년월, @사원코드, @작업자;
				--	COMMIT TRAN;
				--END
				--
				----F3004 (손보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3004'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3004 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3005 일반/화재 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3005'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3005 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3006 추가 성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3006'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3006 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3007 (생손보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3007'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3007 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3013 자동차 비례환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3013'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3013 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3014 자동차 성과환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F3014'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3014 @업적년월, @사원코드, @작업자;
				--END
--2014.11.27
--환수보다 먼저 계산하면 안됨
				--F2001 부활 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F2001'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F2001 @업적년월, @사원코드, @작업자;
				--END
				--
				----F2002 부활 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F2002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F2002 @업적년월, @사원코드, @작업자;
				--END
				--
				----F4001 신인 정착지원 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F4001'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F4001 @업적년월, @사원코드, @작업자;
				--END
				--
				----F4002 도입수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
				--			WHERE	NO_EMP = @사원코드
				--			AND		ACCITEMCODE = 'F4002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F4002 @업적년월, @사원코드, @작업자;
				--END

				/********************************************************************************/
				----총액 등록
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save02_M2 @업적년월, @점포코드, @사원코드, @작업자;
				--END
			END
		ELSE
			/**********************************************************************************************************************/
			--FP별 수수료종류가 없는 경우 지점, 지사, 지역별 체크
			/**********************************************************************************************************************/
			BEGIN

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
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(NOLOCK)
							WHERE	CD_DEPT = @점포코드
							)
					SET @FA_DEPTCD = @점포코드;
				ELSE
					--소속지사규정
					IF EXISTS	(
								SELECT	1
								FROM	FAV5_ACCOUNT_ITEM_DEFINE(NOLOCK)
								WHERE	CD_DEPT = @지사
								)
						SET @FA_DEPTCD = @지사;
					ELSE
						IF EXISTS	(
									SELECT	1
									FROM	FAV5_ACCOUNT_ITEM_DEFINE(NOLOCK)
									WHERE	CD_DEPT = @본부
									)
							SET @FA_DEPTCD = @본부;
						ELSE
							SET @FA_DEPTCD = '0000000001';

				/*-------------------------------------------------------------------------*/
					
				--통합FP정산 소속별 수수료종류

				----F0101 모집 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0101'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0101 @업적년월, @사원코드, @작업자;
				--END

				--F0102 유지 수수료
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(NOLOCK)
							WHERE	CD_DEPT = @FA_DEPTCD
							AND		ACCITEMCODE = 'F0102'
							AND		APPLY_YN = 'T'
							)
				BEGIN
					EXEC P_FAPremiumCalculateV4_F0102_유지수수료_저장 @업적년월, @사원코드, @작업자;
				END

				----F0103 유지 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0103'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0103 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0104 성과수수료(건별)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0104'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0104 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0105 선지급수수료(건별)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0105'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0105 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0201 (생보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0201'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0201 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0202 (손보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0202'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0202 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0203 (생보)분기환산우수 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0203'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0203 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0204 (생손보)성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0204'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0204 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0301 일반/화재보험 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0301'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0301 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0401 자동차보험 비례수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0401'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0401 @업적년월, @사원코드, @작업자;
				--END
				--
				----F0402 자동차보험 성과수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F0402'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F0402 @업적년월, @사원코드, @작업자;
				--END
				--
				----F2001 부활 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F2001'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F2001 @업적년월, @사원코드, @작업자;
				--END
				--
				----F2002 부활 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F2002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F2002 @업적년월, @사원코드, @작업자;
				--END

				--F3001 환수 수수료
				IF EXISTS	(
							SELECT	1
							FROM	FAV5_ACCOUNT_ITEM_DEFINE(NOLOCK)
							WHERE	CD_DEPT = @FA_DEPTCD
							AND		ACCITEMCODE = 'F3001'
							AND		APPLY_YN = 'T'
							)
				BEGIN
					EXEC P_FAPremiumCalculateV4_F3001_환수수수료_저장 @업적년월, @사원코드, @작업자;
				END

				----F3002 환수 수수료(수작업)
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3002 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3003 (생보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3003'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3003 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3004 (손보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3004'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3004 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3005 일반/화재 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3005'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3005 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3006 추가 성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3006'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3006 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3007 (생손보)성과 환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3007'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3007 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3013 자동차 비례환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3013'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3013 @업적년월, @사원코드, @작업자;
				--END
				--
				----F3014 자동차 성과환수
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F3014'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F3014 @업적년월, @사원코드, @작업자;
				--END
				--
				----F4001 신인 정착지원 수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F4001'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F4001 @업적년월, @사원코드, @작업자;
				--END
				--
				----F4002 도입수수료
				--IF EXISTS	(
				--			SELECT	1
				--			FROM	FAV4_ACCOUNT_ITEM_DEFINE
				--			WHERE	CD_DEPT = @FA_DEPTCD
				--			AND		ACCITEMCODE = 'F4002'
				--			AND		APPLY_YN = 'T'
				--			)
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save01_F4002 @업적년월, @사원코드, @작업자;
				--END
				--
				--/********************************************************************************/
				----총액 등록
				--BEGIN
				--	EXEC USP_FAPremiumCalculateV4_Save02_M2 @업적년월, @점포코드, @사원코드, @작업자;
				--END
			END
	END

	--ELSE IF @차수 = '2'
	--BEGIN
	--	/**********************************************************************************************************************/
	--	--FP별 수수료종류가 존재하는 경우
	--	/**********************************************************************************************************************/
	--	IF EXISTS	(
	--				SELECT	1
	--				FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--				WHERE	NO_EMP = @사원코드
	--				)
	--		BEGIN
	--			--통합FP정산 FP별 수수료종류
	--
	--			----F0205 (생손보)팀장 OVER RIDE
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F0205'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F0205 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			----F0206 (생보)팀장 OVER RIDE
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F0206'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F0206 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			----F0207 (손보)팀장 OVER RIDE
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F0207'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F0207 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			----F3010 (생손보)팀장 OVER RIDE 환수
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F3010'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F3010 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			----F3011 (생보)팀장 OVER RIDE 환수
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F3011'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F3011 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			----F3012 (손보)팀장 OVER RIDE 환수
	--			--IF EXISTS	(
	--			--			SELECT	1
	--			--			FROM	FAV4_ACCOUNT_ITEM_DEFINE_PERSON
	--			--			WHERE	NO_EMP = @사원코드
	--			--			AND		ACCITEMCODE = 'F3012'
	--			--			AND		APPLY_YN = 'T'
	--			--			)
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save01_F3012 @업적년월, @사원코드, @작업자;
	--			--END
	--			--
	--			--
	--			--/********************************************************************************/
	--			----총액 등록
	--			--BEGIN
	--			--	EXEC USP_FAPremiumCalculateV4_Save02_M2 @업적년월, @점포코드, @사원코드, @작업자
	--			--END
	--		END
	--	ELSE
	--		/**********************************************************************************************************************/
	--		--FP별 수수료종류가 없는 경우 지점, 지사, 지역별 체크
	--		/**********************************************************************************************************************/
	--		BEGIN
	--			--지사별 등록 규정체크 없으면 상위소속 규정 적용
	--			/*-------------------------------------------------------------------------*/
	--			--소속지점규정
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @CD_BRANCH
	--						)
	--				SET @FA_DEPTCD = @CD_BRANCH;
	--			ELSE
	--				--지속지사규정
	--				IF EXISTS	(
	--							SELECT	1
	--							FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--							WHERE	CD_DEPT = @CD_DIVISION
	--							)
	--					SET @FA_DEPTCD = @CD_DIVISION;
	--				ELSE
	--					IF EXISTS	(
	--								SELECT	1
	--								FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--								WHERE	CD_DEPT = @CD_REGION
	--								)
	--						SET @FA_DEPTCD = @CD_REGION;
	--					ELSE
	--						SET @FA_DEPTCD = 'A000001';
	--			/*-------------------------------------------------------------------------*/
	--				
	--			--통합FP정산 소속별 수수료종류
	--
	--			--F0205 팀장 OVER RIDE
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F0205'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F0205 @업적년월, @사원코드, @작업자;
	--			END
	--
	--			--F0206 (생보)팀장 OVER RIDE
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F0206'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F0206 @업적년월, @사원코드, @작업자;
	--			END
	--
	--			--F0207 (손보)팀장 OVER RIDE
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F0207'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F0207 @업적년월, @사원코드, @작업자;
	--			END
	--
	--			--F3010 (생손보)팀장 OVER RIDE 환수
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F3010'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F3010 @업적년월, @사원코드, @작업자;
	--			END
	--
	--			--F3011 (생보)팀장 OVER RIDE 환수
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F3011'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F3011 @업적년월, @사원코드, @작업자;
	--			END
	--
	--			--F3012 (손보)팀장 OVER RIDE 환수
	--			IF EXISTS	(
	--						SELECT	1
	--						FROM	FAV4_ACCOUNT_ITEM_DEFINE
	--						WHERE	CD_DEPT = @FA_DEPTCD
	--						AND		ACCITEMCODE = 'F3012'
	--						AND		APPLY_YN = 'T'
	--						)
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save01_F3012 @업적년월, @사원코드, @작업자;
	--			END
	--
	--
	--			/********************************************************************************/
	--			--총액 등록
	--			BEGIN
	--				EXEC USP_FAPremiumCalculateV4_Save02_M2 @업적년월, @점포코드, @사원코드, @작업자;
	--			END
	--		END
	--END

END

