-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.15
-- Description:	사원_사용인감관리_조회
-- EXEC 사원_사용인감관리_조회 '0000000000',''
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_사용인감관리_조회]
@점포코드	VARCHAR(10) = ''
,@사원코드	VARCHAR(10) = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	SELECT	  A.관리번호
			, A.사업단고유코드
			, B.채널명  -- 사업단
			, A.사원코드
			, B.사원명
			, A.동의서제출
			, A.인감등록일자
			, A.폐기일자
			, A.폐기사유
			, A.인감파일명
			, CASE WHEN ISNULL(A.용도_은행,'F')	= 'T'	THEN '1' ELSE '0' END AS 용도_은행
			, CASE WHEN ISNULL(A.용도_인사,'F')	= 'T'	THEN '1' ELSE '0' END AS 용도_인사
			, CASE WHEN ISNULL(A.용도_계약,'F')	= 'T'	THEN '1' ELSE '0' END AS 용도_계약
			, CASE WHEN ISNULL(A.용도_대내,'F')	= 'T'	THEN '1' ELSE '0' END AS 용도_대내
			, CASE WHEN ISNULL(A.용도_지배인,'F') = 'T'	THEN '1' ELSE '0' END AS 용도_지배인
			, A.인감종류
			, A.신고처
			, A.비고
			, A.등록사원코드
			, A.등록일자
			, A.수정사원코드
			, A.수정일자
	FROM	사원_사용인감관리 A
	INNER JOIN
			사원마스터V B
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TopDown(@점포코드) ORG
	ON		B.직상점포코드 = ORG.점포코드
	WHERE	A.사원코드 LIKE @사원코드 +'%'
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
