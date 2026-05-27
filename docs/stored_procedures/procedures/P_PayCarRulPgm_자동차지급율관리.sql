/*
    - 자동차수수료 지급율관리(성과)
	- IC,KIM
	- 2016.12.17
*/
--  exec P_PayCarRulPgm_자동차지급율관리 's','201610'
--  exec P_PayCarRulPgm_자동차지급율관리 'h','','ISR209'
--  exec P_PayCarRulPgm_자동차지급율관리 'i','J01','K8',0,'201501','999912','500000','0.0123','0.0011',0,0,0,'23','2000',0,'rtests',2,'120006' 
 
 CREATE proc [dbo].[P_PayCarRulPgm_자동차지급율관리]
   @GBN					   nvarchar(1) = '', 
   @업적년월               nvarchar(6) ='',
   @보험사코드             nvarchar(10)='',
   @일련번호               int=0,

   @시작년월               nvarchar(6)='',
   @종료년월               nvarchar(6)='',   
   
   @비사업용성과율_일반    numeric(6,4)=  0,
   @비사업용성과율_공동    numeric(6,4) = 0,
   @사업용성과율_일반      numeric(6,4) = 0,
   @사업용성과율_공동      numeric(6,4) = 0,   
   @비고                   nvarchar(300) ='',
   @등록사원코드           nvarchar(10)='' 
   
as
set nocount on
  
  if @GBN= 'i' and exists(select 'x' from IS_자동차수수료지급율 where 보험사코드 = @보험사코드 and 일련번호 = @일련번호 )
     set @GBN = 'u'
	  

  if (@GBN = 's') 	  
      select * from IS_자동차수수료지급율  where @업적년월 between 시작년월 and 종료년월 
	  
  if (@GBN = 'h')  -- 이력 상세..	  
      select b.NM_CODE as 보험사명,c.사원명,a.* from IS_자동차수수료지급율 a
	     inner join SY_HRCODE b on a.보험사코드 = b.CD_CODE and b.CL_CODE='IS01'
		 left outer join 사원마스터 c on a.수정사원코드 = c.사원코드 
	    where 보험사코드 = @보험사코드 order by 시작년월 desc 


  if (@GBN = 'i') begin
     
		   -- /// 기존거 날짜변경하고..
		   update a
			  set a.종료년월 = convert(char(6),DATEADD(month,-1,@시작년월+'01'),112)
			 from IS_자동차수수료지급율 a
			where a.보험사코드 = @보험사코드 
			  and a.일련번호 = ( select max(일련번호) from IS_자동차수수료지급율 
								  where 보험사코드 = a.보험사코드)

		   -- 신규들어오는거 등록.
			 insert into IS_자동차수수료지급율 (
			  보험사코드         
			 ,시작년월           
			 ,종료년월        
			 ,비사업용성과율_일반
			 ,비사업용성과율_공동
			 ,사업용성과율_일반  
			 ,사업용성과율_공동  
			 ,비고               
			 ,등록사원코드  
			 ,등록일자
			 ,수정사원코드
			 ,수정일자     
			 )
			 select 
			  @보험사코드         
			 ,@시작년월           
			 ,@종료년월         
			 ,@비사업용성과율_일반
			 ,@비사업용성과율_공동
			 ,@사업용성과율_일반  
			 ,@사업용성과율_공동  
			 ,@비고               
			 ,@등록사원코드  
			 ,getdate()
			 ,@등록사원코드
			 ,getdate()     

  end
   

  if (@GBN = 'u') begin  --수정
    
		 update IS_자동차수수료지급율 
			set        
			  시작년월            = @시작년월           
			, 종료년월            = @종료년월  
			, 비사업용성과율_일반 = @비사업용성과율_일반
			, 비사업용성과율_공동 = @비사업용성과율_공동
			, 사업용성과율_일반   = @사업용성과율_일반  
			, 사업용성과율_공동   = @사업용성과율_공동  
			, 비고                = @비고               
			,수정사원코드         = @등록사원코드  
			,수정일자             = getdate()

		   where 보험사코드 = @보험사코드 

			 and 일련번호 = @일련번호
  end

  if (@GBN='d') begin  -- 삭제
        
	    delete from IS_자동차수수료지급율 where 보험사코드 = @보험사코드  and 일련번호 = @일련번호 

  end


