

-- =============================================
-- Author:		김진영
-- Create date: <2019-03-22>
-- Description:	<Description,,>
-- SELECT * from 사원_교육관리 where 직상점포코드 = '0000000001'
-- select * from 사원마스터v where 사원코드 = '000015'
-- delete from 사원_교육관리 
-- exec P_MandatoryEducationMag_교육관리_디테일조회  '0000000658','02'
-- select * from 사원_교육관리_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_MandatoryEducationMag_교육관리_디테일조회]
@점포코드		varchar(20)='',
@교육구분		varchar(2)='',
@기준년월		varchar(6)=''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT 0 AS 선택,a.일련번호, m.본부명, m.지점명,mt.사원명 AS 멘토명, m.Mentor사번 AS 멘토코드, m.사원명, a.사원코드, m.직책, a.교육구분, 
	a.수료일, a.입과일, a.수료여부, a.수료처리일시, a.취소사유, a.교육취소, a.신청일자, a.교육년월
	
	FROM 사원_교육관리 a
	inner join 사원마스터V m on a.사원코드 = m.사원코드
	-- inner join 사원마스터 mt(nolock) on m.Mentor사번 = mt.사원코드 
	INNER JOIN F_ORG_TopDown(@점포코드) c on c.점포코드 = m.직상점포코드
	left outer join 사원마스터 mt(nolock) on m.Mentor사번 = mt.사원코드 
	
	WHERE a.교육구분 = @교육구분
	AND a.교육년월 = @기준년월

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
