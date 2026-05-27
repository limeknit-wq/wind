-- =============================================
-- Author:		김정기
-- Create date: 2020.01.10
-- Description:	계약등록_사업단 업로드
-- 변경사항:	

-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000000','20200210','','',''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000000','20200211','','',''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N''
-- exec P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_조회 '0000000006',N'20200115',N'',N'',N'',N'BJ'

-- exec P_NewReceiptionJisa_계약마스터_신계약_간편등록_조회 N'0000000000',N'20200201',N'20200214'

-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionJisa_계약마스터_신계약_간편등록_조회](
	@점포코드				VARCHAR(10)		= ''
	, @계약시작일자			VARCHAR(8)		= ''
	, @계약종료일자			VARCHAR(8)		= ''
		

)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	'0' AS 체크
			, M.제휴사 AS 보험사코드
			, M.증권번호
			, M.모집사원코드
			, B.사원명 AS 모집사원명
			, M.수금사원코드
			, B.사원명 AS 수금사원명
			, M.계약자
			, M.계약자주민번호 AS 계약자_생년월일
			, M.계약자휴대폰 AS 계약자_휴대폰
			, M.피보험자
			, M.피보험자주민번호 AS 피보험자_생년월일
			, M.피보험자휴대폰 AS 피보험자_휴대폰
			, M.상품코드
			, M.상품명
			, M.계약일자
			, M.개시일자 AS 보험시작일자
			, M.만기일자 AS 보험종료일자
			, M.납입보험료
			, M.환산보험료
			, M.수금방법
			, M.이체일자
			, M.납입방법
			, CASE WHEN M.납입구분 = '년납' THEN ISNULL(M.납입기간,0) ELSE '' END  AS 납입기간_년납
			, CASE WHEN M.납입구분 = '세납' THEN ISNULL(M.납입기간,0) ELSE '' END AS 납입기간_세납
			, M.계약상태
			--, M.계약존재여부
			--, M.계약반영여부
			, '' AS 신상정보동일
			, M.비고
	FROM	계약마스터_GA AS M (NOLOCK)
	LEFT OUTER JOIN 
			사원마스터V AS B (NOLOCK)
	ON		M.모집사원코드 = B.사원코드
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN 
			사원마스터V AS C (NOLOCK)
	ON		M.수금사원코드 = C.사원코드
	WHERE	M.계약일자 between  @계약시작일자 and @계약종료일자	 
	AND		ISNULL(M.간편등록일자,'') <> ''
	ORDER BY M.제휴사, M.모집사원코드, M.계약일자 DESC
	--ORDER BY DT.순서3, A.제휴사, A.모집사원코드, A.	계약일자 DESC


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END