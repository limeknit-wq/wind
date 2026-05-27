-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
--  select TOP 100 * FROM 계약마스터
-- exec P_증권번호팝업_조회 '', 'ISR103', '', '20181212', '99991231'
--  =============================================
CREATE PROCEDURE [dbo].[P_증권번호팝업_조회]
	@사원코드		varchar(10)=''
	,@보험사코드	varchar(50)=''
	,@증권번호		varchar(50)=''
	,@조회시작일	varchar(8)=''
	,@조회종료일	varchar(8)=''
AS   
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    select 수금사원코드 AS 사원코드, 보험사코드, 보험사명, 증권번호, 상품명,계약자명,계약일자, A.사원명, 
	보종코드, 최종납입회차, 실보험료, 모집사원코드 AS 모집인, 계약상태
	from 계약마스터v
	inner join 사원마스터 A on A.사원코드 = 수금사원코드 
	where 수금사원코드 like @사원코드+'%'
	and 보험사코드 like @보험사코드+'%' 
	and 증권번호 like @증권번호+'%'
	and 계약일자 between @조회시작일 and @조회종료일

	ORDER BY 계약일자 desc

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
