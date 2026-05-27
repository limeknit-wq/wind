-- Type: SQL_SCALAR_FUNCTION

-- 신전산 MegaNet 반영 완료

/*********************************************************************
               수수료 지급율 (사원별) : CJLIFE / 메가부산 사용

-- 1.생성일자: 2017.12.26 (백성흠)
*********************************************************************/
CREATE FUNCTION [dbo].[f_지급_규정정의_CJLIFE_메가부산_백업_20200824]
(
	 @사원코드	 varchar(15)
	,@보험사코드 varchar(10)
	,@보험사구분 varchar(10)	
	,@계약일자	 varchar(10)
	,@상품보종	 varchar(10)
	,@본부코드	 varchar(15)
	,@마감일자	 varchar(10)
)
RETURNS INT
AS
BEGIN
	DECLARE
		 @nSEQ	       INT = 0
		,@n보험사코드  varchar(10) = ''
		,@n상품보종	   varchar(10) = ''


	-- 변수초기화
	if exists(select 'X' from 지급_유지규정_사원 (NOLOCK) where 보험사코드 = @보험사코드 and 사원코드 = @사원코드 and 상품보종 = @상품보종 )
	begin
		select @n보험사코드 = @보험사코드;
	end -- end of if

	-- 규정 존재 유/무 확인
	if not exists(select 'X' from 지급_유지규정_사원 (NOLOCK) where 보험사코드 = @n보험사코드 and 사원코드 = @사원코드)
	begin
		set @nSEQ = 0;

		goto nResult;
	end -- end of if

	-- 사업단별 상품보종 정의
	select @n상품보종 = case when @본부코드 in ('0000000006','0000000010') -- 메가부산,CJLIFE
							 then (case when @상품보종 in ('일반','자동차') 
										then @상품보종 
										else '장기'
								   end)
							 else ''
	                    end;

	-- 수수료규정
	select	@nSEQ = a.SEQ
	from	지급_유지규정_사원 as a (nolock)
	where	@계약일자 between 시작일자 and 종료일자 
	and		보험사코드	= @n보험사코드
	and		상품보종	= @n상품보종
	and		보험사구분	= @보험사구분
	and		사원코드	= @사원코드;

		
	goto nResult;

	-- Return the result of the function
nResult:

	RETURN @nSEQ;

END

