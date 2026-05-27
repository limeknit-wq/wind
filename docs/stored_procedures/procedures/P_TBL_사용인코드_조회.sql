/*
  -- 업로드 후,,,, 처리
  -- 사용인코드 조회
  처리구분 => Y:매칭, N:비매칭, Z:인사미반영, K:전체

  IC,Kim
  2020.01.20

  P_TBL_사용인코드_조회 'Z','0000000000','','','','','20200101','20200131',''
*/
CREATE proc [dbo].[P_TBL_사용인코드_조회]
 @구분              varchar(2)  = '',   -- Y:매칭, N:비매칭, Z:인사미반영, K:전체
 @점포코드          varchar(10) = '',
 @보험사코드        varchar(10) = '',
 @사원코드          varchar(10) = '',
 @사용인코드        varchar(30) = '',
 @오류코드          varchar(10) = '', 
 @작업시작일자      varchar(8)  = '',
 @작업종료일자      varchar(8)  = '',
 @재직구분          varchar(10) = ''
 as

   set nocount on;

   declare @작업처리상태 varchar(1) = @구분
    
   if (@구분 = 'N') set @작업처리상태 = ''

   -- 매칭 : 'Y' 
   if (@구분 in ( 'Y', 'N' )) begin
       
			select 작업일자,사원코드,보험사명,사용인코드,이름,생년월일,주민번호,위촉일자,해촉일자,입사일,   
			      a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명,직책명 직책,(case when 작업처리상태 ='Y' then '매칭' else '비매칭' end) 처리상태, 
			      소속명,작업로그, '0' CHK , a.사업단코드, a.본부코드, a.지점코드,a.센터코드, a.팀코드,재직구분,사용인코드반영여부,SNO ,오류코드명  
			from  TBL_사용인코드_업로드2V a (nolock)
			  inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
			where isnull(사원코드,'') like @사원코드+'%'   
              and isnull(사용인코드,'') like @사용인코드+'%'  
			  and isnull(오류코드,'') like @오류코드+'%'  
			  and isnull(작업처리상태,'') = @작업처리상태
              and 보험사코드 like @보험사코드+'%' 
              and 작업일자 between @작업시작일자 and @작업종료일자
			  and 재직구분 like @재직구분+'%'  
			 order by 사원코드,이름,생년월일,보험사명 

   end 

   -- 인사미반영 
   if (@구분 in ( 'Z' )) begin

     	select 작업일자,사원코드,보험사명,사용인코드,이름,생년월일,주민번호,위촉일자,해촉일자,입사일,   
			      a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명,직책명 직책,(case when 작업처리상태 ='Y' then '매칭' else '비매칭' end) 처리상태, 
			      소속명,작업로그, '0' CHK , a.사업단코드, a.본부코드, a.지점코드,a.센터코드, a.팀코드,재직구분,사용인코드반영여부,SNO ,오류코드명  
			from  TBL_사용인코드_업로드2V a (nolock)
			  inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
			where isnull(사원코드,'') like @사원코드+'%'   
              and isnull(사용인코드,'') like @사용인코드+'%'  
			  and isnull(오류코드,'') like @오류코드+'%'  
			  and 작업처리상태 = 'Y' 
			  and 사용인코드반영여부 = 'N' 
              and 보험사코드 like @보험사코드+'%' 
              and 작업일자 between @작업시작일자 and @작업종료일자
			  and 재직구분 like @재직구분+'%'  
			 order by 사원코드,이름,생년월일,보험사명 

	end 

	-- 전체
   if (@구분 in ( 'K' )) begin 

           select 작업일자,사원코드,보험사명,사용인코드,이름,생년월일,주민번호,위촉일자,해촉일자,입사일,   
			      a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명,직책명 직책,(case when 작업처리상태 ='Y' then '매칭' else '비매칭' end) 처리상태, 
			      소속명,작업로그, '0' CHK , a.사업단코드, a.본부코드, a.지점코드,a.센터코드, a.팀코드,재직구분,사용인코드반영여부,SNO ,오류코드명  
			from  TBL_사용인코드_업로드2V a (nolock)
			  inner join F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
			where isnull(사원코드,'') like @사원코드+'%'   
              and isnull(사용인코드,'') like @사용인코드+'%'  
			  and isnull(오류코드,'') like @오류코드+'%'   
              and 보험사코드 like @보험사코드+'%' 
              and 작업일자 between @작업시작일자 and @작업종료일자
			  and 재직구분 like @재직구분+'%'  
			 order by 사원코드,이름,생년월일,보험사명  

   end