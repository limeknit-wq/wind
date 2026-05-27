

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-25>
-- Description:	<Description,,>
-- SELECT * from 사원_의무교육관리 where 직상점포코드 = '0000000001'
-- select top 100 * from 사원마스터v 
-- exec P_사원_의무교육관리_조회 '', '', '0000000001'
-- insert into 사원_의무교육관리(대상년도, 대상분기, 교육과정, 대상사원코드, 담당Mentor, 수료여부, 수료일자) values ('2018', '4', '02', '100817', 'admin', 'Y', '20190125')
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_의무교육관리_저장]
@구분					AS VARCHAR(2)	= ''
, @교육대상자MFS코드	AS VARCHAR(10)	= ''
, @대상년도				AS VARCHAR(4)	= ''
, @대상분기				AS VARCHAR(2)	= ''
, @교육구분				AS VARCHAR(2)	= ''

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'd'
		BEGIN
			DELETE FROM 사원_의무교육관리
			WHERE		대상사원코드		= @교육대상자MFS코드
			AND			대상년도			= @대상년도
			AND			대상분기			= @대상분기
			AND			교육구분			= @교육구분
		END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
