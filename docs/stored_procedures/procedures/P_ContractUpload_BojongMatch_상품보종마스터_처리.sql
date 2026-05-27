-- =============================================
-- Author:		오종민
-- Create date: 2016.05.19
-- Description:	상품보종마스터 저장 처리
-- =============================================

-- P_ContractUpload_BojongMatch_상품보종마스터_처리 'i','ISR108','스마트저축보험2.2(무배당)_3333','생저','','admin'

CREATE PROCEDURE [dbo].[P_ContractUpload_BojongMatch_상품보종마스터_처리](
	  @구분			varchar(2)		= 'i'
	, @보험사코드	varchar(10)		= ''
	, @상품명		varchar(100)	= ''
	, @보종코드		varchar(10)		= ''
	, @보종상세코드	varchar(10)		= ''
	, @보험사상품코드	varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보종명  varchar(30),
        @상품코드 varchar(30)

 	    select @n보종명 = NM_CODE from SY_HRCODE(nolock) where CL_CODE = 'IS22' and CD_CODE = @보종코드

		if isnull(@보종코드,'')  <> ''
		begin
			update	a
			set		보종코드		= @보종코드
					, 보종명		= @n보종명
					, 보종상세코드	= @보종상세코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
			from	상품보종마스터 a
			where	보험사코드		= @보험사코드
			and		replace(a.상품명,' ','') = replace(@상품명,' ','')

			if @@ROWCOUNT = 0
			begin 		
			 
				-- 상품코드 
				select @상품코드 =  convert(nvarchar(30),convert(numeric,Max(상품코드))+1)   from 상품보종마스터(nolock) 
				 
				insert into 상품보종마스터(보험사코드, 상품명, 상품코드, 보종코드,  보험사상품코드, 등록사원코드, 수정사원코드)
				values(@보험사코드, @상품명, @상품코드, @보종코드, @보험사상품코드, @등록사원코드, @등록사원코드)
		 
		    end
	    end  
END

 