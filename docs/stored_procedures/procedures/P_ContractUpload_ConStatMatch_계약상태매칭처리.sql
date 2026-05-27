-- =============================================
-- Author:		IC,Kim
-- Create date: 2019.12.19
-- Description:	계약상태 매칭 저장 처리

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_ConStatMatch_계약상태매칭처리]( 
	  @보험사코드	     varchar(10)	= ''
	, @계약상태_원수사   varchar(100)	= ''
	, @계약상태		     varchar(10)	= '' 
	, @계약상세상태      varchar(20)    = '' 
	, @등록사원코드    	 varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	  
    if (isnull(@계약상태,'') ='') begin 

			RAISERROR('계약상태값이 없습니다, 먼저 계약상태를 선택하세요.',16,-1)
			RETURN -1;
	end
	 
	  
		if not Exists( select 'x' from 계약_계약상태값관리 where 보험사코드 = @보험사코드 and 구분 ='계약' and 원수사계약상태 = RTRIM(LTRIM(@계약상태_원수사)) )
		begin 
		   
					INSERT INTO 계약_계약상태값관리( 
								 보험사코드
								, 구분
								, 원수사계약상태 
								, 계약상태
								, 계약상세
								, 비고								
								, 담당자
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
							 ) VALUES ( 
								 @보험사코드
								, '계약'
								, RTRIM(LTRIM(@계약상태_원수사))
								, @계약상태
								, RIGHT(@계약상세상태,2)
								, '계약업로드시 등록'
								, @등록사원코드
								, @등록사원코드
								, GETDATE()
								, @등록사원코드
								, GETDATE()
							 ) 

				  
		end 
END

  