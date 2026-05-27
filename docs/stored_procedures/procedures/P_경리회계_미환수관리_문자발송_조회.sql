









-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-06-05
-- Description: 경리회계 미환수관리 문자발송 조회

-- 
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_문자발송_조회]
@사원코드			AS VARCHAR(10)



AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT
				사원코드, 일련번호, 발송일자, 수신번호, 발신번호, 발송내용, 발송시간
			FROM Pay_미환수_문자발송
			WHERE 사원코드	= @사원코드
		END
	
    --P_경리회계_미환수관리_문자발송_조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


