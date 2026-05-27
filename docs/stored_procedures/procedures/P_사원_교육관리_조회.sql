

-- =============================================
-- Author:		김진영
-- Create date: <2019-03-22>
-- Description:	<Description,,>
-- SELECT * from 사원_교육관리 where 직상점포코드 = '0000000001'
-- select top 100 * from 사원마스터v 
-- delete from 사원_교육관리 
-- exec P_사원_교육관리_조회 '', '', '0000000001'
-- select * from 사원_교육관리
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_교육관리_조회]
@사원코드		varchar(10)='',
@교육과정		varchar(2)='',
@점포코드		varchar(10)=''
AS
BEGIN

	SET NOCOUNT ON;

	SELECT m.본부명, m.지점명, m.점포코드,COUNT(b.점포코드)AS 수료자, a.교육구분, a.승인일자, a.승인상태
	FROM 사원_교육관리 a
	inner join 사원마스터V m on a.사원코드 = m.사원코드
	INNER JOIN 점포마스터V b ON m.점포코드 = b.점포코드
	inner join F_ORG_TopDown(@점포코드) c on c.점포코드 = m.직상점포코드
	
	WHERE a.사원코드 LIke @사원코드 + '%'
	AND	b.본부 <> '0000000180'
	AND M.사원구분 = '001'
	and M.재직구분 in ('001','003')
	AND CONVERT(VARCHAR(6) ,GETDATE(),112) BETWEEN b.시작년월 AND b.종료년월
	

	GROUP BY m.본부명, m.지점명, m.점포코드,/*count() AS 수료자,*/ a.교육구분, a.승인일자, a.승인상태

END
