

-- =============================================
-- Author:		김진영
-- Create date: <2019-01-25>
-- Description:	<Description,,>
-- SELECT * from 사원_의무교육관리 where 직상점포코드 = '0000000001'
-- select top 100 * from 사원마스터v 
-- delete from 사원_의무교육관리 
-- exec P_사원_의무교육관리_조회 '', '', '0000000001'
-- insert into 사원_의무교육관리(대상년도, 대상분기, 교육과정, 대상사원코드, 담당Mentor, 수료여부, 수료일자) values ('2018', '4', '02', '000106', 'admin', 'Y', '20190125')
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_의무교육관리_조회]
@사원코드		varchar(10)='',
@교육과정		varchar(2)='',
@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;

	SELECT m.본부명, m.지점명, m.직책, m.사원명, 담당Mentor AS 담당MentorMFS코드, 대상사원코드 AS 교육대상자MFS코드, 수료여부, 수료일자, 대상년도, 대상분기, 교육과정, m2.사원명 AS 담당Mentor성명, m.성별, m.본부 as 본부코드, m.지점 as 지점코드
	FROM 사원_의무교육관리 a
	inner join 사원마스터V m on a.대상사원코드 = m.사원코드
	left outer join 사원마스터V m2 on a.담당Mentor = m2.사원코드
	inner join F_ORG_TopDown(@점포코드) c on c.점포코드 = m.직상점포코드
	
	WHERE 대상사원코드 LIke @사원코드 + '%'
		AND a.교육과정 LIKE @교육과정 + '%'





END
