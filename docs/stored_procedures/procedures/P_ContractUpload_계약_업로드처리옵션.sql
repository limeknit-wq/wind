-- =============================================
-- Author:		오종민
-- Create date: 2016.05.12
-- Description:	계약 업로드 처리 옵션

-- select * from 계약_업로드처리옵션
-- exec P_ContractUpload_계약_업로드처리옵션 's', '수금', '1', '제거', 'ISR114'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약_업로드처리옵션](
	@구분				varchar(1)		= 's'
	, @업로드구분		varchar(30)		= ''
	, @계약구분			varchar(10)		= ''
	, @처리구분			varchar(10)		= ''
	, @보험사코드		varchar(10)		= ''
	, @컬럼명			varchar(100)	= ''
	, @일련번호			numeric(18, 0)	= 0
	, @사용여부			varchar(2)		= ''
	, @제거유형			varchar(10)		= ''
	, @제거공식			varchar(10)		= ''
	, @제거값			varchar(200)	= ''
	, @자릿수구분		varchar(10)		= ''
	, @자릿수앞뒤구분	varchar(2)		= ''
	, @자릿수			int				= 0
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n계약구분	varchar(20)

	 if @계약구분 = '정산'  -- 신계약 접수/정산 => 접수로 통일해서 사용. 5/26
	   set @계약구분 = '접수'

	select @n계약구분 = case when isnull(@계약구분, '') = '' then '%%' else '%' + @계약구분 + '%' end


	if @구분 = 's'
	begin
		select	업로드구분, 계약구분, 처리구분, 보험사코드, 컬럼명, 일련번호, 사용여부, 제거유형, 제거공식, 제거값, 자릿수구분, 자릿수앞뒤구분, 자릿수
		from	계약_업로드처리옵션
		where	업로드구분 = @업로드구분
		and		계약구분 like @n계약구분
		and		처리구분 = @처리구분
		and		보험사코드 = @보험사코드
		order by 제거유형 desc
	end -- end of if @처리구분 = 's'

	if @구분 = 'i'
	begin
		update	a
		set		사용여부			= @사용여부
				, 제거유형			= @제거유형
				, 제거공식			= @제거공식
				, 제거값			= @제거값
				, 자릿수구분		= @자릿수구분
				, 자릿수앞뒤구분	= @자릿수앞뒤구분
				, 자릿수			= @자릿수
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	계약_업로드처리옵션 a
		where	업로드구분	= @업로드구분
		and		계약구분	= @계약구분
		and		처리구분	= @처리구분
		and		보험사코드	= @보험사코드
		and		컬럼명		= @컬럼명
		and		일련번호	= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into 계약_업로드처리옵션(업로드구분, 계약구분, 처리구분, 보험사코드, 컬럼명, 사용여부, 제거유형, 제거공식, 제거값, 자릿수구분, 자릿수앞뒤구분, 자릿수, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @처리구분, @보험사코드, @컬럼명, @사용여부, @제거유형, @제거공식, @제거값, @자릿수구분, @자릿수앞뒤구분, @자릿수, @등록사원코드, @등록사원코드)
		end
	end -- end of if @처리구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_업로드처리옵션 a
		where	업로드구분	= @업로드구분
		and		계약구분	= @계약구분
		and		처리구분	= @처리구분
		and		보험사코드	= @보험사코드
		and		컬럼명		= @컬럼명
		and		일련번호	= @일련번호
	end -- end of if @처리구분 = 'd'
END

