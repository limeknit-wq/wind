-- =============================================
-- Author:		손혜진
-- Create date: 2018.08.28
-- Description:	보험사민원_엑셀저장

-- SELECT * FROM 리스크_VOC민원
-- truncate table 리스크_VOC민원
-- =============================================
CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_보험사민원_엑셀저장]
  @지급일자			AS VARCHAR(20)	 = ''
, @수금_사용인코드	AS VARCHAR(20)	 = ''
, @보험사명			AS VARCHAR(200) = ''
, @민원인성명		AS VARCHAR(50)	 = ''
, @증권번호			AS VARCHAR(20)	 = ''
, @불완전판매사유	AS VARCHAR(50)	 = ''										
, @등록사원코드		AS VARCHAR(10)	 = ''


AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE	  @MSG					AS VARCHAR(2000)		= ''
			, @n수금_사원번호		AS NVARCHAR(10)		= ''
			, @n수금_본부코드		AS NVARCHAR(10)		= ''
			, @n수금_지사코드		AS NVARCHAR(10)		= ''
			, @n수금_지점코드		AS NVARCHAR(10)		= ''
			, @n수금_사원명			AS NVARCHAR(40)		= ''
			, @n보험사코드			AS NVARCHAR(10)		= ''
			, @n보험시작일_계약일	AS NVARCHAR(8)		= ''
			, @n보종				AS NVARCHAR(10)		= ''
			, @n월보험료_합계보험료	AS NUMERIC(18, 0)	= 0
			, @n납입월분_최종월도	AS NVARCHAR(8)		= ''
			, @n최종납입회차		AS BIGINT			= 0
			, @n기존계약상태		AS NVARCHAR(10)		= ''
			, @n지점입력계약상태	AS NVARCHAR(10)		= ''
			, @n불완전판매사유		AS NVARCHAR(10)		= ''
			, @n기타				AS NVARCHAR(100)	= ''
			, @n계약관리자_본부코드	AS NVARCHAR(10)		= ''
			, @n계약관리자_지사코드	AS NVARCHAR(10)		= ''
			, @n계약관리자_지점코드	AS NVARCHAR(10)		= ''
			, @n계약관리자_사원번호	AS NVARCHAR(10)		= ''
			, @n계약관리자_사원명	AS NVARCHAR(40)		= ''
			, @n모집인_본부코드		AS NVARCHAR(10)		= ''
			, @n모집인_지사코드		AS NVARCHAR(10)		= ''
			, @n모집인_지점코드		AS NVARCHAR(10)		= ''
			, @n모집인_사원번호		AS NVARCHAR(10)		= ''
			, @n모집인_사원명		AS NVARCHAR(40)		= ''
			, @n수금인_본부코드		AS NVARCHAR(10)		= ''
			, @n수금인_지사코드		AS NVARCHAR(10)		= ''
			, @n수금인_지점코드		AS NVARCHAR(10)		= ''
			, @n수금인_사원번호		AS NVARCHAR(10)		= ''
			, @n수금인_사원명		AS NVARCHAR(40)		= ''
	
	set @수금_사용인코드 = replace(rtrim(ltrim(@수금_사용인코드)),' ','');
	if isnull(@수금_사용인코드,'') = '' return

	--SET @증권번호 = REPLACE(@증권번호,'-','');
	SET @지급일자 = REPLACE(REPLACE(REPLACE(@지급일자,'-',''),'.',''),'/','');
	
	SELECT	@n보험사코드 = CD_CODE
	FROM	SY_HRCODE (NOLOCK)
	WHERE	CL_CODE = 'IS01'
	AND		NM_CODE = rtrim(ltrim(@보험사명))

	IF ISNULL(@n보험사코드,'') = ''
	BEGIN
		SET @MSG = '매칭된 보험사코드가 없습니다. 확인 후 다시 업로드하세요. 보험사: '+ISNULL(@보험사명,'');
		RAISERROR(@MSG,16, 1, '', '', '');
		RETURN;
	END

	IF EXISTS (	SELECT 'X'
				FROM	리스크_VOC민원 (NOLOCK)
				WHERE	보험사코드 = @n보험사코드
				AND		증권번호 = @증권번호
	)BEGIN 
		RETURN;
	END

	SELECT	  @n수금_사원번호	= ISNULL(A.사원코드,'')
			, @n수금_본부코드	= ISNULL(B.본부,'')
			, @n수금_지사코드	= ISNULL(B.지사,'')
			, @n수금_지점코드	= ISNULL(B.지점,'')
			, @n수금_사원명		= ISNULL(B.사원명,'')
	FROM	사원_사용인코드 A (NOLOCK)
	INNER JOIN
			사원마스터V B (NOLOCK)
	ON		A.사원코드 = B.사원코드
	WHERE	사용인코드 = @수금_사용인코드
	and		보험사코드 = @n보험사코드
	
	IF ISNULL(@n수금_사원번호,'') = ''
	BEGIN
		SET @MSG = '매칭된 수금사원코드가 없습니다. 확인 후 다시 업로드하세요. 보험사: '+ISNULL(@보험사명,'')+' / 사용인코드: '+ISNULL(@수금_사용인코드,'');
		RAISERROR(@MSG,16, 1, '', '', '')
		RETURN;
	END

	SELECT	@n불완전판매사유 = CD_CODE
	FROM	SY_HRCODE (NOLOCK)
	WHERE	CL_CODE = 'IS1421'
	AND		NM_CODE = @불완전판매사유

	IF ISNULL(@n불완전판매사유,'') = ''
	BEGIN
		SET @MSG = '매칭된 불완전판매사유코드가 없습니다. 확인 후 다시 업로드하세요. 불완전판매사유: '+ISNULL(@불완전판매사유,'');
		RAISERROR(@MSG,16, 1, '', '', '');
		RETURN;
	END

	SELECT	  @n보험시작일_계약일	= ISNULL(REPLACE(계약일자, '-', ''),'')
			, @n보종				= ISNULL(보종코드,'')
			, @n월보험료_합계보험료	= ISNULL(ISNULL(원보험료, 0),0)
			, @n납입월분_최종월도	= ISNULL(REPLACE(최종납입월도, '-', ''),'')
			, @n최종납입회차		= ISNULL(최종납입회차,0)
			, @n기존계약상태		= ISNULL(계약상태,'')
			, @n지점입력계약상태	= ISNULL(계약상태_지사,'')
			, @n기타				= ''
			, @n계약관리자_본부코드	= ISNULL(관리_본부,'')
			, @n계약관리자_지사코드	= ISNULL(관리_지사,'')
			, @n계약관리자_지점코드	= ISNULL(관리_지점,'')
			, @n계약관리자_사원번호	= ISNULL(관리사원코드,'')
			, @n계약관리자_사원명	= ISNULL(관리_사원명,'')
			, @n모집인_본부코드		= ISNULL(모집_본부,'')
			, @n모집인_지사코드		= ISNULL(모집_지사,'')
			, @n모집인_지점코드		= ISNULL(모집_지점,'')
			, @n모집인_사원번호		= ISNULL(모집사원코드,'')
			, @n모집인_사원명		= ISNULL(모집_사원명,'')
			, @n수금인_본부코드		= ISNULL(수금_본부,'')
			, @n수금인_지사코드		= ISNULL(수금_지사,'')
			, @n수금인_지점코드		= ISNULL(수금_지점,'')
			, @n수금인_사원번호		= ISNULL(수금사원코드,'')
			, @n수금인_사원명		= ISNULL(수금_사원명,'')
	FROM	계약마스터V (NOLOCK)
	WHERE	증권번호 = @증권번호
	and		보험사코드 = @n보험사코드

	INSERT INTO	리스크_VOC민원( 
		  접수일자, 수금_사원번호, 수금_본부코드, 수금_지사코드, 수금_지점코드, 수금_사원명
		, 보험사코드, 증권번호, 보험시작일_계약일, 민원인성명, 보종, 월보험료_합계보험료, 납입월분_최종월도
		, 최종납입회차, 기존계약상태, 지점입력계약상태, 불완전판매사유, 수용여부, 기타, 삭제여부
		, 계약관리자_본부코드, 계약관리자_지사코드, 계약관리자_지점코드, 계약관리자_사원번호, 계약관리자_사원명
		, 모집인_본부코드, 모집인_지사코드, 모집인_지점코드, 모집인_사원번호, 모집인_사원명
		, 수금인_본부코드, 수금인_지사코드, 수금인_지점코드, 수금인_사원번호, 수금인_사원명
		, 지급일자, 업로드사용인코드, 등록사원코드, 수정사원코드
	)VALUES ( 		
		  CONVERT(VARCHAR(10),GETDATE(),112), @n수금_사원번호, @n수금_본부코드, @n수금_지사코드, @n수금_지점코드, @n수금_사원명
		, @n보험사코드, @증권번호, @n보험시작일_계약일, @민원인성명, @n보종, @n월보험료_합계보험료, @n납입월분_최종월도
		, @n최종납입회차, @n기존계약상태, @n지점입력계약상태, @n불완전판매사유, 'T', @n기타, 'F'
		, @n계약관리자_본부코드, @n계약관리자_지사코드, @n계약관리자_지점코드, @n계약관리자_사원번호, @n계약관리자_사원명
		, @n모집인_본부코드, @n모집인_지사코드, @n모집인_지점코드, @n모집인_사원번호, @n모집인_사원명
		, @n수금인_본부코드, @n수금인_지사코드, @n수금인_지점코드, @n수금인_사원번호, @n수금인_사원명
		, @지급일자, @수금_사용인코드, @등록사원코드, @등록사원코드
	)

END

