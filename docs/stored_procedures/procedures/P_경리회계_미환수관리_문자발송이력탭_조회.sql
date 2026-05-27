










-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-07-05
-- Description: 경리회계 미환수관리 문자발송이력탭 조회

-- 
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_문자발송이력탭_조회]
@점포코드			AS VARCHAR(10)
,@사원코드			AS VARCHAR(10)
,@발송일자시작		AS VARCHAR(8)
,@발송일자종료		AS VARCHAR(8)



AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT
				HU.본부, HU.본부명, HU.지점, HU.지점명, A.사원코드, HU.사원명, 일련번호, 발송일자, 수신번호, 발신번호, 발송내용, 발송시간
			FROM Pay_미환수_문자발송 A (nolock)
			INNER JOIN 사원마스터V HU ON A.사원코드 = HU.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드) org on hu.직상점포코드	= org.점포코드 
			WHERE 발송일자 BETWEEN @발송일자시작 AND @발송일자종료	
			  AND A.사원코드 LIKE ISNULL(@사원코드,'') + '%'
		END
	
    --P_경리회계_미환수관리_상환안내문_조회 ------------------------------//끝
END


