-- =============================================
-- Author:		김정기
-- Create date: 2020.01.10
-- Description:	계약등록_사업단 업로드
-- 변경사항:	

-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000000','20200210','','',''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000000','20200211','','',''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N'BJ'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회](
	@사업단				VARCHAR(10)		= ''
	, @작업일자			VARCHAR(8)		= ''
	, @모집인사원코드	VARCHAR(10)		= ''
	, @제휴사			VARCHAR(10)		= ''
	, @증권번호			VARCHAR(50)		= ''
	, @비매칭항목		VARCHAR(2)		= ''			

)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	'0' AS 체크
			, M.사업단
			, M.작업일자
			, M.제휴사 AS 보험사코드
			, M.증권번호
			, M.모집사원코드
			, B.사원명 AS 모집사원명
			, M.수금사원코드
			, B.사원명 AS 수금사원명
			, M.계약자
			, M.계약자_생년월일
			, M.계약자_휴대폰
			, M.피보험자
			, M.피보험자_생년월일
			, M.피보험자_휴대폰
			, M.상품명
			, M.계약일자
			, M.보험시작일자
			, M.보험종료일자
			, M.납입보험료
			, M.환산보험료
			, M.수금방법
			, M.이체일자
			, M.납입방법
			, M.납입기간_년납
			, M.납입기간_세납
			, M.계약상태
			, M.계약존재여부
			, M.계약반영여부
			, M.등록사원코드
			, M.등록일자
			, '' AS 신상정보동일
	FROM	계약마스터_GA_신계약업로드 AS M (NOLOCK)
	LEFT OUTER JOIN 
			사원마스터V AS B (NOLOCK)
	ON		M.모집사원코드 = B.사원코드
	LEFT OUTER JOIN 
			F_ORG_TopDown(@사업단) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN 
			사원마스터V AS C (NOLOCK)
	ON		M.수금사원코드 = C.사원코드
	WHERE	M.작업일자		= @작업일자
	AND		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE B.사원코드	END
	=		CASE WHEN @모집인사원코드 = '' THEN '1' ELSE @모집인사원코드 END
	AND		CASE WHEN @제휴사 = '' THEN '1' ELSE M.제휴사 END
	=		CASE WHEN @제휴사 = '' THEN '1' ELSE @제휴사 END
	AND		CASE WHEN @증권번호 = '' THEN '1' ELSE M.증권번호 END
	=		CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호 END		 
	ORDER BY M.제휴사, M.모집사원코드, M.계약일자 DESC
	--ORDER BY DT.순서3, A.제휴사, A.모집사원코드, A.	계약일자 DESC


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END