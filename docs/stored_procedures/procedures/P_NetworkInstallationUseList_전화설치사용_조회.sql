-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.08
-- Description:	전화설치 사용현황

-- EXEC P_NetworkInstallationUseList_전화설치사용_조회 '0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_NetworkInstallationUseList_전화설치사용_조회]
@점포코드		AS NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	  NW.점포코드
			, CD.본부명
			, CD.지사명
			, CD.지점명

			, NW.보험사지원여부
			, NW.명의
			, NW.인터넷계약통신사
			, NW.인터넷약정기간
			, NW.인터넷잔여기간
			, NW.인터넷월약정금액

			, NW.유선총회선수
			, NW.유선전화번호
			, NW.유선팩스번호
			, NW.유선계약통신사
			, NW.유선월평균사용료

			, NW.인터넷총회선수
			, NW.인터넷전화번호
			, NW.인터넷팩스번호
			, NW.인터넷전화계약통신사
			, NW.인터넷전화월평균사용료

			, NW.비고

	FROM	점포_통신기기						 NW
			INNER JOIN	F_ORG_TopDown(@점포코드) CD ON NW.점포코드 = CD.점포코드

	ORDER BY CD.순서2



END

