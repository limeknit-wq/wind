
/*
  설명 : Mobile 로그인 사용자 조회
  작업자 : IC,KIM
  작업일 : 2016.09.21
*/
-- P_SysLoginUserList_모바일로그인 '0000000001','20170922','20180922'
CREATE proc [dbo].[P_SysLoginUserList_모바일로그인]
@점포코드    varchar(10)='',
@시작일      varchar(8)='',
@종료일      varchar(8)='',
@사원코드    varchar(10)='',
@사원명      varchar(30)='' 
as

  set nocount on;
 
  
select b.사원명,a.userid 사원코드, b.본부명,'' 지사명,b.지점명,b.팀명,a.device_model 모델명, device_platform 플랫폼, device_version 버전, 
       case when login_info='1' then '로그인' else '로그아웃' end 로그인상태, convert(varchar(20),a.AUDIT_DTM,120)  로그인시간 
  from m_userinfo_device a
   inner join 사원마스터v b on a.userid = b.사원코드  
   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
 where a.userid not in ('admin')
   and convert(varchar(8),AUDIT_DTM,112) between @시작일 and @종료일
   and a.userid like @사원코드+'%'
   and b.사원명 like '%'+@사원명+'%' 
order by a.AUDIT_DTM desc