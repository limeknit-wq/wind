/*========================================================*/
-- 작성일   :   2016.09.22
-- 작성자   :   IC,KIM
-- 수정자   :   IC,KIM
-- 설명     :   게시판관리 - 사원검색
-- 변경이력 :	
-- 계산방식 :   
-- EXEC P_BoardMaster_p02_사원검색 'NULL','NULL','0000000218'
/*========================================================*/
CREATE proc [dbo].[P_BoardMaster_p02_사원검색]
 @사원코드    nvarchar(10)='',
 @사원명      nvarchar(30)='',
 @점포코드    nvarchar(30)=''
 as

   set nocount on;
   
 if (isnull(@점포코드,'') = '' ) set @점포코드 ='0000000001'
 if (isnull(@사원코드,'') = '' ) set @사원코드 =''
 if (isnull(@사원명,'') = '' )   set @사원명 =''

 select 0 AS CHK,사원코드 NO_EMP,사원명 NM_KORNAME 
   from 사원마스터v a
        inner join dbo.F_ORG_TopDown_현시점(@점포코드) b on a.직상점포코드 = b.점포코드
  where 사원코드 like '%'+@사원코드+'%'
    and 사원명 like '%'+@사원명+'%'

