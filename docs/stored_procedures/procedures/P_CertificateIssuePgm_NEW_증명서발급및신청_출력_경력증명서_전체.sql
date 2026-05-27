-- =============================================
-- Author:		김정기
-- Create date: 2020-03-06
-- Description:	증명서발급및신청

--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력_경력증명서_전체 '7905261095511','M99-202004-0005'
--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력 'C103','M99-202004-0007'
--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력_경력증명서_전체 '6104131005713','M21-202011-0345'
-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_NEW_증명서발급및신청_출력_경력증명서_전체]
	@주민번호		VARCHAR(13)	= ''
	,@문서번호		VARCHAR(20)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	
	DECLARE
		 @재직기간년		INT = 0
		,@재직기간월		INT = 0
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
		,@증명서코드		VARCHAR(5) = ''
		,@발급사원코드		VARCHAR(10) = ''

	SELECT	@증명서코드		= 증명서종류
			,@발급사원코드	= 발급대상사번
	FROM	사원_증명서발급신청 
	WHERE	문서번호 = @문서번호

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)



	--사원정보 추출
    SELECT	ISNULL(A.입사일자,'') AS 입사일자
			, ISNULL(퇴직일자,'') AS 퇴직일자
			, 사원코드
			, dbo.F_재직기간_년월구하기('YY',A.입사일자,A.퇴직일자) AS 재직기간년
			, dbo.F_재직기간_년월구하기('MM',A.입사일자,A.퇴직일자) AS 재직기간월
			--, CONVERT(INT, 0) AS 재직기간년
			--, CONVERT(INT, 0) AS 재직기간월
			, CONVERT(VARCHAR(200), '') AS 재직기간년월
			, CONVERT(VARCHAR(200), '') AS 재직기간년월_영문
			, CASE  WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') = ''  AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') = ''  THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') <> '' THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') <> '' THEN A.사업단명+' . '+A.지점명
					ELSE '' END  AS 발급사원소속
			, CASE  WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') = ''  AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') = ''  THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') <> '' THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') <> '' THEN A.사업단명
					ELSE '' END  AS 발급사원사업단
			, CASE  WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') = ''  AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN ''
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN ''
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') = ''  THEN A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') = ''  THEN A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''  AND ISNULL(A.팀명,'') <> '' THEN A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> '' AND ISNULL(A.팀명,'') <> '' THEN A.지점명
					ELSE '' END  AS 발급사원지점
			, A.재직구분
	INTO	#TMP사원정보 -- drop table #TMP사원정보
	FROM	사원마스터V_상세 AS A
	WHERE	(CASE WHEN @증명서코드 = 'C203' THEN A.주민번호 ELSE A.사원코드 END) = (CASE WHEN @증명서코드 = 'C203' THEN @주민번호 ELSE @발급사원코드 END)
	AND		A.재직구분 NOT IN ('102','003')
	
	UPDATE	A
	SET		재직기간년월_영문 =	LEFT(입사일자,4) +'Y '+SUBSTRING(입사일자,5,2)+'M '+right(입사일자,2)+'D'
							+' ~ '
							+case when 재직기간년 = 0 AND 재직기간월 = 0 then ' Present' else LEFT(퇴직일자,4) +'Y '+SUBSTRING(퇴직일자,5,2)+'M '+right(퇴직일자,2)+'D' end 
							+' ('
							+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'M)' ELSE CONVERT(varchar(10),재직기간년)+'Y '+CONVERT(varchar(10),재직기간월)+'M)' END

			,재직기간년월 =	LEFT(입사일자,4) +'년 '+SUBSTRING(입사일자,5,2)+'월 '+right(입사일자,2)+'일'
							+' ~ '
							+case when /*재직기간년 = 0 AND 재직기간월 = 0 AND */ ISNULL(퇴직일자,'')='' then ' 현 재 까 지' else LEFT(퇴직일자,4) +'년 '+SUBSTRING(퇴직일자,5,2)+'월 '+right(퇴직일자,2)+'일' end 
							+' (기간 '
							+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'월)' ELSE CONVERT(varchar(10),재직기간년)+'년 '+CONVERT(varchar(10),재직기간월)+'월)' END
	FROM	#TMP사원정보 AS A
			
	SELECT 	 재직기간년월
			, 재직기간년월_영문
			, 발급사원소속
			, 발급사원사업단
			, 발급사원지점
	FROM	#TMP사원정보

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
