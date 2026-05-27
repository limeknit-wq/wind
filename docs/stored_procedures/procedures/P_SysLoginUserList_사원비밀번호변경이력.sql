-- =============================================
-- Author:		유정목
-- Create date: 2023-09-04
-- Description:	사원비밀번호 변경이력 조회

-- EXEC P_SysLoginUserList_사원비밀번호변경이력 '0000000008', '20230906', '20230906', 'M613030', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SysLoginUserList_사원비밀번호변경이력](
	@점포코드		VARCHAR(10) = ''
	,@시작일		VARCHAR(8)  = ''
	,@종료일		VARCHAR(8)  = ''
	,@사원코드		VARCHAR(10) = ''
	,@사원명		VARCHAR(30) = ''
	,@본사제외		VARCHAR(1)  = '' 
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @점포레벨	VARCHAR(10)
	SELECT @점포레벨 = 점포레벨 FROM 점포마스터v WHERE 점포코드 = @점포코드

	IF (@본사제외 = 'T')  -- 본사제외

	SELECT	a.사원코드, a.사원명, a.사업단, a.사업단명, a.본부, a.본부명,
			a.지점, a.지점명, a.센터, a.센터명, a.팀, a.팀명, a.직책코드, a.직책명, 
			a.직급코드_new, a.직급명_new, a.직책코드_new, a.직책명_new,
			a.권한코드, a.권한명, a.조직권한코드, a.조직권한명, a.조직권한레벨, 
			CONVERT(VARCHAR(20), 변경일시, 120) AS 변경일시, 
			a.IP, a.변경구분, a.접속시도횟수
	FROM	SY_LOGIN_PASS_CHANGE_LOG a
	WHERE	(CASE	WHEN @점포레벨 = '4' THEN a.지점
					WHEN @점포레벨 = '2' THEN a.본부
					WHEN @점포레벨 = '1' THEN a.사업단
					WHEN @점포레벨 = '0' THEN '0000000000'
			END) =  @점포코드
		AND CONVERT(VARCHAR(8), a.변경일시, 112) BETWEEN @시작일 AND @종료일
		AND a.사원코드 LIKE '%' + @사원코드 + '%'
		AND a.사원명 LIKE '%' + @사원명 + '%'
		AND a.지점 <> '0000000184'  -- 메가본사
		AND a.사원코드 <> 'admin'
	ORDER BY a.변경일시 DESC

	ELSE

	SELECT	a.사원코드, a.사원명, a.사업단, a.사업단명, a.본부, a.본부명,
			a.지점, a.지점명, a.센터, a.센터명, a.팀, a.팀명, a.직책코드, a.직책명, 
			a.직급코드_new, a.직급명_new, a.직책코드_new, a.직책명_new,
			a.권한코드, a.권한명, a.조직권한코드, a.조직권한명, a.조직권한레벨, 
			CONVERT(VARCHAR(20), 변경일시, 120) AS 변경일시, 
			a.IP, a.변경구분, a.접속시도횟수
	FROM	SY_LOGIN_PASS_CHANGE_LOG a
	WHERE	(CASE	WHEN @점포레벨 = '4' THEN a.지점
					WHEN @점포레벨 = '2' THEN a.본부
					WHEN @점포레벨 = '1' THEN a.사업단
					WHEN @점포레벨 = '0' THEN '0000000000'
			END) =  @점포코드
		AND CONVERT(VARCHAR(8), a.변경일시, 112) BETWEEN @시작일 AND @종료일
		AND a.사원코드 LIKE '%' + @사원코드 + '%'
		AND a.사원명 LIKE '%' + @사원명 + '%' 
		AND a.사원코드 <> 'admin'
	ORDER BY a.변경일시 DESC
END
