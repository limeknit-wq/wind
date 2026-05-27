

-- ================================================================================
-- Author:		BSPARK
-- Create date: 2018.01.16
-- Description:	수수료 > 지급수수료 > 지급수수료정산(본사) > FC수수료정산자료(본사)
--				엑셀 업로드 저장프로시저 
-- exec P_FPInComeCalcDataPgm_엑셀저장_환산 '201802','0000000008','','ADMIN'				
-- ================================================================================
CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_엑셀저장_환산] (
@업적년월			 AS VARCHAR(6)	   = ''
,@점포코드			 AS	VARCHAR(10)	   = ''
,@보험사코드		 AS VARCHAR(6)	   = ''
,@등록사원코드		 AS VARCHAR(20)	   = ''
)

AS
BEGIN
	SET NOCOUNT ON;

	-------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   --	09061007	150410002
   -- 임머시기 XXX
   if @등록사원코드 <> 'ADMIN'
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
		and 사원코드 = @등록사원코드

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	DECLARE 
	  @항목코드	  AS VARCHAR(10)

	 IF ( @보험사코드 = '' ) SET @보험사코드 = 'ISR000'

	CREATE TABLE #보험사코드(
	 항목코드       VARCHAR(10)
	)

	IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE (nolock)
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'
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
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드
		  END
	
	--기존 엑셀반영데이터 삭제
	DELETE A
	FROM Pay_증권번호별_환산기초_엑셀업로드 A
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
	WHERE  	A.업적년월		  = @업적년월
	AND		A.엑셀반영여부 = 'Y'


	SELECT A.*, B.CD_CODE	--, CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE CASE WHEN A.계약상태 = '정상' THEN 'C02' ELSE C.CD_CODE END END 계약코드
	INTO #환산기초
	FROM Pay_증권번호별_환산기초_엑셀업로드 A
	LEFT OUTER JOIN SY_HRCODE B ON A.보험사코드 = B.NM_CODE AND B.CL_CODE = 'IS01'
	--LEFT OUTER JOIN SY_HRCODE C ON A.계약상태 = C.NM_CODE AND C.CL_CODE = 'IS74'
	WHERE A.업적년월 = @업적년월
	AND	  A.엑셀반영여부 = 'N'

	UPDATE A
	SET A.보험사코드 = A.CD_CODE
	FROM #환산기초 A

	UPDATE A
	SET A.상품종류 = '장기'
	FROM #환산기초 A
	WHERE LEFT(A.보험사코드,4) = 'ISR1'

	UPDATE A
	SET A.지급율 = A.지급율 / 100.0
	FROM #환산기초 A

	-- 계약상태 업데이트
	UPDATE A
	SET A.계약상태 = CASE A.계약상태  WHEN '반송' THEN 'C15'
									  WHEN '취소' THEN 'C15'
									  WHEN '해지' THEN 'C15'
									  WHEN '해약' THEN 'C08'
									  WHEN '철회' THEN 'C15'
									  WHEN '실효' THEN 'C08'
									  WHEN '부활' THEN 'C09'
									  WHEN '환수' THEN 'C08'
									  WHEN '감액' THEN 'C10'
									  WHEN '승환' THEN 'C11'
									  ELSE A.계약상태
									  END
	FROM #환산기초 A

	UPDATE A
	SET A.계약상태 = CASE A.납입회차  WHEN 1 THEN 'C01'
									  ELSE 'C02'
									  END
	FROM #환산기초 A
	WHERE A.계약상태 IN ('정상','지급(이관)')

	-- 납입방법 업데이트
	UPDATE A
	SET A.납입방법 = ISNULL(A.납입방법,'없음')
	FROM #환산기초 A



	
	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드

	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		
		/*
		UPDATE	 A
		SET		 A.계약상태명		  = B.계약상태명
				,A.보험사계약상태	  = B.보험사계약상태
				,A.보험사계약상세상태 = B.보험사계약상세상태
				,A.보험사납입방법	  = B.보험사납입방법
				,A.도래회차			  = B.도래회차
				,A.연체회차			  = B.연체회차
				,A.미유지회차		  = B.미유지회차
				,A.종납회차			  = B.종납회차
				,A.종납월			  = B.종납월
				,A.환수월도			  = B.환수월도
				,A.계약일자			  = B.계약일자
				,A.원계약청약일자	  = B.원계약청약일자
				,A.상품구분			  = B.상품구분
				,A.상품명			  = B.상품명
				,A.보종코드			  = B.보종코드
				,A.지급타입			  = B.지급타입
				,A.계약자			  = B.계약자
				,A.피보험자			  = B.피보험자
				,A.보험료			  = B.보험료
				,A.수입수수료계		  = B.수입수수료계
				,A.환산보험료		  = B.환산보험료
				,A.초년도환산보험료	  = B.초년도환산보험료
				,A.최종납입일		  = B.최종납입일
				,A.연체여부			  = B.연체여부
				,A.K율				  = B.K율
				,A.K성적			  = B.K성적
				,A.정산성적			  = B.정산성적
				,A.성과율			  = B.성과율
				,A.지급율			  = B.지급율
				,A.환수율			  = B.환수율
				,A.초회유지수수료	  = B.초회유지수수료
				,A.성과수수료		  = B.성과수수료
				,A.부활수수료		  = B.부활수수료
				,A.환수수수료		  = B.환수수수료
				,A.선지급수수료		  = B.선지급수수료
				,A.지급수수료계		  = B.지급수수료계
				,A.정산대상여부		  = 'Y'
				,A.마감여부			  = B.마감여부
				,A.본부코드			  = B.본부코드
				,A.지사코드			  = B.지사코드
				,A.지점코드			  = B.지점코드
				,A.팀코드			  = B.팀코드
				,A.모집사원			  = B.모집사원
				,A.수금사원			  = B.수금사원
				,A.자료구분			  = B.자료구분
				,A.용도구분			  = B.용도구분
				,A.수정자			  = B.등록자
				,A.수정일자			  = GETDATE()
		FROM	 Pay_증권번호별_환산기초 AS A (NOLOCK)
				INNER JOIN #환산기초 AS B (NOLOCK) ON A.업적년월 = B.업적년월 
												   AND A.증권번호 = B.증권번호 
												   AND A.보험사코드 = B.보험사코드
												   AND A.납입회차 = B.납입회차 
												   AND A.계약상태 = B.계약상태
												   --AND A.납입방법 = B.납입방법
												   AND A.사원코드 = B.사원코드
												   AND ISNULL(B.엑셀반영여부,'N') <> 'Y'
				inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
				inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
		WHERE  	 A.업적년월		  = @업적년월
		AND		 A.보험사코드	  = @항목코드
		*/

		DELETE A
		FROM Pay_증권번호별_환산기초 A
				inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
				inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
		WHERE  	 A.업적년월		  = @업적년월
		AND		 A.보험사코드	  = @항목코드


		INSERT INTO Pay_증권번호별_환산기초 (
					 업적년월 ,직상점포코드 ,보험사코드 ,증권번호 ,사원코드 ,납입회차 ,계약상태 ,상품종류 ,자동차상세구분
					,납입방법 ,계약상태명 ,보험사계약상태 ,보험사계약상세상태 ,보험사납입방법 ,도래회차 ,연체회차 ,미유지회차
					,종납회차 ,종납월 ,환수월도 ,계약일자 ,원계약청약일자 ,상품구분 ,상품명 ,보종코드 ,지급타입 ,계약자
					,피보험자 ,보험료 ,수입수수료계 ,환산보험료 ,초년도환산보험료 
					,최종납입일 ,연체여부 ,K율 ,K성적 ,정산성적 ,성과율 ,지급율 ,환수율 
					,초회유지수수료 ,성과수수료 ,부활수수료 ,환수수수료 ,선지급수수료 ,지급수수료계 ,정산대상여부
					,마감여부 ,본부코드 ,지사코드 ,지점코드 ,팀코드 ,모집사원 ,수금사원 ,자료구분 ,용도구분 ,수정자 ,수정일자 ,등록자, 시스템일자
		)
		SELECT A.업적년월 ,A.직상점포코드 ,A.보험사코드 ,A.증권번호 ,A.사원코드 ,A.납입회차 ,A.계약상태 ,A.상품종류 ,ISNULL(A.자동차상세구분,'')
					,A.납입방법 ,A.계약상태명 ,A.보험사계약상태 ,A.보험사계약상세상태 ,A.보험사납입방법 ,A.도래회차 ,A.연체회차 ,A.미유지회차
					,A.종납회차 ,A.종납월 ,A.환수월도 ,A.계약일자 ,A.원계약청약일자 ,A.상품구분 ,A.상품명 ,A.보종코드 ,A.지급타입 ,A.계약자
					,A.피보험자 ,A.보험료 ,A.수입수수료계 
					,CASE WHEN ISNULL(A.계약상태,'') IN ('C08','C10','C11','C15') 
						  THEN -1 * ABS(A.환산보험료) 
						  ELSE A.환산보험료 
						  END					환산보험료
					,CASE WHEN ISNULL(A.계약상태,'') IN ('C08','C10','C11','C15') 
						  THEN -1 * ABS(A.초년도환산보험료) 
						  ELSE A.초년도환산보험료 
						  END					초년도환산보험료 
					,A.최종납입일 ,A.연체여부 ,A.K율 ,A.K성적 ,A.정산성적 ,A.성과율 ,A.지급율 ,A.환수율 
					,A.초회유지수수료 ,A.성과수수료 ,A.부활수수료 ,A.환수수수료 ,A.선지급수수료 ,A.지급수수료계 ,'Y'
					,A.마감여부 ,A.본부코드 ,A.지사코드 ,A.지점코드 ,A.팀코드 ,A.모집사원 ,A.수금사원 ,A.자료구분 ,A.용도구분 ,A.수정자 ,getdate() ,A.등록자,getdate()
		FROM #환산기초 AS A (NOLOCK)
				inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
				inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드							 
		WHERE A.업적년월 = @업적년월
		AND A.보험사코드 = @항목코드
		AND ISNULL(A.엑셀반영여부,'N') <> 'Y'
		AND isnull(A.용도구분,'') <> '사원코드오류'



		UPDATE 		A
		SET A.엑셀반영여부 = 'Y'
		FROM Pay_증권번호별_환산기초_엑셀업로드 A
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN SY_HRCODE B ON A.보험사코드 = B.NM_CODE AND B.CL_CODE = 'IS01'
		WHERE A.업적년월 = @업적년월
		AND B.CD_CODE = @항목코드
		AND ISNULL(A.엑셀반영여부,'N') <> 'Y'

		FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;
END 
