-- =============================================
-- Author:		오종민
-- Create date: 2016.03.15
-- Description:	계약상태변경 업로드

-- select * from 계약_계약상태업로드 where 작업일자 = '20160317'
-- delete from 계약_계약상태업로드 where 작업일자 = '20160317'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약상태](
	@구분				varchar(2) = 'i'
	, @작업일자			varchar(8) = ''
	, @등록사원코드		varchar(10) = ''

	, @보험사코드		varchar(15) = ''
	, @증권번호			varchar(20) = ''
	, @계약상태			varchar(50) = ''
	, @계약상태변경일자	varchar(10) = ''
	, @계약자명			varchar(30) = ''
	, @계약일자			varchar(10) = ''
	, @상품코드			varchar(20) = ''
	, @상품명			varchar(100) = ''
	, @최종납입월도		varchar(8) = ''
	, @관리사용인코드	varchar(20) = ''
	, @모집사용인코드	varchar(20) = ''
	, @수금사용인코드	varchar(20) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @작업일자			= convert(varchar(8), getdate(), 112)
	select @계약상태변경일자	= isnull(@계약상태변경일자, convert(varchar(8), getdate(), 112))

	select @계약일자			= replace(@계약일자, '-', '')
	select @계약일자			= replace(@계약일자, '/', '')
	select @계약일자			= replace(@계약일자, '.', '')
	select @계약일자			= left(@계약일자, 8)


	if @구분 = 'd'
	begin
		delete	a
		from	계약_계약상태업로드 a
		where	작업일자		= @작업일자
		and		등록사원코드	= @등록사원코드
		and		보험사코드		= @보험사코드
	end -- end of if @구분 = 'd'

	if @구분 = 'i'
	begin
		if isnull(@증권번호, '') <> ''
		begin
			if exists (	select	1
						from	계약_계약상태업로드 (nolock)
						where	작업일자	= @작업일자
						and		보험사코드	= @보험사코드
						and		증권번호	= @증권번호
						and		계약상태	= @계약상태)
			begin
				update	a
				set		계약상태변경일자	= case when isnull(@계약상태변경일자, '') = '' then 계약상태변경일자 else @계약상태변경일자 end
						, 계약자명			= case when isnull(@계약자명, '') = '' then 계약자명 else @계약자명 end
						, 계약일자			= case when isnull(@계약일자, '') = '' then 계약일자 else @계약일자 end
						, 상품코드			= case when isnull(@상품코드, '') = '' then 상품코드 else @상품코드 end
						, 상품명			= case when isnull(@상품명, '') = '' then 상품명 else @상품명 end
						, 최종납입월도		= case when isnull(@최종납입월도, '') = '' then 최종납입월도 else @최종납입월도 end
						, 관리사용인코드	= case when isnull(@관리사용인코드, '') = '' then 관리사용인코드 else @관리사용인코드 end
						, 모집사용인코드	= case when isnull(@모집사용인코드, '') = '' then 모집사용인코드 else @모집사용인코드 end
						, 수금사용인코드	= case when isnull(@수금사용인코드, '') = '' then 수금사용인코드 else @수금사용인코드 end
						, 수정사원코드		= @등록사원코드
						, 수정일자			= getdate()
				from	계약_계약상태업로드 a
				where	작업일자			= @작업일자
				and		보험사코드			= @보험사코드
				and		증권번호			= @증권번호
				and		계약상태			= @계약상태
			end
			else
			begin
				insert into 계약_계약상태업로드(
					작업일자, 보험사코드, 증권번호, 계약상태, 계약상태변경일자
					, 계약자명, 계약일자, 상품코드, 상품명, 최종납입월도
					, 관리사용인코드, 모집사용인코드, 수금사용인코드
					, 등록사원코드, 수정사원코드)
				values(
					@작업일자, @보험사코드, @증권번호, @계약상태, @계약상태변경일자
					, @계약자명, @계약일자, @상품코드, @상품명, @최종납입월도
					, @관리사용인코드, @모집사용인코드, @수금사용인코드
					, @등록사원코드, @등록사원코드)
			end
		end
	end -- end of if @구분 = 'i'
END

