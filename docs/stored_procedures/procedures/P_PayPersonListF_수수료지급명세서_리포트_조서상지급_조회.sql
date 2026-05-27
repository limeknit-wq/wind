
-- =============================================
-- Author:		김정기
-- Create date: 2019.05.09
-- Description:	급여명세서(본인) 리포트 조회

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'LIFE','000021','201901'

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'FEES','000021','201901'

-- exec P_PayPersonListF_수수료지급명세서_리포트조회 'LIFE','000011','201901'

-- exec P_PayPersonListF_수수료지급명세서_리포트_조서상지급_조회 'FEES','000049','201802'

--select 지급년월,사원코드,구분명,count(사원코드) AS 건수 from Pay_지급수수료_예외처리_지급공제 where 구분코드 IN ('10002','10003') group by 지급년월, 사원코드,구분명 order by 지급년월
--
--select * from Pay_지급수수료_예외처리_지급공제 where 지급년월 = '201802' AND 사원코드 = '000049' -- 조서상선지급
-- =============================================
CREATE PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트_조서상지급_조회] 
	@화면순서		VARCHAR(4)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@업적년월		VARCHAR(6)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@현재년월				VARCHAR(6) = ''
		,@현재년				VARCHAR(4) = ''
		,@현재월				VARCHAR(2) = ''
		,@전년월				VARCHAR(6) = ''
		,@전전년월				VARCHAR(6) = ''
		,@응당6유지율합계		FLOAT = 0
		,@확정25유지율합계		FLOAT = 0
		,@리포트_현재일자		VARCHAR(8) = ''
		,@리포트_현재년			VARCHAR(4) = ''
		,@리포트_현재월			VARCHAR(2) = ''
		,@리포트_현재일			VARCHAR(2) = ''
		,@리포트_현재_영문년	VARCHAR(4) = ''
		,@리포트_현재_영문월	VARCHAR(5) = ''
		,@리포트_현재_영문일	VARCHAR(2) = ''
		,@위촉년				INT = ''
		,@위촉월				INT = ''
		,@해촉년				INT = ''
		,@해촉월				INT = ''
		,@사업자등록번호		VARCHAR(50) = ''
		,@법인명				VARCHAR(50) = ''
		,@대표명				VARCHAR(50) = ''
		,@소재지주소			VARCHAR(100) = ''
		,@대표전화				VARCHAR(50) = ''
		,@FAX					VARCHAR(50) = ''
		,@도메인				VARCHAR(100) = ''
		,@영문_대표명			VARCHAR(50) = ''
		,@영문_법인명			VARCHAR(50) = ''

	
	SET @현재년월 = @업적년월
	SET @전년월	  = CONVERT(VARCHAR(6),DATEADD(MM ,-1,@업적년월+'01'),112)
	SET @전전년월 = CONVERT(VARCHAR(6),DATEADD(MM ,-2,@업적년월+'01'),112)
	SET	@현재년 = LEFT(@업적년월,4)
	SET	@현재월 = RIGHT(@업적년월,2)

		--회사정보 가져오기
	SELECT	@사업자등록번호	= LTRIM(RTRIM(STR_RELATION1))
		   ,@법인명			= LTRIM(RTRIM(STR_RELATION2))
		   ,@대표명			= LTRIM(RTRIM(STR_RELATION3))
		   ,@소재지주소		= LTRIM(RTRIM(STR_RELATION4))
		   ,@대표전화		= LTRIM(RTRIM(STR_RELATION5))
		   ,@FAX			= LTRIM(RTRIM(STR_RELATION6))
	 	   ,@도메인			= LTRIM(RTRIM(STR_RELATION7))
		   ,@영문_대표명	= LTRIM(RTRIM(STR_RELATION8))
		   ,@영문_법인명	= LTRIM(RTRIM(STR_RELATION9))
	FROM	SY_HRCODE WHERE CL_CODE = 'HU210' AND CD_CODE = '01'

	--현재날자 가져오기(년,월,일 변환)
	SET @리포트_현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@리포트_현재년		= LEFT(@리포트_현재일자,4)
	SET	@리포트_현재월		= SUBSTRING(@리포트_현재일자,5,2)
	SET	@리포트_현재일		= RIGHT(@리포트_현재일자,2)

	--현재월 영문으로 변환
	SET	@리포트_현재_영문월 = CASE WHEN @리포트_현재월 = '01' THEN 'JAN'
								   WHEN @리포트_현재월 = '02' THEN 'FED'
								   WHEN @리포트_현재월 = '03' THEN 'MAR'
								   WHEN @리포트_현재월 = '04' THEN 'APR'
								   WHEN @리포트_현재월 = '05' THEN 'MAY'
								   WHEN @리포트_현재월 = '06' THEN 'JUN'
								   WHEN @리포트_현재월 = '07' THEN 'JUL'
								   WHEN @리포트_현재월 = '08' THEN 'AUG'
								   WHEN @리포트_현재월 = '09' THEN 'SEP'
								   WHEN @리포트_현재월 = '10' THEN 'OCT'
								   WHEN @리포트_현재월 = '11' THEN 'NOV'
								   WHEN @리포트_현재월 = '12' THEN 'DEC'
								   ELSE @리포트_현재월 END

	IF @화면순서 = 'FEES'	--수수료지급내역
	BEGIN
		SELECT AA.지급년월
		      
			  --사원정보
		      ,SA.사원코드, SA.사원명
              ,B.본부,B.본부명,B.지점,B.지점명,B.팀,B.팀명
	          ,B.직책코드, ISNULL(E.권한명,'') AS 직책명

			  --보험사별 수수료항목
              ,ISNULL(BB.메트라이프생명수수료,0) AS 메트라이프생명수수료
              ,ISNULL(BB.교보생명수수료,0) AS 교보생명수수료
              ,ISNULL(BB.동양생명수수료,0) AS 동양생명수수료
              ,ISNULL(BB.미래에셋수수료,0) AS 미래에셋수수료
              ,ISNULL(BB.한화생명수수료,0) AS 한화생명수수료
              ,ISNULL(BB.삼성생명수수료,0) AS 삼성생명수수료
              ,ISNULL(BB.푸르덴셜생명수수료,0) AS 푸르덴셜생명수수료
              ,ISNULL(BB.KB손보수수료,0) AS KB손보수수료
              ,ISNULL(BB.DB손보수수료,0) AS DB손보수수료
              ,ISNULL(BB.메리츠화재수수료,0) AS 메리츠화재수수료
              ,ISNULL(BB.한화손보수수료,0) AS 한화손보수수료
			  ,ISNULL(BB.현대해상수수료,0) AS 현대해상수수료
              ,ISNULL(BB.삼성화재수수료,0) AS 삼성화재수수료
              ,ISNULL(BB.생보수수료합,0) AS 생보수수료합
              ,ISNULL(BB.손보수수료합,0) AS 손보수수료합
			  ,ISNULL(BB.생보수수료합,0)+ISNULL(BB.손보수수료합,0) AS 조서상선지급Total

			  , @사업자등록번호 AS 사업자등록번호
			  , @법인명 AS 법인명
			  , @대표명 AS 대표명
			  , @소재지주소 AS 소재지주소
			  , @대표전화 AS 대표전화
			  , @FAX AS FAX
			  , @도메인 AS 도메인
			  , @영문_대표명 AS 영문_대표명
			  , @영문_법인명 AS 영문_법인명
			  , @리포트_현재년+'년 '+@리포트_현재월+'월 '+@리포트_현재일+' 일' AS 현재_년월일
			  , @리포트_현재_영문월+'. '+@리포트_현재일+'. '+@리포트_현재년+'.' AS 현재_년월일_영문
		FROM 사원마스터 SA (NOLOCK)
		     INNER JOIN 사원점포변경이력_시점별V B ON SA.사원코드 = B.사원코드 
	                                          AND (@현재년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
	         LEFT OUTER JOIN SY_권한관리 E  (NOLOCK) ON B.직책코드 = E.권한코드
		     LEFT OUTER JOIN 수수료집계_사원 AA (NOLOCK) ON SA.사원코드 = AA.사원코드 AND AA.지급년월 = @현재년월
		     LEFT OUTER JOIN 
                       (SELECT B.사원코드
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR112' THEN B.지급공제액 ELSE 0 END) AS 메트라이프생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR101' THEN B.지급공제액 ELSE 0 END) AS 교보생명수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR103' THEN B.지급공제액 ELSE 0 END) AS 동양생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR106' THEN B.지급공제액 ELSE 0 END) AS 미래에셋수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR107' THEN B.지급공제액 ELSE 0 END) AS 한화생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR108' THEN B.지급공제액 ELSE 0 END) AS 삼성생명수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR121' THEN B.지급공제액 ELSE 0 END) AS 푸르덴셜생명수수료                       	      
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR201' THEN B.지급공제액 ELSE 0 END) AS KB손보수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR202' THEN B.지급공제액 ELSE 0 END) AS DB손보수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR205' THEN B.지급공제액 ELSE 0 END) AS 메리츠화재수수료
                              ,SUM(CASE WHEN A.CD_CODE = 'ISR206' THEN B.지급공제액 ELSE 0 END) AS 한화손보수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR207' THEN B.지급공제액 ELSE 0 END) AS 현대해상수수료
                       	      ,SUM(CASE WHEN A.CD_CODE = 'ISR210' THEN B.지급공제액 ELSE 0 END) AS 삼성화재수수료
                       	      ,SUM(CASE WHEN A.CD_CODE LIKE 'ISR1%' THEN B.지급공제액 ELSE 0 END) AS 생보수수료합
                       	      ,SUM(CASE WHEN A.CD_CODE LIKE 'ISR2%' THEN B.지급공제액 ELSE 0 END) AS 손보수수료합
                         FROM SY_HRCODE A (NOLOCK)
                               LEFT OUTER JOIN Pay_지급수수료_예외처리_지급공제 B (NOLOCK) ON A.CD_CODE = B.보험사코드
                        WHERE A.CL_CODE = 'IS01' 
                          AND A.YN_USE = 'T'
                          AND A.CD_CODE LIKE 'ISR%'
                          AND B.사원코드 = @사원코드
                          AND B.지급년월 = @현재년월
                          AND B.구분코드 IN ('10002','10003') -- 조서상선지급(생보), 조서상선지급(손보)
                        GROUP BY B.사원코드
						) BB ON AA.사원코드 = BB.사원코드
		WHERE SA.사원코드 = @사원코드
	END
END

