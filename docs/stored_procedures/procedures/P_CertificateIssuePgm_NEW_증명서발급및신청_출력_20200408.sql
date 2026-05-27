-- =============================================
-- Author:		김정기
-- Create date: 2020-03-06
-- Description:	증명서발급및신청

--update a
--set		신청및승인상태 = '04'
--		,발행여부 = 'F'
--		,발급용도 = '발급용도'
--		,발급수신처 = '제출처'
--		,비고 = '비고'
----0select *
--from	사원_증명서발급신청 as a
--where	문서번호 = '202003060003'

--	select 실제생일,* from 사원마스터V_상세 where 사원코드 = 'M430504'
--	
--	select 생년월일,* from 사원_상세1 where 사원코드 = 'M020480'
--	select 생년,* from 사원_상세2 where 사원코드 = 'M430504'

--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력 'C105','202003100006'
--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력_20200408 'C201','M99-202004-0011'

--	EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_출력 'C103','M99-202004-0007'

--	select 직책코드,직책,* from 사원마스터V_상세 where 사원코드 = 'M020480'

-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_NEW_증명서발급및신청_출력_20200408]
	@증명서코드		VARCHAR(4)	= ''
	,@문서번호		VARCHAR(20)	= ''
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
		,@영문_소재지주소	VARCHAR(100) = ''
		,@영문_대표전화		VARCHAR(50) = ''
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

	--회사정보2 가져오기
	SELECT	@영문_법인명		= LTRIM(RTRIM(STR_RELATION2))
			,@영문_대표명		= LTRIM(RTRIM(STR_RELATION3))
			,@영문_소재지주소	= LTRIM(RTRIM(STR_RELATION4))
			,@영문_대표전화		= LTRIM(RTRIM(STR_RELATION5))		   
	FROM	SY_HRCODE WHERE CL_CODE = 'HU211' AND CD_CODE = '01'

	--담당자정보 가져오기
	SELECT	@담당자번호 = STR_RELATION2
	FROM	SY_HRCODE WHERE CL_CODE = 'SY06' AND CD_CODE <> '*' AND CD_CODE = @증명서코드

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	--현재월 영문으로 변환
	SET	@현재_영문월 = CASE WHEN @현재월 = '01' THEN 'January'
							WHEN @현재월 = '02' THEN 'February'
							WHEN @현재월 = '03' THEN 'March'
							WHEN @현재월 = '04' THEN 'April'
							WHEN @현재월 = '05' THEN 'May'
							WHEN @현재월 = '06' THEN 'June'
							WHEN @현재월 = '07' THEN 'July'
							WHEN @현재월 = '08' THEN 'August'
							WHEN @현재월 = '09' THEN 'September'
							WHEN @현재월 = '10' THEN 'October'
							WHEN @현재월 = '11' THEN 'November'
							WHEN @현재월 = '12' THEN 'December'
							ELSE @현재월 END

	--사원정보 추출
    SELECT	A.발급대상사번
			, A.발급대상성명
			, B.사원명_영문 AS 발급대상성명_영문
			, DBO.F_주민번호포맷(A.발급대상주민번호,'N') AS 발급대상주민번호
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, B.협회지점번호
			, B.협회신고명
			, CASE  WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') = '' AND ISNULL(B.지점명,'') = '' AND ISNULL(B.센터명,'') = '' AND ISNULL(B.팀명,'') = '' THEN B.사업단명
					WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') = '' AND ISNULL(B.센터명,'') = '' AND ISNULL(B.팀명,'') = '' THEN B.사업단명
					WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') <> '' AND ISNULL(B.센터명,'') = '' AND ISNULL(B.팀명,'') = '' THEN B.사업단명+' . '+B.지점명
					WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') <> '' AND ISNULL(B.센터명,'') <> '' AND ISNULL(B.팀명,'') = '' THEN B.사업단명+' . '+B.지점명
					WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') <> '' AND ISNULL(B.센터명,'') = '' AND ISNULL(B.팀명,'') <> '' THEN B.사업단명+' . '+B.지점명
					WHEN ISNULL(B.사업단명,'') <> '' AND ISNULL(B.본부명,'') <> '' AND ISNULL(B.지점명,'') <> '' AND ISNULL(B.센터명,'') <> '' AND ISNULL(B.팀명,'') <> '' THEN B.사업단명+' . '+B.지점명
					END  AS 소속
			, B.점포명_영문명 AS 소속영문명
			, B.직책 AS 직급
			, B.직책+' ( '+G.STR_RELATION7+' )' AS 직급_영문명
			, ISNULL(B.입사일자,'') AS 입사일자
			, CASE WHEN ISNULL(B.퇴직일자,'') = '' THEN @현재일자 ELSE ISNULL(B.퇴직일자,'') END AS 퇴직일자
			, dbo.F_재직기간_년월구하기('YY',A.발급대상입사일자,A.발급대상퇴사일자) AS 재직기간년
			, dbo.F_재직기간_년월구하기('MM',A.발급대상입사일자,A.발급대상퇴사일자) AS 재직기간월
			, CONVERT(VARCHAR(200), '') AS 재직기간년월
			, CONVERT(VARCHAR(200), '') AS 재직기간년월_영문
			
			, A.발급용도
			, A.발급수신처 AS 제출처

			, @사업자등록번호	AS 사업자등록번호
			, @법인명			AS 법인명
			, @영문_법인명		AS 법인명_영문
			, @대표명			AS 대표명
			, @영문_대표명		AS 대표명_영문
			, @소재지주소		AS 소재지주소
			, @영문_소재지주소	AS 소재지주소_영문
			, @대표전화			AS 대표전화
			, @영문_대표전화	AS 대표전화_영문
			, @FAX				AS FAX
			, @도메인			AS 도메인
			, @담당자번호		AS 담당자번호

			, @현재년+' 년   '+@현재월+' 월   '+@현재일+' 일'		AS 현재_년월일
			, @현재_영문월+'. '+@현재일+'. '+@현재년+'.'	AS 현재_년월일_영문

			, A.문서번호
			, (CASE WHEN ISNULL(E.사고명,'') = ''		THEN '해당없음' ELSE E.사고명 END)		AS 사고명
			, (CASE WHEN ISNULL(E.사고시작일,'') = ''	THEN '' ELSE E.사고시작일 END)	AS 사고시작일
			, (CASE WHEN ISNULL(E.사고종료일,'') = ''	THEN '' ELSE E.사고종료일 END)	AS 사고종료일
			, (CASE WHEN ISNULL(E.제재사항,'') = ''		THEN '' ELSE F.NM_CODE END)	AS 제재사항
			, (CASE WHEN ISNULL(E.제재일자,'') = ''		THEN '' ELSE E.제재일자 END)	AS 제재일자
			, (CASE WHEN ISNULL(E.비고,'') = ''			THEN '' ELSE E.비고 END)		AS 비고
			, (CASE WHEN ISNULL(사고명,'') = '해당없음'		
				   THEN '' 
				   ELSE LEFT(E.사고시작일,4) +'년 '+SUBSTRING(E.사고시작일,5,2)+'월 '+right(E.사고시작일,2)+'일'
						+' ~ '
						+LEFT(E.사고종료일,4) +'년 '+SUBSTRING(E.사고종료일,5,2)+'월 '+right(E.사고종료일,2)+'일'
			   END) AS 사고기간
			--, I.STR_RELATION1+' '+RIGHT(B.생년월일,2)+', '+LEFT(B.생년월일,4) AS 생년월일
			, CASE SUBSTRING(A.발급대상주민번호,7,1)	WHEN '1' THEN I.STR_RELATION1+' '+SUBSTRING(A.발급대상주민번호,5,2)+', '+'19'+LEFT(A.발급대상주민번호,2)
														WHEN '2' THEN I.STR_RELATION1+' '+SUBSTRING(A.발급대상주민번호,5,2)+', '+'19'+LEFT(A.발급대상주민번호,2)
														WHEN '3' THEN I.STR_RELATION1+' '+SUBSTRING(A.발급대상주민번호,5,2)+', '+'20'+LEFT(A.발급대상주민번호,2)  
														WHEN '4' THEN I.STR_RELATION1+' '+SUBSTRING(A.발급대상주민번호,5,2)+', '+'20'+LEFT(A.발급대상주민번호,2)  
														END AS 생년월일
			--, E.사고명
			--, E.사고시작일
			--, E.사고종료일
			--, E.제재사항
			--, E.제재일자
			--, E.비고
	INTO	#TMP사원정보 -- drop table #TMP사원정보
	FROM	사원_증명서발급신청 AS A
	INNER JOIN
			사원마스터V_상세 AS B
	ON		A.발급대상사번 = B.사원코드
	LEFT OUTER JOIN 
			사원_상벌	AS E
	ON		A.발급대상사번 = E.사원코드 
	AND		E.제재일자 = (SELECT MAX(제재일자) FROM 사원_상벌 WHERE 사원코드 = 발급대상사번 GROUP BY 사원코드)
	LEFT OUTER JOIN 
			SY_HRCODE AS F
	ON		E.제재사항 = F.CD_CODE 
	AND		F.CL_CODE = 'HU205'
	LEFT OUTER JOIN 
			SY_HRCODE AS G
	ON		B.직책코드 = G.CD_CODE 
	AND		G.CL_CODE = 'IS10'
	LEFT OUTER JOIN
			점포마스터 AS H
	ON		B.사업단 = H.사업단
	LEFT OUTER JOIN --생년월일로 월 영어로 표현할때 필요함, 하지만 주민번호 짤라서진행
			SY_HRCODE AS I
	ON		SUBSTRING(A.발급대상주민번호,3,2) = I.STR_RELATION2 
	AND		I.CL_CODE = 'IS99'
	WHERE	A.문서번호 = @문서번호
	


	
	----주민번호로 생년월일 영어로 표현로직
	--UPDATE	A
	--SET		생년월일 = CASE WHEN SUBSTRING(발급대상주민번호,8,1) IN ('1','2') THEN SUBSTRING(발급대상주민번호,2,2)+' '+RIGHT(발급대상주민번호,2)+', '+'19'+LEFT(발급대상주민번호,2)  
	--						ELSE SUBSTRING(발급대상주민번호,2,2)+' '+RIGHT(발급대상주민번호,2)+', '+'20'+LEFT(발급대상주민번호,2)  
	--						END
	--FROM	#TMP사원정보 AS A
	
	-------------------특정 증명서 재직기간-------------------------
	IF @증명서코드 IN ('C101','C105','C201') -- 재직증명서, 위촉증명서
	BEGIN

		UPDATE	A
		SET		재직기간년월_영문 =	I.STR_RELATION1+' '+RIGHT(A.입사일자,2)+', '+LEFT(A.입사일자,4)
								+' ~ '
								+' Present'
								+' ('
								+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'M)' ELSE CONVERT(varchar(10),재직기간년)+'Y '+CONVERT(varchar(10),재직기간월)+'M)' END
				,재직기간년월 =	LEFT(입사일자,4) +'년 '+SUBSTRING(입사일자,5,2)+'월 '+right(입사일자,2)+'일'
								+' ~ '
								+' 현 재 까 지'
								+' (기간 '
								+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'월)' ELSE CONVERT(varchar(10),재직기간년)+'년 '+CONVERT(varchar(10),재직기간월)+'월)' END
		FROM	#TMP사원정보 AS A
		LEFT OUTER JOIN 
				SY_HRCODE AS I
		ON		SUBSTRING(입사일자,5,2) = I.STR_RELATION2
		AND		I.CL_CODE = 'IS99'

	END ELSE
	BEGIN

		UPDATE	A
		SET		재직기간년월_영문 =	LEFT(입사일자,4) +'Y '+SUBSTRING(입사일자,5,2)+'M '+right(입사일자,2)+'D'
								+' ~ '
								+LEFT(퇴직일자,4) +'Y '+SUBSTRING(퇴직일자,5,2)+'M '+right(퇴직일자,2)+'D'
								+' ('
								+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'M)' ELSE CONVERT(varchar(10),재직기간년)+'Y '+CONVERT(varchar(10),재직기간월)+'M)' END
				,재직기간년월 =	LEFT(입사일자,4) +'년 '+SUBSTRING(입사일자,5,2)+'월 '+right(입사일자,2)+'일'
								+' ~ '
								+LEFT(퇴직일자,4) +'년 '+SUBSTRING(퇴직일자,5,2)+'월 '+right(퇴직일자,2)+'일'
								+' (기간 '
								+CASE WHEN 재직기간년 < 1 THEN CONVERT(varchar(10), 재직기간월)+'월)' ELSE CONVERT(varchar(10),재직기간년)+'년 '+CONVERT(varchar(10),재직기간월)+'월)' END
		FROM	#TMP사원정보 AS A
	END
	-------------------특정 증명서 재직기간-------------------------

	SELECT 	발급대상사번
			,발급대상성명
			,발급대상성명_영문
			,발급대상주민번호
			,사업단명
			,본부명
			,지점명
			,센터명
			,팀명
			,협회지점번호
			,협회신고명
			,소속
			,소속영문명
			,직급
			,직급_영문명
			,입사일자
			,퇴직일자
			,재직기간년
			,재직기간월
			,재직기간년월
			,재직기간년월_영문
			,발급용도
			,제출처
			,사업자등록번호
			,법인명
			,법인명_영문
			,대표명
			,대표명_영문
			,소재지주소
			,소재지주소_영문
			,대표전화
			,대표전화_영문
			,FAX
			,도메인
			,담당자번호
			,현재_년월일
			,현재_년월일_영문
			,사고명
			,사고시작일
			,사고종료일
			,사고기간
			,제재사항
			,제재일자
			,비고
			,문서번호
			,생년월일
	FROM	#TMP사원정보 AS A



END
