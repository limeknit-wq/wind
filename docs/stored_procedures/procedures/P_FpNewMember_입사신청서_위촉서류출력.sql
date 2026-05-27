-- =============================================
-- Author:		김정기
-- Create date: 2020.03.16
-- Description:	위촉서류출력_리포트

-- exec P_FpNewMember_입사신청서_위촉서류출력  'M218313'
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewMember_입사신청서_위촉서류출력]
	@사원코드 VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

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
		,@대리점등록번호	VARCHAR(50) = ''
		,@사업장관리번호	VARCHAR(50) = ''
		,@담당자번호		VARCHAR(15) = ''
        
        ,@사업단코드              VARCHAR(15) = ''
        ,@전자서명_관리사사원코드 VARCHAR(15) = ''
        ,@전자서명_FC             VARCHAR(MAX) = ''
        ,@전자서명_관리자         VARCHAR(MAX) = ''
		,@전자서명_관리자명         VARCHAR(100) = ''
		,@관리자사업단명			varchar(100) = ''
		,@관리자본부명				varchar(100) = ''
		,@관리자지점명				varchar(100) = ''
		,@관리자생년월일			varchar(10) = ''
		,@관리자주민번호			varchar(15) = ''
		,@전자서명완료일자			varchar(10) = ''
		,@전자서명여부				varchar(1) = 'N'



	--회사정보 가져오기
	SELECT	@사업자등록번호	= LTRIM(RTRIM(STR_RELATION1))
		   ,@법인명			= LTRIM(RTRIM(STR_RELATION2))
		   ,@대표명			= LTRIM(RTRIM(STR_RELATION3))
		   ,@소재지주소		= LTRIM(RTRIM(STR_RELATION4))
		   ,@대표전화		= LTRIM(RTRIM(STR_RELATION5))
		   ,@FAX			= LTRIM(RTRIM(STR_RELATION6))
	 	   ,@도메인			= LTRIM(RTRIM(STR_RELATION7))
		   ,@대리점등록번호	= LTRIM(RTRIM(STR_RELATION8))
		   ,@사업장관리번호	= LTRIM(RTRIM(STR_RELATION9))
	FROM	SY_HRCODE WHERE CL_CODE = 'HU210' AND CD_CODE = '01'

    -- 2021-05-18, 전자서명 추가 ---------------------------------------
    SET @사업단코드 = '' -- 사업단 확인
    SELECT  @사업단코드 = A.사업단
    FROM    사원마스터V AS A (NOLOCK)
    WHERE   사원코드 = @사원코드

    SET @전자서명_FC = '' -- 본인서명

    SELECT  @전자서명_FC = A.전자서명_파일_BASE64
            ,@전자서명_관리사사원코드 = A.지점장사번
			,@전자서명완료일자 = 전자서명_등록일자
			,@전자서명여부 = 'Y'
    FROM    전자서명 AS A (NOLOCK)
    WHERE   A.사원코드 = @사원코드
    AND     A.사업단코드 = @사업단코드
    AND     A.일련번호 = (
                            SELECT  MAX(S1.일련번호)
                            FROM    전자서명 S1 (NOLOCK)
                            WHERE   S1.사원코드 = A.사원코드
                            AND     S1.사업단코드 = A.사업단코드
                         )

    SET @전자서명_관리자 = '' -- 관리자서명
    SELECT  @전자서명_관리자 = 전자서명_파일_BASE64
    FROM    전자서명 AS A (NOLOCK)
    WHERE   A.사원코드 = @전자서명_관리사사원코드
    AND     A.사업단코드 = @사업단코드
    AND     A.일련번호 = (
                            SELECT  MAX(S1.일련번호)
                            FROM    전자서명 S1 (NOLOCK)
                            WHERE   S1.사원코드 = A.사원코드
                            AND     S1.사업단코드 = A.사업단코드
                         )

	select	@관리자사업단명 = 사업단명
			,@관리자본부명 = 본부명
			,@관리자지점명 = 지점명
			,@관리자생년월일 = 실제생일
			,@전자서명_관리자명 = 사원명
			,@관리자주민번호 = 주민번호
	from	사원마스터v (nolock)
	where	사원코드 = @전자서명_관리사사원코드
    ----------------------------------------------------------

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

	SELECT	  A.사원코드
			, LEFT(A.주민번호, 6)+' - '+RIGHT(A.주민번호, 7) AS 주민번호
			, A.사원명
			, A.사원명_한자
			, A.사원명_영문
			, A.회사코드
			, A.회사명
			, A.직상점포
			, A.직상점포코드
			, A.사업단
			, A.사업단명
			, A.본부
			, A.본부명
			, A.지점
			, A.지점명
			, A.센터
			, A.센터명
			, A.팀
			, A.팀명
			, A.직책
			, A.직책코드			
			, A.입사일자
			, A.퇴직일자
			, A.사원구분
			, A.재직구분
			, A.재직구분명
			, A.재직상세
			, A.이메일
			, A.현주소1
			, A.현주소2
			, A.현주소우편번호
			, A.전화번호
			, A.휴대폰1+' - '+A.휴대폰2+' - '+A.휴대폰3 AS 휴대폰
			, A.휴대폰1
			, A.휴대폰2
			, A.휴대폰3
			, A.도입자사원코드
			, B.사원명			AS 도입자사원명
			, @사업자등록번호	AS 사업자등록번호
			, @법인명			AS 법인명
			, @대표명			AS 대표명
			, @소재지주소		AS 소재지주소
			, @대표전화			AS 대표전화
			, @FAX				AS FAX
			, @도메인			AS 도메인
			, @대리점등록번호	AS 대리점등록번호
			, @사업장관리번호	AS 사업장관리번호
			, @담당자번호		AS 담당자번호
			
			--, @현재년+' 년   '+@현재월+' 월   '+@현재일+' 일'		AS 현재_년월일
			, case when isnull(@전자서명완료일자,'') = '' then convert(varchar(2),getdate(),112)+'      년         월         일'
				   else left(@전자서명완료일자,4)+'    년   '+substring(@전자서명완료일자,5,2)+'    월   '+right(@전자서명완료일자,2)+'    일' end	AS 현재_년월일
			, @현재_영문월+'. '+@현재일+'. '+@현재년+'.'	AS 현재_년월일_영문
			, case when isnull(@전자서명완료일자,'') = '' then '' else substring(@전자서명완료일자,3,2) end	AS 현재_년
			, case when isnull(@전자서명완료일자,'') = '' then '' else substring(@전자서명완료일자,5,2) end	AS 현재_월
			, case when isnull(@전자서명완료일자,'') = '' then '' else right(@전자서명완료일자,2) end	AS 현재_일

			, CASE  WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') = ''  AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''	AND ISNULL(A.팀명,'') = '' THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') = ''  AND ISNULL(A.센터명,'') = ''	AND ISNULL(A.팀명,'') = '' THEN A.사업단명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''	AND ISNULL(A.팀명,'') = '' THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> ''	AND ISNULL(A.팀명,'') = '' THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') = ''	AND ISNULL(A.팀명,'') <> '' THEN A.사업단명+' . '+A.지점명
					WHEN ISNULL(A.사업단명,'') <> '' AND ISNULL(A.본부명,'') <> '' AND ISNULL(A.지점명,'') <> '' AND ISNULL(A.센터명,'') <> ''	AND ISNULL(A.팀명,'') <> '' THEN A.사업단명+' . '+A.지점명
					END  AS 소속

			, CASE WHEN ISNULL(A.본부장명,'') = '' THEN '( '+E.점포명+' ) 지점장' ELSE '( '+D.점포명+' ) 본부장' END AS 관리자소속명
			--, CASE WHEN ISNULL(A.본부장명,'') = '' THEN A.지점장명 ELSE A.본부장명 END AS 관리자명
			, @전자서명_관리자명 AS 관리자명
			, A.실제생일
			, K.계좌번호 
			, K.은행코드 AS 은행 
			, L.NM_CODE AS 은행명 
			, K.예금주 
			, K.비고 AS 계좌비고
			, ISNULL(A.사진,'') AS 인사사진명
            ,isnull(@전자서명_FC,'') AS 전자서명_FC
            ,@전자서명_관리자 AS 전자서명_관리자
			,@관리자사업단명	as 관리자사업단명
			,@관리자본부명		as 관리자본부명	
			,@관리자지점명		as 관리자지점명	
			, CASE WHEN @전자서명여부 = 'Y' THEN 'Y' ELSE 'N' END AS 전자서명여부
			, CASE  WHEN ISNULL(@관리자사업단명,'') <> '' AND ISNULL(@관리자본부명,'') <> '' AND ISNULL(@관리자지점명,'') <> ''  THEN @관리자사업단명+' . '+@관리자지점명
					ELSE @관리자사업단명
					END  AS 관리자소속
			,@관리자주민번호 as 관리자주민번호
	FROM	사원마스터V AS A(nolock)
	LEFT OUTER JOIN 
			사원마스터 AS B(nolock)
	ON		A.도입자사원코드 = B.사원코드
    --INNER JOIN 
	--		사원점포변경이력_시점별V AS C
	--ON		A.사원코드 = C.사원코드    -- 사원조직변경이력
	--AND		CONVERT(varchar(8),getdate(),112) between C.시작년월 and C.종료년월
	--LEFT OUTER JOIN 
	--		점포_수수료지사장이력 AS SA
	--ON		C.채널 = SA.점포코드 
	--AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN SA.시작년월 AND SA.종료년월 
	--AND		SA.구분 = 'SA' 
	--LEFT OUTER JOIN 
	--		점포_수수료지사장이력 AS RM
	--ON		C.본부 = RM.점포코드 
	--AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN RM.시작년월 AND RM.종료년월 
	--AND		RM.구분 = 'EP'	
	LEFT OUTER JOIN 사원마스터 AS RM (nolock)  ON A.본부장사번 = RM.사원코드
	LEFT OUTER JOIN 사원마스터 AS MP (nolock) ON A.지점장사번 = MP.사원코드
	LEFT OUTER JOIN 점포마스터 AS D  (nolock) ON RM.직상점포 = D.점포코드
	LEFT OUTER JOIN 점포마스터 AS E  (nolock) ON MP.직상점포 = E.점포코드
	LEFT OUTER JOIN 사원_계좌정보 AS K ON A.사원코드 = K.사원코드 AND K.종료일자 = '99991231'
	LEFT OUTER JOIN SY_HRCODE AS L (nolock)  ON  L.CL_CODE = 'SY24' AND K.은행코드 = L.CD_CODE
	WHERE	A.사원코드 = @사원코드



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
