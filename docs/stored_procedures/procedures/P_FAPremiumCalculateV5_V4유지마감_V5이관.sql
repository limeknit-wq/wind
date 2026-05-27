

CREATE PROC [dbo].[P_FAPremiumCalculateV5_V4유지마감_V5이관]
/*========================================================*/
-- 작성일	:	2016.10.25
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 정산 V5 - 선택한 지점의 V4정산 유지수수료 결과를 V5엑셀 업로드 테이블로 이관
-- 변경이력	:	2015.12.22
--				2015.02.01 이전 계약만
--				'0000000350','0000002143','0000000351','0000000513','0000003077' 예외처리
-- (KTAMS)EXEC USP_FAPremiumCalculateV5_Save04 '201310','','',''	,'ADMIN'

/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
--,@CD_REGION		AS	NVARCHAR(10)
--,@CD_DIVISION		AS	NVARCHAR(10)
,@점포코드			AS	NVARCHAR(10)

,@작업자			AS	NVARCHAR(10)			
AS

DECLARE @FA_DEPTCD			AS	NVARCHAR(10)
,		@MESSAGE			AS  NVARCHAR(200)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 통합FP수수료정산 V5 정산결과를 V5에 적용
-- 1. 원본 관련 테이블
--		FAV4_PREMIUM_EACHDATA_RESULT(건별정산결과)
--
-- 2. 대상 관련 테이블
--		FAV5_PREMIUM_PAYDATA_USERWORK(사용자자료)
--
-- 3. 유지수수료(수작업)만 재정산 후 총액 재등록
--
-- 3. V5 마감처리는 하지 않는다.
/**********************************************************************************************************************/

	--마감 여부 체크
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_ACCOUNT_CLOSE(nolock)
				WHERE	ACCYYMM = @업적년월
				AND		YN_CLOSE = 'T'
				AND		CD_BRANCH = @점포코드
				--AND		YN_DISPLAY = 'F'
				)
		BEGIN
			SET @MESSAGE = '이미 마감되었거나 정산 기능이 활성화되지 않아 정산할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END

	IF @점포코드 = '' OR @점포코드 = '%'
		BEGIN
			SET @MESSAGE = '지점 정보가 없어 정산할 수 없습니다.';
			RAISERROR(@MESSAGE, 16, -1);
			RETURN;
		END
	
	/*-------------------------------------------------------------------------*/
	SET @FA_DEPTCD = '0000000001';		-- 'A000001'
	/*-------------------------------------------------------------------------*/

	BEGIN
		--F0103 유지 수수료(수작업) 정산하는 경우
		--유지수수료(수작업), 환수수수료(수작업) 자료 정산 사용여부 설정 체크
		IF EXISTS	(
					SELECT	1
					FROM	FAV5_ACCOUNT_ITEM_DEFINE(nolock)
					WHERE	CD_DEPT = @FA_DEPTCD
					--AND		ACCITEMCODE = 'F0103'
					--2015.12.22
					AND		ACCITEMCODE IN ('F0103','F3002')
					AND		APPLY_YN = 'T'
					)
		BEGIN
			/**********************************************************************************************************************/
			--FAV5_PREMIUM_PAYDATA_USERWORK(사용자자료 유지)
			/**********************************************************************************************************************/
			--기 등록건 삭제
			DELETE	RD
			FROM	FAV5_PREMIUM_PAYDATA_USERWORK		RD	WITH(NOLOCK)	
					--LEFT OUTER JOIN OG_DEPT				BR	WITH(NOLOCK)	ON	RD.CD_BRANCH = BR.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
					--※선택한 조직으로 조회
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			
			WHERE	RD.ACCYYMM = @업적년월
			
			--AND		CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE RD.CD_BRANCH END
			--	=	CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE @점포코드 END

			--AND		RD.PAY_GB = 'C02'		--유지
			--2015.11.24
			AND		RD.PAY_GB IN ('C02','C08')	--유지, 환수

			--AND		CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE RG.CD_DEPT END
			--	=	CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END
			--
			--AND		CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE DV.CD_DEPT END
			--	=	CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END
			;
		
			--등록
			INSERT INTO FAV5_PREMIUM_PAYDATA_USERWORK
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	ISRCORPCD
			,	CONTACTNO
			,	PAIDTIMES
			,	PAY_GB
			,	NM_KORNAME
			,	DT_CONTRACT
			,	PAY_METHOD
			,	INSUR_NAME
			,	BOJONG_CODE
			,	MON_PREMIUM
			,	ADT_PREMIUM
			,	SELF_CHARGE
			,	YN_TARGET

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
			SELECT	ACCYYMM
			,		CD_BRANCH
			,		NO_EMP
			,		ISRCORPCD
			,		CONTACTNO
			,		PAIDTIMES
			,		CASE WHEN RD.ACCITEMCODE IN ('F0102','F0103')
					THEN 'C02'			--유지
					ELSE 'C08'			--환수
					END
			,		NM_KORNAME
			,		DT_CONTRACT
			,		PAY_METHOD
			,		INSUR_AND_CAR
			,		BOJONG_CODE
			,		MON_PREMIUM
			,		ADT_PREMIUM
			,		PAY_CHARGE
			,		CASE WHEN RD.ACCITEMCODE IN ('F0102','F0103')
					THEN YN_TARGET
					ELSE 'F'			--환수
					END

			,		@작업자
			,		GETDATE()
			,		@작업자
			,		GETDATE()
			
			FROM	FAV4_PREMIUM_EACHDATA_RESULT		RD	WITH(NOLOCK)	--V4 유지수수료를 V5로
					--LEFT OUTER JOIN OG_DEPT				BR	WITH(NOLOCK)	ON	RD.CD_BRANCH = BR.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
					--※선택한 조직으로 조회
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			
			WHERE	RD.ACCYYMM = @업적년월
			--2015.12.22
			AND		RD.DT_CONTRACT <	'20150201'

			--AND		CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE RD.CD_BRANCH END
			--	=	CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE @점포코드 END
			--2015.04.14		이승열 과장
			--AND		RD.ACCITEMCODE IN ('F0102','F0103')		--유지수수료, 유지수수료(수작업)
			AND		RD.ACCITEMCODE IN ('F0102','F0103','F3001','F3002')		--유지수수료, 유지수수료(수작업), 환수수수료, 환수수수료(수작업)		--,'F0103','F3002' (수작업 제외)

			--AND		CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE RG.CD_DEPT END
			--	=	CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END
			
			--AND		CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE DV.CD_DEPT END
			--	=	CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END
			AND		RD.CD_BRANCH NOT IN ('0000000350','0000002143','0000000351','0000000513','0000003077')
			;

			--등록
			INSERT INTO FAV5_PREMIUM_PAYDATA_USERWORK
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	ISRCORPCD
			,	CONTACTNO
			,	PAIDTIMES
			,	PAY_GB
			,	NM_KORNAME
			,	DT_CONTRACT
			,	PAY_METHOD
			,	INSUR_NAME
			,	BOJONG_CODE
			,	MON_PREMIUM
			,	ADT_PREMIUM
			,	SELF_CHARGE
			,	YN_TARGET

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
			SELECT	ACCYYMM
			,		CD_BRANCH
			,		NO_EMP
			,		ISRCORPCD
			,		CONTACTNO
			,		PAIDTIMES
			,		CASE WHEN RD.ACCITEMCODE IN ('F0102','F0103')
					THEN 'C02'			--유지
					ELSE 'C08'			--환수
					END
			,		NM_KORNAME
			,		DT_CONTRACT
			,		PAY_METHOD
			,		INSUR_AND_CAR
			,		BOJONG_CODE
			,		MON_PREMIUM
			,		ADT_PREMIUM
			,		PAY_CHARGE
			,		CASE WHEN RD.ACCITEMCODE IN ('F0102','F0103')
					THEN YN_TARGET
					ELSE 'F'			--환수
					END

			,		@작업자
			,		GETDATE()
			,		@작업자
			,		GETDATE()
			
			FROM	FAV4_PREMIUM_EACHDATA_RESULT		RD	WITH(NOLOCK)	--V4 유지수수료를 V5로
					--LEFT OUTER JOIN OG_DEPT				BR	WITH(NOLOCK)	ON	RD.CD_BRANCH = BR.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
					--LEFT OUTER JOIN OG_DEPT				RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
					--※선택한 조직으로 조회
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			
			WHERE	RD.ACCYYMM = @업적년월
			--2015.12.22
			AND		RD.DT_CONTRACT <	'20170101'		-- 이승렬 차장 2017.02.16 오메가지점

			--AND		CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE RD.CD_BRANCH END
			--	=	CASE WHEN @점포코드 = '' OR @점포코드 = '%' THEN '1' ELSE @점포코드 END
			--2015.04.14		이승열 과장
			--AND		RD.ACCITEMCODE IN ('F0102','F0103')		--유지수수료, 유지수수료(수작업)
			AND		RD.ACCITEMCODE IN ('F0102','F0103','F3001','F3002')
			AND		RD.CD_BRANCH IN ('0000000350','0000002143','0000000351','0000000513','0000003077')

			/**********************************************************************************************************************/
			--FAV5_PREMIUM_EACHDATA_RESULT(건별정산결과)
			/**********************************************************************************************************************/
			--F0103 유지 수수료(수작업)
			EXEC P_FAPremiumCalculateV5_F0103_유지수수료수작업_저장 @업적년월, @점포코드, '', @작업자

			--F3002 환수 수수료(수작업)
			--건만 넘기고 계산은 하지 않음
			--EXEC USP_FAPremiumCalculateV5_Save01_F3002 @업적년월, @CD_REGION, @CD_DIVISION, @점포코드, '', @작업자
			/********************************************************************************/
			--총액 등록
			EXEC P_FAPremiumCalculateV5_M2_총액_저장 @업적년월, @점포코드, '', @작업자
		END
	END

	/**********************************************************************************************************************/
	--V5 마감테이블 업데이트
	/**********************************************************************************************************************/
	--BEGIN
	--	IF EXISTS	(
	--				SELECT	1
	--				FROM	FAV5_ACCOUNT_CLOSE
	--				WHERE	ACCYYMM = @업적년월
	--				AND		CD_BRANCH = @점포코드
	--				)
	--		UPDATE	FAV5_ACCOUNT_CLOSE
	--		SET		YN_CLOSE	= 'T'
			
	--		,		NO_MODIFY	= @작업자
	--		,		DT_MODIFY	= GETDATE()
	--		WHERE	ACCYYMM = @업적년월
	--		AND		CD_BRANCH = @점포코드
	--		;
	--	ELSE
	--		INSERT INTO FAV5_ACCOUNT_CLOSE
	--				(	ACCYYMM
	--				,	CD_BRANCH
	--				,	YN_DISPLAY
	--				,	YN_ROWDATA
	--				,	YN_CLOSE
					
	--				,	NO_REGIST
	--				,	DT_REGIST
	--				,	NO_MODIFY
	--				,	DT_MODIFY
	--				)
	--		VALUES	(	@업적년월
	--				,	@점포코드
	--				,	'F'
	--				,	'F'
	--				,	'T'
					
	--				,	@작업자
	--				,	GETDATE()
	--				,	@작업자
	--				,	GETDATE()
	--				)
	--		;
	--END
			
END

