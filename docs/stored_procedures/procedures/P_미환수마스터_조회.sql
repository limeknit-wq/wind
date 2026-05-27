

CREATE proc [dbo].[P_미환수마스터_조회]
  @구분       char(1) = 's',
  @시작일자   varchar(8) = '',
  @종료일자   varchar(8) = '',
  @본부코드   varchar(20) = '',
  @지사코드   varchar(20) = '',
  @지점코드   varchar(20) = '',
  @팀코드     varchar(20) = '',
  @사원코드   varchar(20) = '' 
as

--본부코드가 공백이면 조회가 안 되도록
if @본부코드 = ''  SELECT @본부코드 ='XXXXX'
   

 if @구분 = '0'   ----------------------------- // 사원별 상세..
 select *
        ,본부코드 as 미환수_본부코드
   from  미환수마스터v
   where 미환수일자 between @시작일자 and @종료일자
   and 본부코드 like @본부코드+'%'
   and 지사코드 like @지사코드+'%'
   and 지점코드 like @지점코드+'%'
   and 팀코드 like @팀코드+'%'
   and 사원코드 like @사원코드+'%'
   order by 미환수일자 desc
 
 if @구분 = '1'  ----------------------------- // 사원별 집계
 select *
   from 미환수마스터2v
  where 미환수일자 between @시작일자 and @종료일자
   and 본부코드 like @본부코드+'%'
   and 지사코드 like @지사코드+'%'
   and 지점코드 like @지점코드+'%'
   and 팀코드 like @팀코드+'%'
   and 사원코드 like @사원코드+'%' 
   order by 미환수일자 desc
