-- Type: SQL_TABLE_VALUED_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2016.04.15
-- Description:	사원과 현시점 조직 조회
-- =============================================
CREATE FUNCTION [dbo].[F_ORG_사원_현시점](	
	@점포코드	varchar(10)
)
RETURNS @ORG_사원 TABLE(
	사원코드		varchar(10)
	, 사원명		varchar(50)
	, 사업단		varchar(10)
	, 사업단명		varchar(50)
	, 본부			varchar(10)
	, 본부명		varchar(50)
	--, 지사			varchar(10)
	--, 지사명		varchar(50)
	, 지점			varchar(10)
	, 지점명		varchar(50)
	, 팀			varchar(10)
	, 팀명			varchar(50)
	, 순서			bigint
)
AS
BEGIN
	insert	into @ORG_사원(사원코드, 사원명, 사업단, 사업단명,본부, 본부명,  지점, 지점명, 팀, 팀명, 순서)
	select	a.사원코드, a.사원명, a.사업단, a.사업단명,a.본부, a.본부명, a.지점, a.지점명, a.팀, a.팀명, b.순서1
	from	사원마스터v as a
			inner join F_ORG_TopDown_현시점(@점포코드) as b
			on a.직상점포코드 = b.점포코드
	RETURN
END
