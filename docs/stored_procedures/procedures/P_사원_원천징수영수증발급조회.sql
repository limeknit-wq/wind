
create proc [dbo].[P_사원_원천징수영수증발급조회]
@시작일자     varchar(8) = '',
@종료일자     varchar(8) = '',
@점포코드     varchar(10) = '',
@사원코드     varchar(10) = '',
@발급상태     varchar(10) = ''
as 
  set nocount on;
   

   select a.*,b.사원명,c.본부명, c.지사명, c.지점명,c.팀명
     from 사원_원천징수영수증발급 a 
      inner join 사원마스터 b on a.사원코드 = b.사원코드 
      left outer join F_ORG_TopDown_현시점(@점포코드) c on b.직상점포 = c.점포코드 
    where a.신청일자 between @시작일자 and @종료일자
	  and c.점포코드 like case when @점포코드='0000000001' then '' else @점포코드 end +'%'
	  and a.사원코드 like @사원코드 +'%'
	  and a.발급상태 like @발급상태 +'%'
 
