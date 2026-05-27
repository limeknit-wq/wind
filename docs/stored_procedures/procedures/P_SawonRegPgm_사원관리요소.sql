
CREATE proc [dbo].[P_SawonRegPgm_사원관리요소]
@조회구분     varchar(1) = '',
@사원코드     varchar(10)=''
as

set nocount on;

if ( @조회구분 = 'A' ) -- 기타관리요소
    select 사원코드, 구분코드,b.nm_code as 구분명, Fact1,Fact2,Fact3,Fact4,Fact5
                                 ,a.순서, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자, a.일련번호
	 from 사원_기타관리요소 a 
	  inner join sy_hrcode b on a.구분코드 = b.cd_code and b.cl_code = 'HU242'
	where a.사원코드 = @사원코드 

if ( @조회구분 = 'B' )  -- 수수료 요소
	select 사원코드, 구분코드, Fact1,Fact2,Fact3,Fact4,Fact5 --, Fact1_code 
                                 ,a.순서, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자, a.일련번호
  from 사원_수수료계산요소 a 
	 -- inner join sy_hrcode b on a.구분코드 = b.cd_code and b.cl_code = 'HU241'
	where 사원코드 = @사원코드 



	