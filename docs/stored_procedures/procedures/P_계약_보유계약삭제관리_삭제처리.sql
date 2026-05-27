

 -- P_계약_보유계약삭제관리_삭제처리 1,72,N'LA20184165828000',N'ISR206'



/*
  -- 삭제할 계약 업로드 처리
  2020.02.12
  IC,Kim
  -- exec [dbo].[P_계약_보유계약삭제관리] 'S', '', '', '', '', '', '20200201', '20200213', 'admin'
*/
CREATE proc [dbo].[P_계약_보유계약삭제관리_삭제처리] 
@CHK          varchar(1) = '', 
@일련번호     bigint = 0,
@증권번호     varchar(50) ='',
@보험사코드   varchar(10) ='' 
as
  set nocount on;
   
     
--	 select @매칭_보험사코드 = a.CD_CODE
--	   from SY_HRCODE a where a.NM_CODE = @보험사명 and a.CL_CODE = 'IS01'
--	
--	if (isnull(@매칭_보험사코드,'') = '' ) -- 보험사명오류에 따른 보험사코드 오류
--	begin
--	    SET @MSG = '[' + @보험사명 +  '] 보험사명과 코드가 매칭되지 않습니다.[전산에 문의하세요!]';
--
--			RAISERROR(@MSG,16,-1)
--			RETURN;
--	end 
    

   if ( @CHK = '1' ) begin  --- 삭제 처리

   -- select * from 계약_보유계약삭제관리 a where 

	   if exists(select 'x' from 계약마스터(nolock) where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 )
		  begin
		      
			-- RAISERROR(@증권번호,16,-1)
 			-- RETURN;
			 
			  --delete from 신계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호

			  delete from 계약마스터 where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 
			  delete from 계약상태이력  where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 
			 -- delete from 계약_수금마스터  where 보험사코드 = @보험사코드 and 증권번호 = @증권번호 
       
			  update a set 계약삭제여부 = 'Y' 
			   from 계약_보유계약삭제관리 a
			  where 일련번호 = @일련번호 
			  
		  end
 end 
