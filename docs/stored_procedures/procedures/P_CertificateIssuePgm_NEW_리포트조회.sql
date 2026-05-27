-- =============================================
-- Author:		김정기
-- Create date: 2019.04.19
-- Description:	리포트 조회

-- exec P_CertificateIssuePgm_NEW_리포트조회 '재직증명서','201906240008' --내근
-- exec P_CertificateIssuePgm_NEW_리포트조회 '해촉증명서','201906240001' --설계사

-- exec P_CertificateIssuePgm_NEW_리포트조회 '경력증명서','201904250001' --내근
-- exec P_CertificateIssuePgm_NEW_리포트조회 '해촉증명서','201905150004' --설계사

-- exec P_CertificateIssuePgm_NEW_리포트조회 '위촉증명서','201906240008' --내근
-- exec P_CertificateIssuePgm_NEW_리포트조회 '위촉증명서','201906030001' --설계사

-- exec P_CertificateIssuePgm_NEW_리포트조회 '해촉증명서', '201906170011' --김종환 설계사
-- exec P_CertificateIssuePgm_NEW_리포트조회 '재직증명서', '201906240008' --박태용 설계사
-- exec P_CertificateIssuePgm_NEW_리포트조회 '재직증명서', '201906240010' --박태용 설계사

--select * from 사원마스터V where 발급대상사번 = '000002'
-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_NEW_리포트조회] 
	 @증명서명		VARCHAR(100) = ''
	, @문서번호		VARCHAR(12)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		 @재직기간년		INT = 0
		,@재직기간월		INT = 0
		,@위촉기간년		INT = 0
		,@위촉기간월		INT = 0			
		,@입사년			INT = ''
		,@입사월			INT = ''
		,@퇴직년			INT = ''
		,@퇴직월			INT = ''
		,@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''
		,@현재_영문년		VARCHAR(4) = ''
		,@현재_영문월		VARCHAR(5) = ''
		,@현재_영문일		VARCHAR(2) = ''
		,@위촉년			INT = ''
		,@위촉월			INT = ''
		,@해촉년			INT = ''
		,@해촉월			INT = ''
		,@사업자등록번호	VARCHAR(50) = ''
		,@법인명			VARCHAR(50) = ''
		,@대표명			VARCHAR(50) = ''
		,@소재지주소		VARCHAR(100) = ''
		,@대표전화			VARCHAR(50) = ''
		,@FAX				VARCHAR(50) = ''
		,@도메인			VARCHAR(100) = ''
		,@영문_대표명		VARCHAR(50) = ''
		,@영문_법인명		VARCHAR(50) = ''
		,@담당자번호		VARCHAR(15) = ''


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

	--담당자정보 가져오기
	SELECT	@담당자번호 = STR_RELATION2
	FROM	SY_HRCODE WHERE CL_CODE = 'SY06' AND CD_CODE <> '*' AND NM_CODE = @증명서명

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	--현재월 영문으로 변환
	SET	@현재_영문월 = CASE WHEN @현재월 = '01' THEN 'JAN'
							WHEN @현재월 = '02' THEN 'FED'
							WHEN @현재월 = '03' THEN 'MAR'
							WHEN @현재월 = '04' THEN 'APR'
							WHEN @현재월 = '05' THEN 'MAY'
							WHEN @현재월 = '06' THEN 'JUN'
							WHEN @현재월 = '07' THEN 'JUL'
							WHEN @현재월 = '08' THEN 'AUG'
							WHEN @현재월 = '09' THEN 'SEP'
							WHEN @현재월 = '10' THEN 'OCT'
							WHEN @현재월 = '11' THEN 'NOV'
							WHEN @현재월 = '12' THEN 'DEC'
							ELSE @현재월 END

	--사원정보 추출
    SELECT	A.발급대상사번
			, A.발급대상성명
			, DBO.F_주민번호포맷(A.발급대상주민번호,'N') AS 발급대상주민번호
			, B.본부명
			, B.지점명
			, B.팀명
			, CASE WHEN ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') = '' AND ISNULL(B.팀명,'') = '' THEN B.본부명
				   WHEN ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') <> '' AND ISNULL(B.팀명,'') = '' THEN B.본부명 +' > '+B.지점명 
				   ELSE B.본부명 +' > '+B.지점명+ ' > '+B.팀명 
				   END  AS 소속
			, CASE WHEN B.직급코드_new = 'F01' THEN 'Financial Partner' ELSE B.직급명_new END AS 직급
			, ISNULL(B.위촉일자,'') AS 위촉일자
			, CASE WHEN ISNULL(B.해촉일자,'') = '' THEN @현재일자 ELSE ISNULL(B.해촉일자,'') END AS 해촉일자
			, CONVERT(INT, 0) AS 위촉기간년
			, CONVERT(INT, 0) AS 위촉기간월
			, ISNULL(B.입사일자,'') AS 입사일자
			, CASE WHEN ISNULL(B.퇴직일자,'') = '' THEN @현재일자 ELSE ISNULL(B.퇴직일자,'') END AS 퇴직일자
			, CONVERT(INT, 0) AS 재직기간년
			, CONVERT(INT, 0) AS 재직기간월
			, A.발급용도
			--, '' AS 금융사고이력
			, (CASE WHEN ISNULL(C.금융사고여부,'') = '' THEN '금융사고 없음.' ELSE C.금융사고여부 END) AS 금융사고유형
			, C.접수일자 AS 적발일자
			--, C.영윤위제재양정항목 AS 당사제재명
			, D.NM_CODE AS 당사제재명
			, C.제재확정일 AS 당사제제년월

			, @사업자등록번호 AS 사업자등록번호
			, @법인명 AS 법인명
			, @대표명 AS 대표명
			, @소재지주소 AS 소재지주소
			, @대표전화 AS 대표전화
			, @FAX AS FAX
			, @도메인 AS 도메인
			, @영문_대표명 AS 영문_대표명
			, @영문_법인명 AS 영문_법인명
			, @담당자번호 AS 담당자번호

			, @현재년+'년 '+@현재월+'월 '+@현재일+' 일' AS 현재_년월일
			, @현재_영문월+'. '+@현재일+'. '+@현재년+'.' AS 현재_년월일_영문

			, A.문서번호
	INTO	#TMP사원정보
	FROM	사원_증명서발급신청 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.발급대상사번 = B.사원코드
	LEFT OUTER JOIN
			사원_제재이력관리 AS C
	ON		A.발급대상사번 = C.사원코드
	AND		C.최종여부 = 'Y'
	LEFT OUTER JOIN 
			SY_HRCODE AS D
	ON		C.영윤위제재양정항목 = D.CD_CODE 
	AND		D.CL_CODE = 'HU140'
	WHERE	A.문서번호 = @문서번호


	-------------------내근-------------------------
	SELECT @입사년 = CONVERT(INT,LEFT(입사일자,4)) FROM #TMP사원정보
	SELECT @입사월 = CONVERT(INT,SUBSTRING(입사일자,5,2)) FROM #TMP사원정보

	SELECT @퇴직년 = CONVERT(INT,LEFT(퇴직일자,4)) FROM #TMP사원정보
	SELECT @퇴직월 = CONVERT(INT,SUBSTRING(퇴직일자,5,2)) FROM #TMP사원정보

	IF (@퇴직월 - @입사월) >= 0
	BEGIN
		SET @재직기간년 = @퇴직년 - @입사년
		SET @재직기간월 = @퇴직월 - @입사월
	END ELSE
	BEGIN
		SET @재직기간년 = @퇴직년 - @입사년 -1
		SET @재직기간월 = 12 - @입사월 + @퇴직월
	END
	-------------------내근-------------------------


	-------------------설계사-------------------------
	SELECT @위촉년 = CONVERT(INT,LEFT(위촉일자,4)) FROM #TMP사원정보
	SELECT @위촉월 = CONVERT(INT,SUBSTRING(위촉일자,5,2)) FROM #TMP사원정보

	SELECT @해촉년 = CONVERT(INT,LEFT(해촉일자,4)) FROM #TMP사원정보
	SELECT @해촉월 = CONVERT(INT,SUBSTRING(해촉일자,5,2)) FROM #TMP사원정보


	IF (@해촉월 - @위촉월) >= 0
	BEGIN
		SET @위촉기간년 = @해촉년 - @위촉년
		SET @위촉기간월 = @해촉월 - @위촉월
	END ELSE
	BEGIN
		SET @위촉기간년 = @해촉년 - @위촉년 -1
		SET @위촉기간월 = 12 - @위촉월 + @해촉월
	END
	-------------------설계사-------------------------


	IF @증명서명 IN ('재직증명서', '경력증명서' ,'퇴직증명서')
	BEGIN
		UPDATE	A
		SET		A.재직기간년		= @재직기간년
				,A.재직기간월		= @재직기간월
		FROM	#TMP사원정보 AS A

	END

	IF @증명서명 IN ('위촉증명서', '해촉증명서' ,'미위촉증명서')
	BEGIN
		UPDATE	A
		SET		A.위촉기간년 = @위촉기간년
				,A.위촉기간월 = @위촉기간월
		FROM	#TMP사원정보 AS A
	END

	SELECT 
			발급대상사번
			, 발급대상성명
			, 발급대상주민번호
			, 본부명
			, 지점명
			, 팀명
			, 소속
			, 직급
			, 위촉일자
			, 해촉일자
			, 위촉기간년
			, 위촉기간월
			, CASE WHEN 위촉기간년 < 1 THEN CONVERT(varchar(10), 위촉기간월)+'M' ELSE CONVERT(varchar(10),위촉기간년)+'Y '+CONVERT(varchar(10),위촉기간월)+'M' END AS 위촉기간년월
			, 입사일자
			, 퇴직일자
			, 재직기간년
			, 재직기간월
			, CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'M' ELSE CONVERT(varchar(10),재직기간년)+'Y '+CONVERT(varchar(10),재직기간월)+'M' END AS 재직기간년월
			, 발급용도
			, 금융사고유형
			, 적발일자
			, 당사제재명
			, 당사제제년월
			, 사업자등록번호
			, 법인명
			, 대표명
			, 소재지주소
			, 대표전화
			, FAX
			, 도메인
			, 영문_대표명
			, 영문_법인명
			, 담당자번호
			, 현재_년월일
			, 현재_년월일_영문
			, 문서번호
	FROM	#TMP사원정보

END
