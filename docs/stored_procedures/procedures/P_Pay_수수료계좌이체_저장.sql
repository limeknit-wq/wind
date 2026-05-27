/*
   수수료 계좌이체 자료 수정저장
   ic,Kim
   2017.10.20
    
*/	
 -- P_Pay_수수료계좌이체_저장 'B','201708','','','ADMIN' 
 -- select * from Pay_수수료계좌이체

 CREATE proc [dbo].[P_Pay_수수료계좌이체_저장]
   @구분        varchar(1)='I',
   @업적년월    varchar(6)='',
   @사원코드    varchar(10)='', 
   @보류        varchar(1) = '',  --  '1':보류, '0': 정상
   @등록사원코드 varchar(10) = ''
 as
   set nocount on;
 
  declare @MSG varchar(1000);
   
    /*
	   -- 마감체크..
	   if exists( select 1 from 마감마스터  where 업적년월 = @업적년월 and isnull(송금마감,'F') = 'T' ) 
	   begin
	        SET @MSG = '[' + @업적년월 +  '] 년월의 계좌이체작업이 마감 되었습니다. ';

			RAISERROR(@MSG,16,-1)
			RETURN

	   end
	  */ 	  
  if @구분 = 'I'  -- 수수료 이체 자료생성  -----------------------------------------------------------------------------------------------------

    begin
	 
	       update a set 본사보류 = @보류 ,
		               수정사원코드 = @등록사원코드,
					   수정일자  = getdate()
            from Pay_수수료계좌이체 a
           where 지급년월 = @업적년월 
		     and 사원코드 = @사원코드 


		 
	end
	 
 if @구분 = 'D'	 

		delete  from Pay_수수료계좌이체 where 지급년월 = @업적년월 and 사원코드 = @사원코드 
		 
