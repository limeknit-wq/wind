

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-16>
-- Description:	<Description,,>
-- SELECT 점포코드,* from 사원마스터v where 직상점포코드 = '0000000002'
-- exec P_보수교육대상자관리_조회 '', '', '','','0000000002'
-- =============================================
CREATE PROCEDURE [dbo].[P_보수교육대상자관리_조회]
@대상년월		varchar(6)='',
@사원코드		varchar(10)='',
@조회구분		varchar(20)='',
@수료여부		varchar(2)='',
@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;

	SELECT a.사원코드, a.사원명, a.본부명, a.지점명, a.팀명,d.협회등록일자, CI번호, 보수교육구분, 보수교육시작일, 보수교육종료일, 보수교육종류, 보수교육수료일, 보수교육년월,
	        수료여부, ISNULL(a.말소여부,'N') AS 말소여부, a.직상점포코드 
	FROM 사원_보수교육이력v a(nolock)
	inner join F_ORG_TopDown(@점포코드) c on c.점포코드 = a.직상점포코드
	left outer join 사원_생손보협회등록말소이력 d(nolock) on a.사원코드 = d.사원코드 and a.보수교육구분 = d.협회구분 
	left outer join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드 

	WHERE a.사원코드 LIke @사원코드 + '%'
	    and hu.재직구분 = '001' -- 위촉상태...	    
		AND a.보수교육년월 LIKE @대상년월 +'%'
		AND a.보수교육구분 LIKE @조회구분 +'%'
		AND 수료여부 LIKE @수료여부 +'%'
		 

END
 