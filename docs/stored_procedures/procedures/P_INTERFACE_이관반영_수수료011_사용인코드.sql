-- 사용인코드 가져오기..
-- 누락건 체크...
/*
select b.사원코드,a.* from INTERFACE_수수료011_사용인코드 a
  left outer join 사원_사용인코드 b(nolock) on a.사용인코드 = b.사용인코드 and b.보험사코드 ='ISR112' 
where 파일명 ='PAY_011_20190711'
and b.사원코드 is null
and b.해촉일자 is not null
*/
  

CREATE proc [dbo].[P_INTERFACE_이관반영_수수료011_사용인코드]
as
 

set nocount on;

declare  
	@작업파일일자   varchar(30) = 'PAY_011_'+ convert(varchar(8), getdate() -1 , 112)   -- 'CON_001_'+'20190616'
	 
   
   if not exists( select 1 from INTERFACE_수수료011_사용인코드 where 파일명 = @작업파일일자 )
      return;


 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_수수료011_사용인코드','Daily',@작업파일일자,'S','start'
   
   -- 1.인터페이스 온거 가져오기


	select b.사원코드,b.사원명, b.주민번호, a.사용인코드,a.위촉일자,a.해촉일자
	  into #tmp_사용인코드
	 from [dbo].[INTERFACE_수수료011_사용인코드] a
	  inner join 사원마스터v b on a.성명 = b.사원명 and left(a.주민번호,7) = left(b.주민번호,7) 
	 where 파일명 = @작업파일일자
  
 -- 2. 없는건 등록
 			
		INSERT INTO	사원_사용인코드( 
					사원코드
					,보험사코드
					,대표코드여부
					,사용인코드
					,위촉일자
					,해촉일자 
	
					, 비고
                    , 업로드_등록일자
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
					) 
		 
		 select a.사원코드, 'ISR112', case when a.해촉일자 ='99991231' then 'Y' else null end as 대표코드여부
		       , a.사용인코드, a.위촉일자, a.해촉일자, 'Met Interface' , convert(varchar(8),getdate(),112)
			   ,'admin',getdate(),'admin',getdate()
		  from 	#tmp_사용인코드 a
		   left outer join 사원_사용인코드 b on a.사용인코드 = b.사용인코드 and b.보험사코드 ='ISR112'
        where b.사용인코드 is null
	

   
 -- job 처리이력 종료
  exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_수수료011_사용인코드','Daily',@작업파일일자,'E','End'	 