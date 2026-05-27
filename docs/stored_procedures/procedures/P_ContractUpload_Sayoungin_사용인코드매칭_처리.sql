-- =============================================
-- Author:		IC,Kim
-- Create date: 2019.12.19
-- Description:	사용인코드 매칭 저장 처리
-- =============================================

/*
select * from 사원_사용인코드 where 사용인코드 ='85828800'
select * from 계약마스터 where 증권번호 ='52015922600000'

사용인코드업로드 => 2020-06-08 11:09:48.617
계약업로드 => 2020-06-08 10:32:57.723

P_ContractUpload_Sayoungin_사용인코드매칭_처리

*/

CREATE PROCEDURE [dbo].[P_ContractUpload_Sayoungin_사용인코드매칭_처리](
	  @구분			varchar(2)		= 'i'
	, @보험사코드	varchar(10)		= ''
	, @사용인코드   varchar(50)	= ''
	, @위촉일자		varchar(8)		= ''
	, @사원코드	    varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	 
    declare @MSG        varchar(100),
	        @보험사명   varchar(50),
			@사원명     varchar(50)


	if @구분 = 'a'  -- 기 사용인코드가 등록되어 있는것 먼저 처리.
	begin

	       -- 1. 보험사코드 + 사용인코드 
		   select @사원코드 = Max(사원코드) from 사원_사용인코드 
		     where 보험사코드 = @보험사코드 
			   and 사용인코드 = @사용인코드 

           if isnull(@사원코드, '') = '' 
		   begin
		       select @보험사명 = NM_CODE from SY_HRCODE where CL_CODE ='IS01' and CD_CODE = @보험사코드 

		      /* SET @MSG = '[ 사용인코드등록오류 : << ' + @보험사명 + ':'+@사용인코드+'] 사용인코드가 존재하지 않습니다.. 등록후 진행하세요!!. ';              
				RAISERROR(@MSG,16,-1)
				RETURN;
			*/
		   end
		   else begin

			   -- 2.신계약에 사원코드 셋팅
			   -- select *
				update a set 모집인사원코드 = @사원코드
				  from 신계약마스터 a
				 where 보험사코드 = @보험사코드 
				   and 모집인사용인코드 = @사용인코드 
				   and isnull(모집인사원코드,'') <> @사원코드

			   -- 3. 보유계약 사원코드 셋팅		   
			   -- select *
				  update a set 모집사원코드 = @사원코드   --, 수금사원코드 = @사원코드, 관리사원코드 = @사원코드 
					from 계약마스터 a 
				   where  보험사코드 =@보험사코드
					 and 모집사용인코드 =@사용인코드 
					 and isnull(모집사원코드,'') <> @사원코드
			 
				   update a set  수금사원코드 = @사원코드, 관리사원코드 = @사원코드 
					from 계약마스터 a 
				   where  보험사코드    = @보험사코드
					 and 수금사용인코드 = @사용인코드 
					 and isnull(수금사원코드,'') <> @사원코드
        
				-- 4. 보유계약 업로드 반영
				  update a
					 set 수금인사원코드 = @사원코드 
				   from 계약_장기보유계약업로드 a 
					where 보험사코드       = @보험사코드
					  and 수금인사용인코드 = @사용인코드 
					  and isnull(수금인사원코드,'') <> @사원코드

				  update a
					 set 모집인사원코드 = @사원코드 
				   from 계약_장기보유계약업로드 a 
					where 보험사코드       = @보험사코드
					  and 모집인사용인코드 = @사용인코드 
					  and isnull(모집인사원코드,'') <> @사원코드

		   end

	end

	if (@구분 = 'i' and isnull(@사원코드,'')  <> '')-- 신규로 등록하면서 처리할것...
	begin
	  
		  

		   -- 해당보험사에 살아있는게 있으면,,,, => alert 띄우고... 인사에서 확인후 처리되게....
		   if exists( select * from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 and 해촉일자 = '99991231' ) 
		   begin
		      -- 사원명, 사원코드, 보험사, 사용인코드 정도를 알려준다.
			         select @사원명 = 사원명 from 사원마스터 where 사원코드 = @사원코드 
					 select @보험사명 = NM_CODE from SY_HRCODE where CL_CODE ='IS01' and CD_CODE = @보험사코드 

		             SET @MSG = '[ 사용인코드등록오류 : << ' +@사원명+'('+ @사원코드 +') ' + @보험사명 + ':'+@사용인코드+'] 이미 해당보험사에 등록된 사용인코드가 존재합니다. 사원정보에서 확인하세요. ';              
					 RAISERROR(@MSG,16,-1)
					 RETURN;
		   end
		  
		   
		  if not Exists( select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사용인코드 = @사용인코드 )
		   begin
		   -- 1.사용인코드 신규등록
		    insert into 사원_사용인코드(보험사코드, 사용인코드, 사원코드, 정산점포코드, 위촉일자, 해촉일자, 대표코드여부, 재적산출제외대상여부,비고,등록사원코드,등록일자)
			select @보험사코드, @사용인코드 , @사원코드 , '0000000000', @위촉일자, '99991231','F','F','신계약업로드 반영', @등록사원코드, getdate()
          end


			   -- 2.신계약에 사원코드 셋팅
			   -- select *
				update a set 모집인사원코드 = @사원코드
				  from 신계약마스터 a
				 where 보험사코드 = @보험사코드 and 모집인사용인코드 =@사용인코드 and isnull(모집인사원코드,'') = ''

			   -- 3. 보유계약 사원코드 셋팅		   
			   -- select *
				  update a set 모집사원코드 = @사원코드   --, 수금사원코드 = @사원코드, 관리사원코드 = @사원코드 
					from 계약마스터 a 
				   where  보험사코드 =@보험사코드
					 and 모집사용인코드 =@사용인코드 
					 and isnull(모집사원코드,'') = ''
			 
				   update a set  수금사원코드 = @사원코드, 관리사원코드 = @사원코드 
					from 계약마스터 a 
				   where  보험사코드    = @보험사코드
					 and 수금사용인코드 = @사용인코드 
					 and isnull(수금사원코드,'') = ''
        
				-- 4. 보유계약 업로드 반영
				  update a
					 set 수금인사원코드 = @사원코드 
				   from 계약_장기보유계약업로드 a 
					where 보험사코드       = @보험사코드
					  and 수금인사용인코드 = @사용인코드 
					  and isnull(수금인사원코드,'') = ''

				  update a
					 set 모집인사원코드 = @사원코드 
				   from 계약_장기보유계약업로드 a 
					where 보험사코드       = @보험사코드
					  and 모집인사용인코드 = @사용인코드 
					  and isnull(모집인사원코드,'') = ''


			 
			 /*
			    
       -- TESTing
				select 모집인사원코드,*
				  --  update a set 모집인사원코드 = null
				 from 신계약마스터 a where 보험사코드 ='ISR105' and 모집인사용인코드 ='1302784'

				select 모집사원코드,* 
				  -- update a set 모집사원코드 = null
				from 계약마스터 a where 보험사코드 ='ISR105' and 모집사용인코드 ='1302784'

				select *
				 --  delete
				 from 사원_사용인코드 where 사용인코드 ='1302784'
				 */ 
	 
	end -- end of if @구분 = 'i'
END

  