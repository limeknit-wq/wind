-- =============================================
-- Author:		김정기
-- Create date: 2019.04.26
-- Description:	계약해지통보관리_위촉계약해지통보서


-- exec P_ContCancelNoticeMag_위촉계약해지통보서 '201907', '001131'


-- =============================================
CREATE PROCEDURE [dbo].[P_ContCancelNoticeMag_위촉계약해지통보서]
	 @기준년월		VARCHAR(6) = ''
	, @사원코드		VARCHAR(10)	= ''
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
	FROM	SY_HRCODE 
	WHERE CL_CODE = 'HU210' AND CD_CODE = '01'

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	SELECT	A.사원코드							
			, B.사원명
			, B.본부명
			, B.지점명
			, B.주민번호
			, B.위촉일자
			--, C.사용인코드 AS MFS_CODE
			, A.사원코드 AS MFS_CODE
			, A.해촉예정일
			, A.소명일
			, @법인명 AS 법인명
			, @대표명 AS 대표명
			, @소재지주소+' '+@법인명 AS 법인_주소
			, ISNULL(B.현주소우편번호,'')+' '+ISNULL(B.현주소1,'')+' '+ISNULL(B.현주소2,'')+' '+B.사원명 AS 수신자_주소
			, D.STR_RELATION1 AS 계약조항
	INTO	#사원_계약해지통보결과
	FROM	사원_계약해지통보 AS A
	INNER JOIN 
			사원마스터v AS B 
	ON		A.사원코드 = B.사원코드
	--INNER JOIN
	--		사원_사용인코드 AS C
	--ON		A.사원코드  = C.사원코드
	--AND		C.보험사코드 = 'ISR112'
	--AND		C.해촉일자 = '99991231'
	LEFT OUTER JOIN
			SY_HRCODE AS D
	ON		A.해지통보사유 = D.CD_CODE
	AND		D.CL_CODE = 'HU126'
	WHERE	A.기준년월		= @기준년월
	AND		A.사원코드		= @사원코드

	select * from #사원_계약해지통보결과

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
END