-- =============================================
-- Author:		이소연
-- Create date: 2023.09.04
-- Description:	보험사지점코드_본사_조회
-- 변경사항 2024.12.16 최종혁 : 강현미 팀장 요청으로 사업단, 본부, 지점 코드 추가
-- exec [dbo].[P_보험사지점코드_본사_조회] '조회','0000002133','EMM','','',''
-- exec [dbo].[P_보험사지점코드_본사_조회] '조회','0000002512','EMM','','',''
-- exec [dbo].[P_보험사지점코드_본사_조회] '업로드','0000000000','EMM','','T',''
-- =============================================
CREATE PROCEDURE [dbo].[P_보험사지점코드_본사_조회]
(
	@업무구분		VARCHAR(12)		= ''
	,@점포코드		VARCHAR(10)		= ''
	, @조건			VARCHAR(10)		= ''
	, @입력조건		VARCHAR(100)	= ''
	, @폐쇄여부     varchar(1) = '' -- T:유지, F:폐쇄
	, @보험사코드	VARCHAR(10)	= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET @폐쇄여부 = ISNULL(@폐쇄여부,'')

	-- 점포명이 중복된 경우를 위해서 작성됨 --------------------------------------------------------
	DECLARE @점포코드동일갯수 INT = 0
	, @중복확인용_사업단명 VARCHAR(255)
	, @중복확인용_본부명 VARCHAR(255)
	, @중복확인용_지점명 VARCHAR(255)
	, @중복된_점포코드 VARCHAR(255)

	SELECT @중복확인용_사업단명=사업단명,@중복확인용_본부명=본부명,@중복확인용_지점명=지점명 
	FROM 점포마스터V WHERE 점포코드=@점포코드 AND 점포레벨=4

	SELECT @점포코드동일갯수 = COUNT(*) FROM 점포마스터V 
	WHERE 
		점포레벨=4
		AND 사업단명 = @중복확인용_사업단명
		AND 본부명 = @중복확인용_본부명
		AND 지점명 = @중복확인용_지점명
	PRINT CONCAT(@점포코드동일갯수, ', ', @중복확인용_사업단명, ', ', @중복확인용_본부명, ', ', @중복확인용_지점명);

	-- 만약 COUNT가 2면 모든 점포 코드를 @중복된_점포코드
	IF @점포코드동일갯수>=2
	BEGIN
		SELECT @중복된_점포코드 = COALESCE(@중복된_점포코드 + ', ', '') + 점포코드
		FROM 점포마스터V
		WHERE
			점포레벨=4
			AND 사업단명 = @중복확인용_사업단명
			AND 본부명 = @중복확인용_본부명
			AND 지점명 = @중복확인용_지점명
	END
	PRINT @중복된_점포코드

	-----------------------------------------------------------------------------------------


	IF @업무구분 = '조회'
	BEGIN
		SELECT	B.사업단, B.사업단명, B.본부, B.본부명, B.지점, B.지점명
				,dbo.UFN_GET_NMCODE('IS01', a.보험사코드) as 보험사명
				,a.*, b.협회지점번호, CASE WHEN B.사용여부='T' THEN '정상' ELSE '폐쇄' END as 사용여부
				,CASE WHEN B.사용여부='T' THEN '' ELSE 'red' END as 사용여부색상
		FROM	점포_원수사등록지사코드_본사관리 as a
		INNER JOIN 
				F_ORG_TopDown(@점포코드) F  
		ON		a.점포코드 = F.점포코드
		INNER JOIN
				점포마스터V AS B
		ON		A.점포코드 = B.점포코드 AND B.사용여부 LIKE '%' + @폐쇄여부 + '%'
		WHERE (case @조건
				WHEN 'EMM' THEN B.지점명
				WHEN 'CD' THEN A.등록지사코드
			end) LIKE '%'+@입력조건+'%'
		AND	a.보험사코드 LIKE @보험사코드 + '%'
	END


	ELSE IF @업무구분 = '업로드'
	BEGIN
		SELECT
				B.사업단명, B.본부명, B.지점명
				,dbo.UFN_GET_NMCODE('IS01', a.보험사코드) as 보험사명,
				등록지사코드, 관리지점명, 보험사지점명, 관리지점장, a.휴대폰, 담당총무, 연락처, FAX,
				아이디, 패스워드, 인증번호, 설계매니저, a.비고, a.점포코드, a.보험사코드
		FROM	점포_원수사등록지사코드_본사관리 as a
		INNER JOIN 
				F_ORG_TopDown(@점포코드) F  
		ON		a.점포코드 = F.점포코드
		INNER JOIN
				점포마스터V AS B
		ON		A.점포코드 = B.점포코드 AND B.사용여부 LIKE '%' + @폐쇄여부 + '%'
		WHERE (case @조건
				WHEN 'EMM' THEN B.지점명
				WHEN 'CD' THEN A.등록지사코드
			end) LIKE '%'+@입력조건+'%'
		AND	a.보험사코드 LIKE @보험사코드 + '%'
		ORDER BY LEFT(a.보험사코드,4), dbo.UFN_GET_NMCODE('IS01', a.보험사코드)
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END