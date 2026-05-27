-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.13
-- DescriptiON: 보험사 이행보증 
								 
-- exec P_InsurePerformanceBONd_보험사이행보증_조회 '1','','2016',''					 
-- =============================================
CREATE PROCEDURE [dbo].[P_InsurePerformanceBond_보험사이행보증_조회]
@TABINDEX		NVARCHAR(2)		-- 0: 보험사입보총괄 1: 이행보증 2:예금증권 3:보증대체	4:콘도질권
,@보험사코드	NVARCHAR(10)
,@년도			NVARCHAR(4)
,@상태			NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0' -- 보험사입보총괄
	BEGIN
		 

		-- 1. 법정영업보증보험 기준으로, 보험사 가져오기..
		

		-- drop TABLE #tmp_상세
		CREATE TABLE #tmp_상세(
		 보험사명             NVARCHAR(30) null,
		 보험사코드           NVARCHAR(30) null,
		 예금질권_합계        NUMERIC(18,0) null DEFAULT 0,
		 보증대체_납입보험료  NUMERIC(18,0) null DEFAULT 0,
		 콘도질권             NUMERIC(18,0) null DEFAULT 0,
		 영업보증_가입금액    NUMERIC(18,0) null DEFAULT 0,
		 영업보증_보험료      NUMERIC(18,0) null DEFAULT 0,
		 이행보증_가입금액	  NUMERIC(18,0) null DEFAULT 0,
		 이행보증_보험료	  NUMERIC(18,0) null DEFAULT 0
		)

		INSERT INTO	#tmp_상세(보험사코드,보험사명)
		SELECT	DISTINCT hr.CD_CODE,hr.NM_CODE 
		FROM	보험사별_입보_이행보증	PB
		        INNER JOIN	SY_HRCODE	HR	ON HR.CL_CODE = 'IS01' AND PB.보험사코드 = HR.CD_CODE	
        WHERE	PB.영업보증_시작일	LIKE  @년도 +'%'
		  
		 
		 -- 1.예금질권
		 UPDATE A
		    SET 예금질권_합계 =  (SELECT ISNULL(SUM(금액),0) FROM 보험사별_입보_예금질권 WHERE 보험사코드 = A.보험사코드 AND 상태 <> 'IS8702')
		 FROM #tmp_상세 A

		 -- 2.보증대체
		 UPDATE A
		    SET 보증대체_납입보험료 =  (SELECT ISNULL(SUM(예상해약환급금),0) FROM 보험사별_입보_이행보증대체보험가입 WHERE 보험사코드 = A.보험사코드)
		 FROM #tmp_상세 A

		  -- 3.콘도질권
		 UPDATE A
		    SET 콘도질권 =  (SELECT ISNULL(SUM(질권설정액),0) FROM 보험사별_입보_콘도현황 WHERE 질권자_보험사코드 = A.보험사코드)
		 FROM #tmp_상세 A

		  -- 4.영업보증 
	 
        SELECT A.보험사코드,
		       ISNULL(SUM(B.영업보증_가입금액),0) AS 영업보증_가입금액,
			   ISNULL(SUM(B.영업보증_보험료),0)   AS 영업보증_보험료,
			   ISNULL(SUM(B.이행보증_가입금액),0) AS 이행보증_가입금액,
			   ISNULL(SUM(B.이행보증_보험료),0)   AS 이행보증_보험료 
		  INTO #tmp_00
		 FROM #tmp_상세 A
		   INNER JOIN 보험사별_입보_이행보증 B ON b.보험사코드 = A.보험사코드 AND B.이행보증_상태 ='IS8701'
		  WHERE b.영업보증_시작일 LIKE @년도 + '%'
         group by A.보험사코드 
		         
            UPDATE A
			   SET 영업보증_가입금액 = B.영업보증_가입금액,
			       영업보증_보험료   = B.영업보증_보험료,
				   이행보증_가입금액 = B.이행보증_가입금액,
				   이행보증_보험료   = B.이행보증_보험료  
			   FROM #tmp_상세 A 
					INNER JOIN #tmp_00 B ON A.보험사코드 = b.보험사코드 

        -- 최종결과.
		 SELECT	HR.STR_RELATION2 AS 구분
				, 보험사코드
				, 예금질권_합계
				, 보증대체_납입보험료
				, 콘도질권
				, 영업보증_가입금액
				, 영업보증_보험료
				, 이행보증_가입금액
				, 이행보증_보험료
				, (예금질권_합계+보증대체_납입보험료+콘도질권+영업보증_가입금액+이행보증_가입금액) AS 총입보금 
		 FROM	#tmp_상세 A
				INNER JOIN	SY_HRCODE HR	ON A.보험사코드 = HR.CD_CODE AND HR.CL_CODE = 'IS01' --AND HR.YN_USE = 'T'
		 WHERE	A.보험사코드 LIKE @보험사코드 +'%'
		 
		 ORDER BY HR.NO_SORT


		 		    
		 
	END

	IF @TABINDEX = '1' -- 이행보증
	BEGIN
		SELECT	HR.STR_RELATION2		AS 구분	-- L:생명, N:손보
		,		PB.보험사코드
		,		PB.영업보증_시작일
		,		PB.영업보증_종료일
		,		(case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(PB.영업보증_종료일,1,4)+'-'+SUBSTRING(PB.영업보증_종료일,5,2)+'-'+SUBSTRING(PB.영업보증_종료일,7,2)+' 00:00:00') ) <= 1 
				 then 'T' else 'F' end) AS  영업보증_만기여부
		,		PB.영업보증_가입금액
		,		PB.영업보증_갱신일
		,		PB.영업보증_보험료
		,		PB.이행보증_시작일
		,		PB.이행보증_종료일
		,		case when ISNULL(PB.이행보증_종료일,'') = '' THEN 'F' ELSE 
				(case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(PB.이행보증_종료일,1,4)+'-'+SUBSTRING(PB.이행보증_종료일,5,2)+'-'+SUBSTRING(PB.이행보증_종료일,7,2)+' 00:00:00') ) <= 1 
				 then 'T' else 'F' end) END AS 이행보증_만기여부
		,		PB.이행보증_가입금액
		,		PB.이행보증_갱신일
		,		PB.이행보증_보험료
		,		PB.이행보증_상태
		,		PB.비고
		
		FROM	보험사별_입보_이행보증	PB
				LEFT OUTER JOIN	SY_HRCODE	HR	ON	HR.CL_CODE = 'IS01' AND PB.보험사코드 = HR.CD_CODE
		
		WHERE	보험사코드		LIKE @보험사코드 +'%'
		AND		영업보증_시작일 LIKE @년도 +'%'

		ORDER BY HR.NO_SORT
	END
	
	ELSE IF @TABINDEX = '2'	-- 예금증권
	BEGIN
		SELECT	  보험사코드
				, 금액
				, 은행코드
				, 계좌번호
				, 질권완료일
				, 통장만기일
				, 상태
				, 비고
				, 일련번호
				, (case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(통장만기일,1,4)+'-'+SUBSTRING(통장만기일,5,2)+'-'+SUBSTRING(통장만기일,7,2)+' 00:00:00') ) <= 1 then 'T' else 'F' end) as 만기여부

		FROM	보험사별_입보_예금질권
		WHERE	상태 LIKE @상태 + '%'
 
	END

	ELSE IF @TABINDEX = '3'
	BEGIN
		SELECT	 보험사코드
				, 상품명
				, 증권번호
				, 가입일자		
				, 보험료
				, 실납입보험료
				, 납입횟수
				, 최종월도
				, 납입방법
				, 상태
				, 최종납입보험료
				, 예상해약환급금
				, 예상해약환급율
				, 만기일
				, 비고

				,       (case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(만기일,1,4)+'-'+SUBSTRING(만기일,5,2)+'-'+SUBSTRING(만기일,7,2)+' 00:00:00') ) <= 1 then 'T' else 'F' end) as 만기여부

		FROM	보험사별_입보_이행보증대체보험가입
		

	END
	ELSE IF @TABINDEX ='4'
	BEGIN
		SELECT	  일련번호
				, 콘도명
				, 회원번호
				, 지역
				, 면적
				, 계약일자
				, 만기일자
				, 입회보증금
				, 시설관리유지료
				, 질권자_보험사코드
				, 질권설정액
				, ISNULL(비고,'')		AS 비고

				,       (case when DATEDIFF ( month , getdate(), convert(datetime, SUBSTRING(만기일자,1,4)+'-'+SUBSTRING(만기일자,5,2)+'-'+SUBSTRING(만기일자,7,2)+' 00:00:00') ) <= 1 then 'T' else 'F' end) as 만기여부

		FROM	보험사별_입보_콘도현황
	END
END

