
 -- 신전산 MegaNet 반영 완료

CREATE proc [dbo].[P_수수료적립_사원_조회]
  @구분       varchar(1)  = 's',
  @시작일자   varchar(8)  = '',
  @종료일자   varchar(8)  = '',
  @본부코드   varchar(10) = '',
  @지사코드   varchar(10) = '',
  @지점코드   varchar(10) = '',
  @팀코드     varchar(10) = '',
  @사원코드   varchar(10) = '' 
as

 if @구분 = '0'   ----------------------------- // 사원별 상세..
 select * from  수수료적립v
   where 적립일자 between @시작일자 and @종료일자
   and 본부코드 like @본부코드+'%'
   and 지사코드 like @지사코드+'%'
   and 지점코드 like @지점코드+'%'
   and 팀코드 like @팀코드+'%'
   and 사원코드 like @사원코드+'%'
   order by 적립일자 desc
   
 
 if @구분 = '1'  ----------------------------- // 사원별 집계
 select 사원코드,사원명,적립구분,본부명,지사명,지점명,팀명,count(*) 건수, sum(금액) 금액 
   from 수수료적립v 
  where 적립일자 between @시작일자 and @종료일자
   and 본부코드 like @본부코드+'%'
   and 지사코드 like @지사코드+'%'
   and 지점코드 like @지점코드+'%'
   and 팀코드 like @팀코드+'%'
   and 사원코드 like @사원코드+'%'
   group by 사원코드,사원명, 적립구분,본부명,지사명,지점명,팀명
   

      
