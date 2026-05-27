


CREATE PROC [dbo].[P_FPInComeCalcDataPgm_정산]
/*========================================================*/
-- 작성일	:	2016.09.30
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 정산대상 자료 지급타입 연결
-- 변경이력	:	
-- P_FPInComeCalcDataPgm_정산 '201711','0000000017','ISR000','ADMIN'

-- 참고사항	: 
      --1.사용화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
	  --2.본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)

	  --3.지급타입 및 K성적 설정
	     --CSLIFE(0000000008) : 환산보험료 * K율 = K성적
	     --코인스직영         : 초년도환산보험료 * K율 = K성적
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
,@보험사코드		AS	NVARCHAR(10)
,@갱신				AS  NVARCHAR(10)
,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE		AS  NVARCHAR(200)
,		@FA_DEPTCD		AS	NVARCHAR(10)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   --마감체크
	IF EXISTS( SELECT '1' 
			   FROM PAY_증권번호별_환산기초 A
					inner join F_ORG_TopDown(@점포코드) B on A.직상점포코드 = B.점포코드
			   WHERE A.업적년월 = @업적년월 
			   AND A.마감여부 = 'Y')
	begin
		Raiserror('해당 점포는 이미 마감되었습니다.',16, 1, '', '', '')
		return
	end

	--	09061007	150410002
   -- 임머시기 XXX
   if @NO_REGIST <> 'ADMIN'
   begin
		declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''
		
		select @n본부 = 본부
		, @n지사 = isnull(지사,'')
		from 점포마스터V (nolock)
		where 점포코드 = @점포코드
		

		select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		from 사원마스터_시점별V (nolock)
		where @업적년월 between 시작년월 and 종료년월
		and 사원코드 = @NO_REGIST

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end

	/***********************************************************************************
                         임시테이블 생성 (시작)
	 ***********************************************************************************/
	CREATE TABLE #보험사코드(
	 항목코드       VARCHAR(10)
	)

	DECLARE @본부코드 VARCHAR(10) = ''
	,		@지사코드 VARCHAR(10) = ''

	SELECT  @본부코드 = 본부 
	,		@지사코드 = 지사
	FROM 점포마스터V (nolock)
	WHERE 점포코드 = @점포코드
	/***********************************************************************************
							 임시테이블 생성 (끝)
	 ***********************************************************************************/

	DECLARE @항목코드 varchar(10) = ''

	IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'

			IF ( @갱신 = 'F' )
			BEGIN
				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(도래회차,'') <> ''

				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(원도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(원도래회차,'') <> ''
			END
		  END
	  ELSE IF @보험사코드 = 'ISR100'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L')
			AND YN_USE = 'T'
		  END
	  ELSE IF @보험사코드 = 'ISR200'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('N')
			AND YN_USE = 'T'

			IF ( @갱신 = 'F' )
			BEGIN
				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(도래회차,'') <> ''

				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(원도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(원도래회차,'') <> ''
			END
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드

			IF ( @갱신 = 'F' )
			BEGIN
				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(도래회차,'') <> ''

				UPDATE A
				SET A.정산대상여부 = 'N'
				FROM Pay_증권번호별_환산기초 A
				WHERE 업적년월 = @업적년월
				AND abs(convert(int,isnull(납입회차,0)) - convert(int,isnull(원도래회차,0)) ) > 2
				AND left(보험사코드,4) = 'ISR2'
				AND 상품종류 = '장기'
				AND isnull(원도래회차,'') <> ''
			END
		  END

	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드
	      
	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		--K율, K성적, 정산성적, 지급율 계산
		-- CS라이프
		IF ( @본부코드 = '0000000008' )
		BEGIN
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= PT.K_RATE * PD.환산보험료
			,		PD.정산성적		= CASE WHEN PD.계약상태 <> 'C15' THEN CASE WHEN PD.납입회차 = 1 THEN ROUND(PT.K_RATE * PD.환산보험료, -2) ELSE 0 END ELSE 0 END
			,		PD.지급수수료계 = PD.환산보험료 * CASE PD.납입회차 WHEN 1 THEN PT.RATE01
																					 WHEN 2 THEN PT.RATE02
																					 WHEN 3 THEN PT.RATE03
																					 WHEN 4 THEN PT.RATE04
																					 WHEN 5 THEN PT.RATE05
																					 WHEN 6 THEN PT.RATE06
																					 WHEN 7 THEN PT.RATE07
																					 WHEN 8 THEN PT.RATE08
																					 WHEN 9 THEN PT.RATE09
																					 WHEN 10 THEN PT.RATE10
																					 WHEN 11 THEN PT.RATE11
																					 WHEN 12 THEN PT.RATE12
																					 WHEN 13 THEN PT.RATE13
																					 WHEN 14 THEN PT.RATE14
																					 WHEN 15 THEN PT.RATE15
																					 WHEN 16 THEN PT.RATE16
																					 WHEN 17 THEN PT.RATE17
																					 WHEN 18 THEN PT.RATE18
																					 WHEN 19 THEN PT.RATE19
																					 WHEN 20 THEN PT.RATE20
																					 WHEN 21 THEN PT.RATE21
																					 WHEN 22 THEN PT.RATE22
																					 WHEN 23 THEN PT.RATE23
																					 WHEN 24 THEN PT.RATE24
																					 WHEN 25 THEN PT.RATE25
																					 WHEN 26 THEN PT.RATE26
																					 WHEN 27 THEN PT.RATE27
																					 WHEN 28 THEN PT.RATE28
																					 WHEN 29 THEN PT.RATE29
																					 WHEN 30 THEN PT.RATE30
																					 WHEN 31 THEN PT.RATE31
																					 WHEN 32 THEN PT.RATE32
																					 WHEN 33 THEN PT.RATE33
																					 WHEN 34 THEN PT.RATE34
																					 WHEN 35 THEN PT.RATE35
																					 WHEN 36 THEN PT.RATE36
																					 ELSE 0 END
			,		PD.지급율 = CASE PD.납입회차 WHEN 1 THEN PT.RATE01
						 						 WHEN 2 THEN PT.RATE02
						 						 WHEN 3 THEN PT.RATE03
						 						 WHEN 4 THEN PT.RATE04
						 						 WHEN 5 THEN PT.RATE05
						 						 WHEN 6 THEN PT.RATE06
						 						 WHEN 7 THEN PT.RATE07
						 						 WHEN 8 THEN PT.RATE08
						 						 WHEN 9 THEN PT.RATE09
						 						 WHEN 10 THEN PT.RATE10
						 						 WHEN 11 THEN PT.RATE11
						 						 WHEN 12 THEN PT.RATE12
						 						 WHEN 13 THEN PT.RATE13
						 						 WHEN 14 THEN PT.RATE14
						 						 WHEN 15 THEN PT.RATE15
						 						 WHEN 16 THEN PT.RATE16
						 						 WHEN 17 THEN PT.RATE17
						 						 WHEN 18 THEN PT.RATE18
						 						 WHEN 19 THEN PT.RATE19
						 						 WHEN 20 THEN PT.RATE20
						 						 WHEN 21 THEN PT.RATE21
						 						 WHEN 22 THEN PT.RATE22
						 						 WHEN 23 THEN PT.RATE23
						 						 WHEN 24 THEN PT.RATE24
						 						 WHEN 25 THEN PT.RATE25
						 						 WHEN 26 THEN PT.RATE26
						 						 WHEN 27 THEN PT.RATE27
						 						 WHEN 28 THEN PT.RATE28
						 						 WHEN 29 THEN PT.RATE29
						 						 WHEN 30 THEN PT.RATE30
						 						 WHEN 31 THEN PT.RATE31
						 						 WHEN 32 THEN PT.RATE32
						 						 WHEN 33 THEN PT.RATE33
						 						 WHEN 34 THEN PT.RATE34
						 						 WHEN 35 THEN PT.RATE35
						 						 WHEN 36 THEN PT.RATE36
												 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @본부코드
							AND PD.지급타입 = PT.CD_PAYTYPE
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 NOT IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)

			-- 환수
			-- 타입 있는 보험사
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= PT.K_RATE * PD.환산보험료
			,		PD.정산성적		= PT.K_RATE * PD.환산보험료
			,		PD.지급수수료계 = PD.환산보험료 * CASE PD.납입회차 + 1  WHEN 1  THEN D.RATE01
																					 WHEN 2  THEN D.RATE02
																					 WHEN 3  THEN D.RATE03
																					 WHEN 4  THEN D.RATE04
																					 WHEN 5  THEN D.RATE05
																					 WHEN 6  THEN D.RATE06
																					 WHEN 7  THEN D.RATE07
																					 WHEN 8  THEN D.RATE08
																					 WHEN 9  THEN D.RATE09
																					 WHEN 10 THEN D.RATE10
																					 WHEN 11 THEN D.RATE11
																					 WHEN 12 THEN D.RATE12
																					 WHEN 13 THEN D.RATE13
																					 WHEN 14 THEN D.RATE14
																					 WHEN 15 THEN D.RATE15
																					 WHEN 16 THEN D.RATE16
																					 WHEN 17 THEN D.RATE17
																					 WHEN 18 THEN D.RATE18
																					 WHEN 19 THEN D.RATE19
																					 WHEN 20 THEN D.RATE20
																					 WHEN 21 THEN D.RATE21
																					 WHEN 22 THEN D.RATE22
																					 WHEN 23 THEN D.RATE23
																					 WHEN 24 THEN D.RATE24
																					 WHEN 25 THEN D.RATE25
																					 WHEN 26 THEN D.RATE26
																					 WHEN 27 THEN D.RATE27
																					 WHEN 28 THEN D.RATE28
																					 WHEN 29 THEN D.RATE29
																					 WHEN 30 THEN D.RATE30
																					 WHEN 31 THEN D.RATE31
																					 WHEN 32 THEN D.RATE32
																					 WHEN 33 THEN D.RATE33
																					 WHEN 34 THEN D.RATE34
																					 WHEN 35 THEN D.RATE35
																					 WHEN 36 THEN D.RATE36
																					 ELSE 0 END
			,		PD.지급율 = CASE PD.납입회차 + 1 WHEN 1  THEN D.RATE01
						 						 WHEN 2  THEN D.RATE02
						 						 WHEN 3  THEN D.RATE03
						 						 WHEN 4  THEN D.RATE04
						 						 WHEN 5  THEN D.RATE05
						 						 WHEN 6  THEN D.RATE06
						 						 WHEN 7  THEN D.RATE07
						 						 WHEN 8  THEN D.RATE08
						 						 WHEN 9  THEN D.RATE09
						 						 WHEN 10 THEN D.RATE10
						 						 WHEN 11 THEN D.RATE11
						 						 WHEN 12 THEN D.RATE12
						 						 WHEN 13 THEN D.RATE13
						 						 WHEN 14 THEN D.RATE14
						 						 WHEN 15 THEN D.RATE15
						 						 WHEN 16 THEN D.RATE16
						 						 WHEN 17 THEN D.RATE17
						 						 WHEN 18 THEN D.RATE18
						 						 WHEN 19 THEN D.RATE19
						 						 WHEN 20 THEN D.RATE20
						 						 WHEN 21 THEN D.RATE21
						 						 WHEN 22 THEN D.RATE22
						 						 WHEN 23 THEN D.RATE23
						 						 WHEN 24 THEN D.RATE24
						 						 WHEN 25 THEN D.RATE25
						 						 WHEN 26 THEN D.RATE26
						 						 WHEN 27 THEN D.RATE27
						 						 WHEN 28 THEN D.RATE28
						 						 WHEN 29 THEN D.RATE29
						 						 WHEN 30 THEN D.RATE30
						 						 WHEN 31 THEN D.RATE31
						 						 WHEN 32 THEN D.RATE32
						 						 WHEN 33 THEN D.RATE33
						 						 WHEN 34 THEN D.RATE34
						 						 WHEN 35 THEN D.RATE35
						 						 WHEN 36 THEN D.RATE36
												 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @본부코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @본부코드 AND D.CD_PAYTYPE = ''		
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)

			-- 타입 있는 보험사
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= PT.K_RATE * PD.환산보험료
			,		PD.정산성적		= PT.K_RATE * PD.환산보험료
			,		PD.지급수수료계 = PD.환산보험료 * CASE PD.납입회차 + 1  WHEN 1 THEN D.RATE01
																					 WHEN 2 THEN D.RATE02
																					 WHEN 3 THEN D.RATE03
																					 WHEN 4 THEN D.RATE04
																					 WHEN 5 THEN D.RATE05
																					 WHEN 6 THEN D.RATE06
																					 WHEN 7 THEN D.RATE07
																					 WHEN 8 THEN D.RATE08
																					 WHEN 9 THEN D.RATE09
																					 WHEN 10 THEN D.RATE10
																					 WHEN 11 THEN D.RATE11
																					 WHEN 12 THEN D.RATE12
																					 WHEN 13 THEN D.RATE13
																					 WHEN 14 THEN D.RATE14
																					 WHEN 15 THEN D.RATE15
																					 WHEN 16 THEN D.RATE16
																					 WHEN 17 THEN D.RATE17
																					 WHEN 18 THEN D.RATE18
																					 WHEN 19 THEN D.RATE19
																					 WHEN 20 THEN D.RATE20
																					 WHEN 21 THEN D.RATE21
																					 WHEN 22 THEN D.RATE22
																					 WHEN 23 THEN D.RATE23
																					 WHEN 24 THEN D.RATE24
																					 WHEN 25 THEN D.RATE25
																					 WHEN 26 THEN D.RATE26
																					 WHEN 27 THEN D.RATE27
																					 WHEN 28 THEN D.RATE28
																					 WHEN 29 THEN D.RATE29
																					 WHEN 30 THEN D.RATE30
																					 WHEN 31 THEN D.RATE31
																					 WHEN 32 THEN D.RATE32
																					 WHEN 33 THEN D.RATE33
																					 WHEN 34 THEN D.RATE34
																					 WHEN 35 THEN D.RATE35
																					 WHEN 36 THEN D.RATE36
																					 ELSE 0 END
			,		PD.지급율 = CASE PD.납입회차 + 1 WHEN 1 THEN D.RATE01
						 						 WHEN 2 THEN D.RATE02
						 						 WHEN 3 THEN D.RATE03
						 						 WHEN 4 THEN D.RATE04
						 						 WHEN 5 THEN D.RATE05
						 						 WHEN 6 THEN D.RATE06
						 						 WHEN 7 THEN D.RATE07
						 						 WHEN 8 THEN D.RATE08
						 						 WHEN 9 THEN D.RATE09
						 						 WHEN 10 THEN D.RATE10
						 						 WHEN 11 THEN D.RATE11
						 						 WHEN 12 THEN D.RATE12
						 						 WHEN 13 THEN D.RATE13
						 						 WHEN 14 THEN D.RATE14
						 						 WHEN 15 THEN D.RATE15
						 						 WHEN 16 THEN D.RATE16
						 						 WHEN 17 THEN D.RATE17
						 						 WHEN 18 THEN D.RATE18
						 						 WHEN 19 THEN D.RATE19
						 						 WHEN 20 THEN D.RATE20
						 						 WHEN 21 THEN D.RATE21
						 						 WHEN 22 THEN D.RATE22
						 						 WHEN 23 THEN D.RATE23
						 						 WHEN 24 THEN D.RATE24
						 						 WHEN 25 THEN D.RATE25
						 						 WHEN 26 THEN D.RATE26
						 						 WHEN 27 THEN D.RATE27
						 						 WHEN 28 THEN D.RATE28
						 						 WHEN 29 THEN D.RATE29
						 						 WHEN 30 THEN D.RATE30
						 						 WHEN 31 THEN D.RATE31
						 						 WHEN 32 THEN D.RATE32
						 						 WHEN 33 THEN D.RATE33
						 						 WHEN 34 THEN D.RATE34
						 						 WHEN 35 THEN D.RATE35
						 						 WHEN 36 THEN D.RATE36
												 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @본부코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @본부코드 AND D.CD_PAYTYPE <> '' AND PD.지급타입 = D.CD_PAYTYPE				
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)


			--자동차
			-- 마창, 에스에스 는 일반건은 보험사 상관없이 10% 로 설정
			IF ( @항목코드 IN ('ISR207','ISR201','ISR202','ISR210','ISR205') )
			BEGIN
				UPDATE A
				SET		A.지급타입		= '자동차-' + A.자동차상세구분
				,		A.지급수수료계	= CASE A.자동차상세구분 WHEN '일반' THEN 0.11 * A.보험료
														  WHEN '위험' THEN 0.08 * A.보험료
														  WHEN '영업' THEN 0.05 * A.보험료
														  WHEN '공동' THEN 0.01 * A.보험료
														  END
				,		A.지급율		= CASE A.자동차상세구분 WHEN '일반' THEN 0.11
														  WHEN '위험' THEN 0.08
														  WHEN '영업' THEN 0.05
														  WHEN '공동' THEN 0.01
														  END
				,		A.수정자		= @NO_REGIST
				,		A.수정일자		= GETDATE()
				FROM	Pay_증권번호별_환산기초	A
						INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
						INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
				WHERE	A.업적년월 = @업적년월
				AND		A.보험사코드 = @항목코드
				AND		A.정산대상여부 = 'Y'
				AND		ISNULL(A.자동차상세구분,'') <> ''


				UPDATE A
				SET		A.지급수수료계	= 0.10 * A.보험료
				,		A.지급율		= 0.10
				FROM	Pay_증권번호별_환산기초	A
						INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
						INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 AND C.지사 IN ('0000001109','0000001129')																							
				WHERE	A.업적년월 = @업적년월
				AND		A.보험사코드 = @항목코드
				AND		A.정산대상여부 = 'Y'
				AND		ISNULL(A.자동차상세구분,'') = '일반'
			END
			ELSE
			BEGIN
				UPDATE A
				SET		A.지급타입		= '자동차-' + A.자동차상세구분
				,		A.지급수수료계	= CASE A.자동차상세구분 WHEN '일반' THEN 0.10 * A.보험료
														  WHEN '위험' THEN 0.07 * A.보험료
														  WHEN '영업' THEN 0.05 * A.보험료
														  WHEN '공동' THEN 0.01 * A.보험료
														  END
				,		A.지급율		= CASE A.자동차상세구분 WHEN '일반' THEN 0.10
														  WHEN '위험' THEN 0.07
														  WHEN '영업' THEN 0.05
														  WHEN '공동' THEN 0.01
														  END
				,		A.수정자		= @NO_REGIST
				,		A.수정일자		= GETDATE()
				FROM	Pay_증권번호별_환산기초	A
						INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
						INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
				WHERE	A.업적년월 = @업적년월
				AND		A.보험사코드 = @항목코드
				AND		A.정산대상여부 = 'Y'
				AND		ISNULL(A.자동차상세구분,'') <> ''
			END

			--일반
			-- [(수입수수료 / 보험료) - 2%] = 지급율 * 보험료 = 지급수수료 : 반영 불가
			UPDATE A
			SET		A.지급타입		= '일반'
			,		A.지급수수료계	= 0.80 * A.수입수수료계
			,		A.지급율		= 0.80
			,		A.수정자		= @NO_REGIST
			,		A.수정일자		= GETDATE()
			FROM	Pay_증권번호별_환산기초	A
					INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			WHERE	A.업적년월 = @업적년월
			AND		A.보험사코드 = @항목코드
			AND		A.정산대상여부 = 'Y'
			AND		A.계약상태 = 'C13'

			--일시납
			/*
			UPDATE A
			SET		A.지급타입		= '일시납'
			,		A.지급수수료계	= 0.80 * A.수입수수료계
			,		A.지급율		= 0.80
			,		A.수정자		= @NO_REGIST
			,		A.수정일자		= GETDATE()
			FROM	Pay_증권번호별_환산기초	A
					INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) B	ON A.직상점포코드 = B.점포코드
			WHERE	A.업적년월 = @업적년월
			AND		A.보험사코드 = @항목코드
			AND		A.계약상태 NOT IN ('C13','CAR')
			AND		A.납입방법 = '일시납'
			*/
		END
		ELSE	-- 직영파트/지점채널
		BEGIN
			UPDATE	PD
			SET		PD.K율	= PT.K_RATE
			,		PD.K성적	= ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1)
			,		PD.정산성적 = CASE WHEN PD.납입회차 = 1 THEN ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) ELSE 0 END
			,		PD.지급수수료계 = ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 WHEN 1 THEN CASE WHEN HU.사원코드 IS NULL THEN PT.RATE01_PREPAY ELSE PT.RATE01 END
																							   WHEN 2 THEN PT.RATE02
																							   WHEN 3 THEN PT.RATE03
																							   WHEN 4 THEN PT.RATE04
																							   WHEN 5 THEN PT.RATE05
																							   WHEN 6 THEN PT.RATE06
																							   WHEN 7 THEN PT.RATE07
																							   WHEN 8 THEN PT.RATE08
																							   WHEN 9 THEN PT.RATE09
																							   WHEN 10 THEN PT.RATE10
																							   WHEN 11 THEN PT.RATE11
																							   WHEN 12 THEN PT.RATE12
																							   WHEN 13 THEN PT.RATE13
																							   WHEN 14 THEN PT.RATE14
																							   WHEN 15 THEN PT.RATE15
																							   WHEN 16 THEN PT.RATE16
																							   WHEN 17 THEN PT.RATE17
																							   WHEN 18 THEN PT.RATE18
																							   WHEN 19 THEN PT.RATE19
																							   WHEN 20 THEN PT.RATE20
																							   WHEN 21 THEN PT.RATE21
																							   WHEN 22 THEN PT.RATE22
																							   WHEN 23 THEN PT.RATE23
																							   WHEN 24 THEN PT.RATE24
																							   WHEN 25 THEN PT.RATE25
																							   WHEN 26 THEN PT.RATE26
																							   WHEN 27 THEN PT.RATE27
																							   WHEN 28 THEN PT.RATE28
																							   WHEN 29 THEN PT.RATE29
																							   WHEN 30 THEN PT.RATE30
																							   WHEN 31 THEN PT.RATE31
																							   WHEN 32 THEN PT.RATE32
																							   WHEN 33 THEN PT.RATE33
																							   WHEN 34 THEN PT.RATE34
																							   WHEN 35 THEN PT.RATE35
																							   WHEN 36 THEN PT.RATE36
																							   ELSE 0 END
			,		PD.지급율 = CASE PD.납입회차 WHEN 1 THEN 
														CASE WHEN HU.사원코드 IS NULL THEN PT.RATE01_PREPAY ELSE PT.RATE01 END
						 									 WHEN 2 THEN PT.RATE02
						 									 WHEN 3 THEN PT.RATE03
						 									 WHEN 4 THEN PT.RATE04
						 									 WHEN 5 THEN PT.RATE05
						 									 WHEN 6 THEN PT.RATE06
						 									 WHEN 7 THEN PT.RATE07
						 									 WHEN 8 THEN PT.RATE08
						 									 WHEN 9 THEN PT.RATE09
						 									 WHEN 10 THEN PT.RATE10
						 									 WHEN 11 THEN PT.RATE11
						 									 WHEN 12 THEN PT.RATE12
						 									 WHEN 13 THEN PT.RATE13
						 									 WHEN 14 THEN PT.RATE14
						 									 WHEN 15 THEN PT.RATE15
						 									 WHEN 16 THEN PT.RATE16
						 									 WHEN 17 THEN PT.RATE17
						 									 WHEN 18 THEN PT.RATE18
						 									 WHEN 19 THEN PT.RATE19
						 									 WHEN 20 THEN PT.RATE20
						 									 WHEN 21 THEN PT.RATE21
						 									 WHEN 22 THEN PT.RATE22
						 									 WHEN 23 THEN PT.RATE23
						 									 WHEN 24 THEN PT.RATE24
						 									 WHEN 25 THEN PT.RATE25
						 									 WHEN 26 THEN PT.RATE26
						 									 WHEN 27 THEN PT.RATE27
						 									 WHEN 28 THEN PT.RATE28
						 									 WHEN 29 THEN PT.RATE29
						 									 WHEN 30 THEN PT.RATE30
						 									 WHEN 31 THEN PT.RATE31
						 									 WHEN 32 THEN PT.RATE32
						 									 WHEN 33 THEN PT.RATE33
						 									 WHEN 34 THEN PT.RATE34
						 									 WHEN 35 THEN PT.RATE35
						 									 WHEN 36 THEN PT.RATE36
															 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()
			FROM	Pay_증권번호별_환산기초			PD	
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @점포코드
							AND PD.지급타입 = PT.CD_PAYTYPE
					LEFT OUTER JOIN 사원_분급이력				HU  WITH(NOLOCK) 
							ON PD.사원코드	= HU.사원코드 AND @업적년월 BETWEEN HU.시작년월 AND HU.종료년월 AND HU.구분 = '분급대상'
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 NOT IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)

			-- 환수
			-- 타입 없는 보험사
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1)
			--,		PD.정산성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2)
			,		PD.지급수수료계 = ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 WHEN 1 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 2 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 3 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 4 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 5 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 6 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6																				 
																							   ELSE 0 END
			,		PD.정산성적 = CASE WHEN PD.계약상태 <> 'C15' THEN ROUND(PT.K_RATE * PD.초년도환산보험료 * CASE PD.납입회차 + 1   WHEN 1  THEN D.RATE01	--미유지회차
																					 WHEN 2  THEN D.RATE02
																					 WHEN 3  THEN D.RATE03
																					 WHEN 4  THEN D.RATE04
																					 WHEN 5  THEN D.RATE05
																					 WHEN 6  THEN D.RATE06
																					 WHEN 7  THEN D.RATE07
																					 WHEN 8  THEN D.RATE08
																					 WHEN 9  THEN D.RATE09
																					 WHEN 10 THEN D.RATE10
																					 WHEN 11 THEN D.RATE11
																					 WHEN 12 THEN D.RATE12
																					 WHEN 13 THEN D.RATE13
																					 WHEN 14 THEN D.RATE14
																					 WHEN 15 THEN D.RATE15
																					 WHEN 16 THEN D.RATE16
																					 WHEN 17 THEN D.RATE17
																					 WHEN 18 THEN D.RATE18
																					 WHEN 19 THEN D.RATE19
																					 WHEN 20 THEN D.RATE20
																					 WHEN 21 THEN D.RATE21
																					 WHEN 22 THEN D.RATE22
																					 WHEN 23 THEN D.RATE23
																					 WHEN 24 THEN D.RATE24
																					 WHEN 25 THEN D.RATE25
																					 WHEN 26 THEN D.RATE26
																					 WHEN 27 THEN D.RATE27
																					 WHEN 28 THEN D.RATE28
																					 WHEN 29 THEN D.RATE29
																					 WHEN 30 THEN D.RATE30
																					 WHEN 31 THEN D.RATE31
																					 WHEN 32 THEN D.RATE32
																					 WHEN 33 THEN D.RATE33
																					 WHEN 34 THEN D.RATE34
																					 WHEN 35 THEN D.RATE35
																					 WHEN 36 THEN D.RATE36
																					 ELSE 0 END, -2, 1) END
			,		PD.지급율 = CASE PD.납입회차 + 1 WHEN 1  THEN D.RATE01
						 							 WHEN 2  THEN D.RATE02
						 							 WHEN 3  THEN D.RATE03
						 							 WHEN 4  THEN D.RATE04
						 							 WHEN 5  THEN D.RATE05
						 							 WHEN 6  THEN D.RATE06
						 							 WHEN 7  THEN D.RATE07
						 							 WHEN 8  THEN D.RATE08
						 							 WHEN 9  THEN D.RATE09
						 							 WHEN 10 THEN D.RATE10
						 							 WHEN 11 THEN D.RATE11
						 							 WHEN 12 THEN D.RATE12
						 							 WHEN 13 THEN D.RATE13
						 							 WHEN 14 THEN D.RATE14
						 							 WHEN 15 THEN D.RATE15
						 							 WHEN 16 THEN D.RATE16
						 							 WHEN 17 THEN D.RATE17
						 							 WHEN 18 THEN D.RATE18
						 							 WHEN 19 THEN D.RATE19
						 							 WHEN 20 THEN D.RATE20
						 							 WHEN 21 THEN D.RATE21
						 							 WHEN 22 THEN D.RATE22
						 							 WHEN 23 THEN D.RATE23
						 							 WHEN 24 THEN D.RATE24
						 							 WHEN 25 THEN D.RATE25
						 							 WHEN 26 THEN D.RATE26
						 							 WHEN 27 THEN D.RATE27
						 							 WHEN 28 THEN D.RATE28
						 							 WHEN 29 THEN D.RATE29
						 							 WHEN 30 THEN D.RATE30
						 							 WHEN 31 THEN D.RATE31
						 							 WHEN 32 THEN D.RATE32
						 							 WHEN 33 THEN D.RATE33
						 							 WHEN 34 THEN D.RATE34
						 							 WHEN 35 THEN D.RATE35
						 							 WHEN 36 THEN D.RATE36
													 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @점포코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @점포코드 AND D.CD_PAYTYPE = ''		
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)
			AND		ISNULL(PD.보유계약상태,'') <> '해지'

			-- 타입 있는 보험사
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1)
			--,		PD.정산성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2)
			,		PD.지급수수료계 = ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 WHEN 1 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 2 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 3 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 4 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 5 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6
																							   WHEN 6 THEN (6 - 납입회차) * PT.RATE01_PREPAY / 6																				 
																							   ELSE 0 END
			,		PD.정산성적 = CASE WHEN PD.계약상태 <> 'C15' THEN ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 + 1   WHEN 1  THEN D.RATE01	--미유지회차
																					 WHEN 2  THEN D.RATE02
																					 WHEN 3  THEN D.RATE03
																					 WHEN 4  THEN D.RATE04
																					 WHEN 5  THEN D.RATE05
																					 WHEN 6  THEN D.RATE06
																					 WHEN 7  THEN D.RATE07
																					 WHEN 8  THEN D.RATE08
																					 WHEN 9  THEN D.RATE09
																					 WHEN 10 THEN D.RATE10
																					 WHEN 11 THEN D.RATE11
																					 WHEN 12 THEN D.RATE12
																					 WHEN 13 THEN D.RATE13
																					 WHEN 14 THEN D.RATE14
																					 WHEN 15 THEN D.RATE15
																					 WHEN 16 THEN D.RATE16
																					 WHEN 17 THEN D.RATE17
																					 WHEN 18 THEN D.RATE18
																					 WHEN 19 THEN D.RATE19
																					 WHEN 20 THEN D.RATE20
																					 WHEN 21 THEN D.RATE21
																					 WHEN 22 THEN D.RATE22
																					 WHEN 23 THEN D.RATE23
																					 WHEN 24 THEN D.RATE24
																					 WHEN 25 THEN D.RATE25
																					 WHEN 26 THEN D.RATE26
																					 WHEN 27 THEN D.RATE27
																					 WHEN 28 THEN D.RATE28
																					 WHEN 29 THEN D.RATE29
																					 WHEN 30 THEN D.RATE30
																					 WHEN 31 THEN D.RATE31
																					 WHEN 32 THEN D.RATE32
																					 WHEN 33 THEN D.RATE33
																					 WHEN 34 THEN D.RATE34
																					 WHEN 35 THEN D.RATE35
																					 WHEN 36 THEN D.RATE36
																					 ELSE 0 END END
			,		PD.지급율 = CASE PD.납입회차 + 1 WHEN 1  THEN D.RATE01
						 							 WHEN 2  THEN D.RATE02
						 							 WHEN 3  THEN D.RATE03
						 							 WHEN 4  THEN D.RATE04
						 							 WHEN 5  THEN D.RATE05
						 							 WHEN 6  THEN D.RATE06
						 							 WHEN 7  THEN D.RATE07
						 							 WHEN 8  THEN D.RATE08
						 							 WHEN 9  THEN D.RATE09
						 							 WHEN 10 THEN D.RATE10
						 							 WHEN 11 THEN D.RATE11
						 							 WHEN 12 THEN D.RATE12
						 							 WHEN 13 THEN D.RATE13
						 							 WHEN 14 THEN D.RATE14
						 							 WHEN 15 THEN D.RATE15
						 							 WHEN 16 THEN D.RATE16
						 							 WHEN 17 THEN D.RATE17
						 							 WHEN 18 THEN D.RATE18
						 							 WHEN 19 THEN D.RATE19
						 							 WHEN 20 THEN D.RATE20
						 							 WHEN 21 THEN D.RATE21
						 							 WHEN 22 THEN D.RATE22
						 							 WHEN 23 THEN D.RATE23
						 							 WHEN 24 THEN D.RATE24
						 							 WHEN 25 THEN D.RATE25
						 							 WHEN 26 THEN D.RATE26
						 							 WHEN 27 THEN D.RATE27
						 							 WHEN 28 THEN D.RATE28
						 							 WHEN 29 THEN D.RATE29
						 							 WHEN 30 THEN D.RATE30
						 							 WHEN 31 THEN D.RATE31
						 							 WHEN 32 THEN D.RATE32
						 							 WHEN 33 THEN D.RATE33
						 							 WHEN 34 THEN D.RATE34
						 							 WHEN 35 THEN D.RATE35
						 							 WHEN 36 THEN D.RATE36
													 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()
			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @점포코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @점포코드 AND D.CD_PAYTYPE <> '' AND PD.지급타입 = D.CD_PAYTYPE				
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)
			AND		ISNULL(PD.보유계약상태,'') <> '해지'


			--######################################################################################################################################
			-- 무효해지
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1)
			,		PD.지급수수료계 = ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 when 1  then PT.RATE01_PREPAY
																									   when 2  then PT.RATE01_PREPAY
																									   when 3  then PT.RATE01_PREPAY
																									   when 4  then PT.RATE01_PREPAY
																									   when 5  then PT.RATE01_PREPAY
																									   when 6  then PT.RATE01_PREPAY
																									   when 7  then PT.RATE01_PREPAY+PT.RATE07
																									   when 8  then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
																									   when 9  then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
																									   when 10 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
																									   when 11 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
																									   when 12 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
																									   when 13 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
																									   when 14 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
																									   when 15 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
																									   when 16 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
																									   when 17 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
																									   when 18 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
																									   when 19 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
																									   when 20 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
																									   when 21 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
																									   when 22 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
																									   when 23 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
																									   when 24 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
																									   when 25 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
																									   when 26 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
																									   when 27 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
																									   when 28 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
																									   when 29 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
																									   when 30 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
																									   when 31 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
																									   when 32 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
																									   when 33 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
																									   when 34 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
																									   when 35 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
																									   when 36 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36																				 
																									   ELSE 0 END
			,		PD.정산성적 = CASE WHEN PD.계약상태 <> 'C15' THEN ROUND(PT.K_RATE * PD.초년도환산보험료 * CASE PD.납입회차 WHEN 1  THEN PT.RATE01_PREPAY	--미유지회차
																															   WHEN 2  THEN PT.RATE01_PREPAY
																															   WHEN 3  THEN PT.RATE01_PREPAY
																															   WHEN 4  THEN PT.RATE01_PREPAY
																															   WHEN 5  THEN PT.RATE01_PREPAY
																															   WHEN 6  THEN PT.RATE01_PREPAY
																															   WHEN 7  THEN PT.RATE01_PREPAY+PT.RATE07
																															   WHEN 8  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
																															   WHEN 9  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
																															   WHEN 10 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
																															   WHEN 11 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
																															   WHEN 12 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
																															   WHEN 13 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
																															   WHEN 14 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
																															   WHEN 15 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
																															   WHEN 16 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
																															   WHEN 17 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
																															   WHEN 18 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
																															   WHEN 19 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
																															   WHEN 20 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
																															   WHEN 21 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
																															   WHEN 22 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
																															   WHEN 23 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
																															   WHEN 24 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
																															   WHEN 25 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
																															   WHEN 26 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
																															   WHEN 27 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
																															   WHEN 28 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
																															   WHEN 29 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
																															   WHEN 30 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
																															   WHEN 31 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
																															   WHEN 32 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
																															   WHEN 33 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
																															   WHEN 34 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
																															   WHEN 35 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
																															   WHEN 36 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36
																															   ELSE 0 END, -2, 1) END
			,		PD.지급율 = CASE PD.납입회차 WHEN 1  THEN PT.RATE01_PREPAY
						 						 WHEN 2  THEN PT.RATE01_PREPAY
						 						 WHEN 3  THEN PT.RATE01_PREPAY
						 						 WHEN 4  THEN PT.RATE01_PREPAY
						 						 WHEN 5  THEN PT.RATE01_PREPAY
						 						 WHEN 6  THEN PT.RATE01_PREPAY
						 						 WHEN 7  THEN PT.RATE01_PREPAY+PT.RATE07
						 						 WHEN 8  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
						 						 WHEN 9  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
						 						 WHEN 10 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
						 						 WHEN 11 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
						 						 WHEN 12 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
						 						 WHEN 13 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
						 						 WHEN 14 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
						 						 WHEN 15 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
						 						 WHEN 16 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
						 						 WHEN 17 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
						 						 WHEN 18 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
						 						 WHEN 19 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
						 						 WHEN 20 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
						 						 WHEN 21 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
						 						 WHEN 22 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
						 						 WHEN 23 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
						 						 WHEN 24 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
						 						 WHEN 25 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
						 						 WHEN 26 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
						 						 WHEN 27 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
						 						 WHEN 28 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
						 						 WHEN 29 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
						 						 WHEN 30 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
						 						 WHEN 31 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
						 						 WHEN 32 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
						 						 WHEN 33 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
						 						 WHEN 34 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
						 						 WHEN 35 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
						 						 WHEN 36 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36
												 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @점포코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @점포코드 AND D.CD_PAYTYPE = ''		
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)
			AND		ISNULL(PD.보유계약상태,'') = '해지'

			-- 타입 있는 보험사
			UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.K성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1)
			--,		PD.정산성적		= ROUND(PT.K_RATE * PD.초년도환산보험료, -2)
			,		PD.지급수수료계 = ROUND(PT.K_RATE * PD.초년도환산보험료, -2, 1) * CASE PD.납입회차 when 1  then PT.RATE01_PREPAY
																									   when 2  then PT.RATE01_PREPAY
																									   when 3  then PT.RATE01_PREPAY
																									   when 4  then PT.RATE01_PREPAY
																									   when 5  then PT.RATE01_PREPAY
																									   when 6  then PT.RATE01_PREPAY
																									   when 7  then PT.RATE01_PREPAY+PT.RATE07
																									   when 8  then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
																									   when 9  then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
																									   when 10 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
																									   when 11 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
																									   when 12 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
																									   when 13 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
																									   when 14 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
																									   when 15 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
																									   when 16 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
																									   when 17 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
																									   when 18 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
																									   when 19 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
																									   when 20 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
																									   when 21 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
																									   when 22 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
																									   when 23 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
																									   when 24 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
																									   when 25 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
																									   when 26 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
																									   when 27 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
																									   when 28 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
																									   when 29 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
																									   when 30 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
																									   when 31 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
																									   when 32 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
																									   when 33 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
																									   when 34 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
																									   when 35 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
																									   when 36 then PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36																				 
																									   ELSE 0 END
			,		PD.정산성적 = CASE WHEN PD.계약상태 <> 'C15' THEN ROUND(PT.K_RATE * PD.초년도환산보험료 * CASE PD.납입회차 WHEN 1  THEN PT.RATE01_PREPAY	--미유지회차
																															   WHEN 2  THEN PT.RATE01_PREPAY
																															   WHEN 3  THEN PT.RATE01_PREPAY
																															   WHEN 4  THEN PT.RATE01_PREPAY
																															   WHEN 5  THEN PT.RATE01_PREPAY
																															   WHEN 6  THEN PT.RATE01_PREPAY
																															   WHEN 7  THEN PT.RATE01_PREPAY+PT.RATE07
																															   WHEN 8  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
																															   WHEN 9  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
																															   WHEN 10 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
																															   WHEN 11 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
																															   WHEN 12 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
																															   WHEN 13 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
																															   WHEN 14 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
																															   WHEN 15 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
																															   WHEN 16 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
																															   WHEN 17 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
																															   WHEN 18 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
																															   WHEN 19 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
																															   WHEN 20 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
																															   WHEN 21 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
																															   WHEN 22 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
																															   WHEN 23 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
																															   WHEN 24 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
																															   WHEN 25 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
																															   WHEN 26 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
																															   WHEN 27 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
																															   WHEN 28 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
																															   WHEN 29 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
																															   WHEN 30 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
																															   WHEN 31 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
																															   WHEN 32 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
																															   WHEN 33 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
																															   WHEN 34 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
																															   WHEN 35 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
																															   WHEN 36 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36
																															   ELSE 0 END, -2, 1) END
			,		PD.지급율 = CASE PD.납입회차 WHEN 1  THEN PT.RATE01_PREPAY
						 						 WHEN 2  THEN PT.RATE01_PREPAY
						 						 WHEN 3  THEN PT.RATE01_PREPAY
						 						 WHEN 4  THEN PT.RATE01_PREPAY
						 						 WHEN 5  THEN PT.RATE01_PREPAY
						 						 WHEN 6  THEN PT.RATE01_PREPAY
						 						 WHEN 7  THEN PT.RATE01_PREPAY+PT.RATE07
						 						 WHEN 8  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08
						 						 WHEN 9  THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09
						 						 WHEN 10 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10
						 						 WHEN 11 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11
						 						 WHEN 12 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12
						 						 WHEN 13 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13
						 						 WHEN 14 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14
						 						 WHEN 15 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15
						 						 WHEN 16 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16
						 						 WHEN 17 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17
						 						 WHEN 18 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18
						 						 WHEN 19 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19
						 						 WHEN 20 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20
						 						 WHEN 21 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21
						 						 WHEN 22 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22
						 						 WHEN 23 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23
						 						 WHEN 24 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24
						 						 WHEN 25 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25
						 						 WHEN 26 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26
						 						 WHEN 27 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27
						 						 WHEN 28 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28
						 						 WHEN 29 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29
						 						 WHEN 30 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30
						 						 WHEN 31 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31
						 						 WHEN 32 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32
						 						 WHEN 33 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33
						 						 WHEN 34 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34
						 						 WHEN 35 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35
						 						 WHEN 36 THEN PT.RATE01_PREPAY+PT.RATE07+PT.RATE08+PT.RATE09+PT.RATE10+PT.RATE11+PT.RATE12+PT.RATE13+PT.RATE14+PT.RATE15+PT.RATE16+PT.RATE17+PT.RATE18+PT.RATE19+PT.RATE20+PT.RATE21+PT.RATE22+PT.RATE23+PT.RATE24+PT.RATE25+PT.RATE26+PT.RATE27+PT.RATE28+PT.RATE29+PT.RATE30+PT.RATE31+PT.RATE32+PT.RATE33+PT.RATE34+PT.RATE35+PT.RATE36
												 ELSE 0 END
			,		PD.수정자	= @NO_REGIST
			,		PD.수정일자	= GETDATE()
			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN FAV5_PAYRATE_TABLE_F01		PT	WITH(NOLOCK)	
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @점포코드
							AND PD.지급타입 = PT.CD_PAYTYPE				
					INNER JOIN 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_RETURNRATE_TABLE_F30 D WITH(NOLOCK) ON D.ISRCORPCD = PD.보험사코드 AND D.CD_DEPT = @점포코드 AND D.CD_PAYTYPE <> '' AND PD.지급타입 = D.CD_PAYTYPE				
			WHERE	PD.업적년월 = @업적년월
			AND		PD.보험사코드 = @항목코드
			AND		PD.정산대상여부 = 'Y'
			AND		PD.계약상태 IN ('C08','C10','C11','C15') --C08(환수), C10(감액), C11(승환), C15(무효해지)
			AND		ISNULL(PD.보유계약상태,'') = '해지'

			--자동차
			UPDATE A
			SET		A.지급타입		= '자동차'
			,		A.지급수수료계	= d.CAR_RATE * A.수입수수료계
			,		A.지급율		= d.CAR_RATE
			,		A.수정자		= @NO_REGIST
			,		A.수정일자		= GETDATE()
			FROM	Pay_증권번호별_환산기초	A
					INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_BRANCH_ETC_CONFIG d (nolock) on d.CD_DEPT = @지사코드		-- 코인스는 지점채널, KIC
			WHERE	A.업적년월 = @업적년월
			AND		A.보험사코드 = @항목코드
			AND		A.정산대상여부 = 'Y'
			AND		A.계약상태 = 'CAR'


			--일반
			UPDATE A
			SET		A.지급타입		= '일반'
			,		A.지급수수료계	= d.GNR_RATE * A.수입수수료계
			,		A.지급율		= d.GNR_RATE
			,		A.수정자		= @NO_REGIST
			,		A.수정일자		= GETDATE()
			FROM	Pay_증권번호별_환산기초	A
					INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_BRANCH_ETC_CONFIG d (nolock) on d.CD_DEPT = @지사코드		-- 코인스는 지점채널, KIC
			WHERE	A.업적년월 = @업적년월
			AND		A.보험사코드 = @항목코드
			AND		A.정산대상여부 = 'Y'
			AND		A.계약상태 = 'C13'

			--일시납
			UPDATE A
			SET		A.지급타입		= '일시납'
			,		A.지급수수료계	= d.ONE_RATE * A.수입수수료계
			,		A.지급율		= d.ONE_RATE
			,		A.수정자		= @NO_REGIST
			,		A.수정일자		= GETDATE()
			FROM	Pay_증권번호별_환산기초	A
					INNER JOIN 사원마스터_시점별V b (nolock) on A.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					INNER JOIN F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
					INNER JOIN FAV5_BRANCH_ETC_CONFIG d (nolock) on d.CD_DEPT = @지사코드		-- 코인스는 지점채널, KIC
			WHERE	A.업적년월 = @업적년월
			AND		A.보험사코드 = @항목코드
			AND		A.정산대상여부 = 'Y'
			AND		A.계약상태 NOT IN ('C13','CAR')
			AND		A.납입방법 = '일시납'

		END

		FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;
	

END


