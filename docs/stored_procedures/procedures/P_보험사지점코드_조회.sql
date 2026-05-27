-- =============================================
-- Author:		박지영
-- Create date: 2020.02.27
-- Description:	보험사지점코드_조회
-- exec [dbo].[P_보험사지점코드_조회] '0000000000','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_보험사지점코드_조회]
(
	@점포코드		VARCHAR(10)		= ''
	, @조건			VARCHAR(10)		= ''
	, @입력조건		VARCHAR(100)	= ''
	, @폐쇄여부     varchar(1) = ''
	, @보험사코드	VARCHAR(10)	= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	set @폐쇄여부 = isnull(@폐쇄여부,'')

	SELECT	B.사업단명, B.본부명, B.지점명
			,dbo.UFN_GET_NMCODE('IS01', a.보험사코드) as 보험사명
			,a.*, b.협회지점번호, case when B.사용여부='T' then '정상' else '폐쇄' end as 사용여부
			,case when B.사용여부='T' then '' else 'red' end as 사용여부색상
	FROM	점포_원수사등록지사코드 as a
	INNER JOIN 
			F_ORG_TopDown(@점포코드) F  
	on		a.점포코드 = F.점포코드
	INNER JOIN
			점포마스터V AS B
	ON		A.점포코드 = B.점포코드 and B.사용여부 like '%'+@폐쇄여부+'%'
	WHERE (case @조건
				WHEN 'EMM' THEN B.지점명
				WHEN 'CD' THEN A.등록지사코드
			end) LIKE '%'+@입력조건+'%'
	AND	a.보험사코드 LIKE @보험사코드 + '%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end
