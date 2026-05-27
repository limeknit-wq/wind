
/*
  설명 : 로그인 사용자 조회
  작업자 : IC,KIM
  작업일 : 2016.09.21
*/
-- P_SysLoginUserList_로그인리스트 '0000000000','20200212','20200212'
CREATE proc [dbo].[P_SysLoginUserList_로그인리스트]
@점포코드    varchar(10)='',
@시작일      varchar(8)='',
@종료일      varchar(8)='',
@사원코드    varchar(10)='',
@사원명      varchar(30)='',
@본사제외    varchar(1)='' 
as

  set nocount on;

if (@본사제외 ='T')  -- 본사제외시...
 select b.사원코드,b.사원명,b.사업단명, b.본부명,b.지점명,b.센터명,b.팀명,b.직책,b.권한명,b.조직권한명, convert(varchar(20),a.dt_regist,120) 접속일시, a.ACCESS_IP IP,a.ACCESS_MAC MAC
   from SY_LOGIN_ACCESS_LOG a
       inner join 사원마스터v b on a.no_emp = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
  where login_dt between @시작일 and @종료일
    and b.사원코드 like '%'+@사원코드+'%'
	and b.사원명 like '%'+@사원명+'%' 
	 and b.지점 <> '0000000184'  -- 메가본사
	 and b.사원코드 <> 'admin'
  order by a.DT_REGIST desc

else
 select b.사원코드,b.사원명,b.사업단명, b.본부명,b.지점명,b.센터명,b.팀명,b.직책,b.권한명,b.조직권한명, convert(varchar(20),a.dt_regist,120) 접속일시, a.ACCESS_IP IP,a.ACCESS_MAC MAC
   from SY_LOGIN_ACCESS_LOG a
       inner join 사원마스터v b on a.no_emp = b.사원코드 
	   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드 
  where login_dt between @시작일 and @종료일
    and b.사원코드 like '%'+@사원코드+'%'
	and b.사원명 like '%'+@사원명+'%' 
	and b.사원코드 <> 'admin'
  order by a.DT_REGIST desc

