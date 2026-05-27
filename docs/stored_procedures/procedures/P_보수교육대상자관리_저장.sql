

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-16>
-- Description:	<Description,,>
-- select * from 사원_보수교육이력v
-- SELECT 점포코드,* from 사원마스터v where 직상점포코드 = '0000000002'
-- exec P_보수교육대상자관리_조회 '', '', '','','0000000002'
-- =============================================
CREATE PROCEDURE [dbo].[P_보수교육대상자관리_저장]
@보수교육구분		varchar(10)='',
@사원코드			varchar(10)='',
@보수교육종류 		varchar(2)='',
@보수교육수료일		varchar(8)='',
@보수교육시작일		varchar(8)='',
@CI번호				varchar(20)='',
@수료여부			varchar(1)='',
@말소여부			varchar(1)=''
AS
BEGIN

	SET NOCOUNT ON;

	UPDATE 사원_보수교육이력

	SET			보수교육종류		= @보수교육종류
			,	보수교육수료일		= @보수교육수료일
			,	CI번호				= @CI번호
			,   보수교육이수여부    = (case when isdate(@보수교육수료일) = 1 then 'Y' else 'N' end) 
			,   말소여부		    = @말소여부
			
	WHERE		사원코드			= @사원코드
	AND			보수교육구분		= @보수교육구분
	AND			보수교육시작일		= @보수교육시작일


	


END
