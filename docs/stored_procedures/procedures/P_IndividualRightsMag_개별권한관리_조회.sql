-- =============================================
-- Author:		김정기
-- Create date: 2019.05.05
-- Description:	개별권한관리(CM,OM)

-- exec P_IndividualRightsMag_개별권한관리_조회 'MST','0000000001',''
-- exec P_IndividualRightsMag_개별권한관리_조회 'DT','0000000001','000313'
-- =============================================
CREATE PROCEDURE [dbo].[P_IndividualRightsMag_개별권한관리_조회]
	@구분			VARCHAR(3)	= ''
	, @점포코드		VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분  = 'MST'
	BEGIN
		SELECT DISTINCT
				A.사원명
				, A.권한명
				, A.권한코드
				, A.조직권한코드
				, B.사업단
				, B.사업단명
				, B.본부
				, B.본부명
				, B.지점
				, B.지점명 
				, B.센터
				, B.센터명 
				, B.소속조직명 as 소속
				, B.직책명_new
				, DT.순서3
				, A.사원코드
				, A.직책구분
				--, A.시작년월
				--, A.종료년월
		FROM   SY_멀티권한V AS A
		INNER JOIN 
				사원마스터v AS B (NOLOCK) 
		ON		A.사원코드 = B.사원코드 
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		WHERE	A.사원코드 LIKE @사원코드 + '%'
		ORDER BY DT.순서3
	 END

	 IF @구분 = 'DT'
	 BEGIN
		SELECT	A.일련번호
				, A.사원명
				, A.권한명
				, A.조직권한코드
				, A.사업단명 
				, A.본부명
				, A.지점명
				, A.센터명
				, A.팀명 
			    , A.순서3
				, A.사원코드
				, A.직책구분
				, A.사업단 
				, A.본부
				, A.지점
				, A.센터
				, A.팀
				, A.시작년월
				, A.종료년월
		FROM   SY_멀티권한V AS A
		WHERE	A.사원코드 = @사원코드
		 ORDER BY 순서3
	 END
	 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
