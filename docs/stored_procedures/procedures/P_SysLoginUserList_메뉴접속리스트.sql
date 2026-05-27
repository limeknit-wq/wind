
/*
  설명 : 메뉴접속 사용자 조회
  작업자 : IC,KIM
  작업일 : 2016.09.21
*/
-- P_SysLoginUserList_메뉴접속리스트 '0000000001','20160922','20160923'
CREATE proc [dbo].[P_SysLoginUserList_메뉴접속리스트]
@점포코드    varchar(10)='',
@시작일      varchar(8)='',
@종료일      varchar(8)='',
@사원코드    varchar(10)='',
@사원명      varchar(30)='',
@본사제외    varchar(1)='' 
as

  set nocount on;
   

if (@본사제외 ='T')  -- 본사제외시...

 select b.사원코드,b.사원명,b.사업단명, b.본부명,b.지점명,b.센터명,b.팀명,b.직책,b.권한명,b.조직권한명, convert(varchar(20),a.시스템일자,120) 접속일시,
        d.NM_PROGRAM 메뉴명,d.CD_PROGRAM 메뉴코드
   from SY_MENU_ACCESS_LOG a
       inner join 사원마스터v b on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown_현시점(@점포코드) c on b.직상점포코드 = c.점포코드 
	   left outer join SY_MENU_MST d on a.메뉴코드 = d.CD_PROGRAM

  where convert(varchar(8),a.시스템일자,112) between @시작일 and @종료일
    and b.사원코드 like '%'+@사원코드+'%'
	and b.사원명 like '%'+@사원명+'%' 
	 and b.지점 <> '0000000184'  -- 메가본사
	 and b.사원코드 <> 'admin'
  order by a.시스템일자 desc

else
 
 select b.사원코드,b.사원명,b.사업단명, b.본부명,b.지점명,b.센터명,b.팀명,b.직책,b.권한명,b.조직권한명, convert(varchar(20),a.시스템일자,120) 접속일시,
        d.NM_PROGRAM 메뉴명,d.CD_PROGRAM 메뉴코드
   from SY_MENU_ACCESS_LOG a
       inner join 사원마스터v b on a.사원코드 = b.사원코드 
	   inner join F_ORG_TopDown_현시점(@점포코드) c on b.직상점포코드 = c.점포코드 
	   left outer join SY_MENU_MST d on a.메뉴코드 = d.CD_PROGRAM
  where convert(varchar(8),a.시스템일자,112) between @시작일 and @종료일
    and b.사원코드 like '%'+@사원코드+'%'
	and b.사원명 like '%'+@사원명+'%' 
	and b.사원코드 <> 'admin'
  order by a.시스템일자 desc

