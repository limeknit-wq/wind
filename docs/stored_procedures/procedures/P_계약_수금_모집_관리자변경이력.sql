
/*
 -- 1.계약관리자 변경이력,  수금/모집 
*/
-- P_계약_수금_모집_관리자변경이력 '관리',마감년월,보험사코드,증권번호,이관전_사원코드,이관후_사원코드,이관사유,등록사원코드
CREATE proc [dbo].[P_계약_수금_모집_관리자변경이력] 
@이관구분           nvarchar(10) = '',    -- 수금,모집,관리
@마감년월           varchar(8) = '',
@보험사코드         nvarchar(10) = '',
@증권번호           nvarchar(20) = '',

@이관전_사원코드	nvarchar(10) = '',    
@이관후_사원코드	nvarchar(10) = '',    
 
@이관사유           nvarchar(1000) = '',    
@등록사원코드       nvarchar(10) = ''
as
  set nocount on;
  declare @종료년월  varchar(6)='',
          @이관일자  varchar(8) = convert(varchar(8),getdate(),112)
		   

      if not Exists(select 'x' from 사원마스터 where 사원코드 in (@이관후_사원코드,@이관후_사원코드) ) begin
	    Raiserror(' 사원정보가 없어서, 저장할 수 없습니다...',16, 1, '', '', '')
		return -1
	  end
	  if isnull(@마감년월,'') ='' set @마감년월 =  convert(char(6),DATEADD(month,-1,getdate()),112) 

	   
   set @종료년월 = convert(char(6),DATEADD(month,-1,@마감년월+'01'),112)

    -- /// 이관사원 변경이력 생성
	begin Tran 

	       -- 기자료 변경
            update a
			   set 종료년월  = @종료년월 , 
				   수정사원코드        = @등록사원코드,
				   수정일자            = getdate()
			  from 계약_수금_모집_관리자이력 a
			 where 보험사코드 = @보험사코드 
			   and 증권번호 = @증권번호
			   and 이관구분 = @이관구분 
			   and a.일련번호 = ( select max(일련번호) from 계약_수금_모집_관리자이력 
							       where 보험사코드 = a.보험사코드 
								     and 증권번호   = a.증권번호 
									 and 이관구분   = a.이관구분 									 
							  )
 
         -- 신규자료 등록   
         insert into 계약_수금_모집_관리자이력 (보험사코드, 증권번호, 이관구분,시작년월, 종료년월,이관후_사원코드,이관전_사원코드,
		                                        이관사유,이관일자,등록사원코드,등록일자,수정사원코드,수정일자)
		 select @보험사코드,@증권번호,@이관구분,@마감년월,'999912',@이관후_사원코드,@이관전_사원코드,
			                                     @이관사유,@이관일자,@등록사원코드,getdate(),@등록사원코드,getdate()


          -- select * from 계약_수금_모집_관리자이력 where 증권번호 ='0103289310048'

   if @@ERROR > 0 begin
	 rollback tran
  end
  else begin
	 COMMIT TRAN
  end

   
