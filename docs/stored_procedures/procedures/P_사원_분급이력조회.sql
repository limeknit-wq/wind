
CREATE proc P_사원_분급이력조회
@구분      varchar(1) ='m',
@점포코드  varchar(10)='',
@업적년월  varchar(6)='' ,
@사원코드  varchar(10)=''
as
 
 set nocount on;

 if @구분 = 'm'
 select a.사원코드, b.사원명, b.재직여부,b.직책,b.본부명,b.지사명,b.지점명,--b.팀명,
        a.구분, a.시작년월, a.종료년월, a.비고
   from 사원_분급이력 a
   inner join 사원마스터v b on a.사원코드 = b.사원코드 
   inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) c on b.직상점포코드 = c.점포코드 
 where @업적년월 between a.시작년월 and a.종료년월
    
 if @구분 = 's'
  select a.사원코드, b.사원명, b.재직여부,b.직책,b.본부명,b.지사명,b.지점명,--b.팀명,
        a.구분, a.시작년월, a.종료년월, a.비고
   from 사원_분급이력 a
   inner join 사원마스터v b on a.사원코드 = b.사원코드  
 where a.사원코드 = @사원코드 
  order by 시작년월 