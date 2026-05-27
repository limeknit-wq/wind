







-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-05
-- Description: 비밀번호찾기 등록사원정보확인

-- 등록된 사용정보가 있으면 문자로 임시비밀번호 발급이 가능하다.
-- ==================================================
CREATE PROCEDURE [dbo].[P_SY_frameLogin_비밀번호찾기_등록사원정보확인]
@사원코드			AS VARCHAR(10)	= ''
,@생년월일			AS VARCHAR(6)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	TOP 1 
			사원코드, 사원명, LEFT(주민번호,6) as 주민번호앞6자리, 휴대폰1, 휴대폰2, 휴대폰3
	FROM	사원마스터V (NOLOCK)
	WHERE	사원코드 = @사원코드
	AND		LEFT(주민번호,6) = @생년월일
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    --P_SY_frameLogin_비밀번호찾기_등록사원정보확인 ------------------------------//끝
END


