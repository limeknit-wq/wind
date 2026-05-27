-- =============================================
-- Author:		오종민
-- Create date: 2016.03.10
-- Description:	계약_수금마스터

-- select * from 계약_수금업로드 where 작업일자 like '201603%'
-- delete from 계약_수금업로드 where 작업일자 like '201603%'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_개별처리_bak](
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @보험사코드		varchar(15)		= ''
	, @증권번호			varchar(20)		= ''
	, @납입회차			int				= 0
	, @일련번호			int				= 0
	, @수금반영일자		varchar(10)		= ''
	, @수금인사용인		varchar(20)		= ''
	, @계약자명			varchar(30)		= ''
	, @보험료			numeric(18, 0)	= 0
	, @입금보험료		numeric(18, 0)	= 0
	, @최종월도			varchar(8)		= ''
	, @최종입금일		varchar(10)		= ''
	, @수금방법			varchar(50)		= ''
	, @이체일자			varchar(10)		= ''
	, @원수사계약상태	varchar(20)		= ''
	, @계약일자			varchar(10)		= ''
	, @소멸일자			varchar(10)		= ''
	, @계약자연락처		varchar(15)		= ''
	, @납입방법			varchar(10)		= ''
	, @등록사원코드		varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n월차			numeric(18, 0)
		, @n수금상태	varchar(20)
		, @n계약상태	varchar(20)

	select @납입회차		= isnull(@납입회차, 0)
	select @보험료			= isnull(@보험료, 0)
	select @입금보험료		= isnull(@입금보험료, 0)
	select @이체일자		= replace(@이체일자, '일', '') + '일'
	select @계약자명		= rtrim(ltrim(@계약자명))

	select @수금반영일자	= replace(@수금반영일자, '-', '')
	select @수금반영일자	= replace(@수금반영일자, '/', '')
	select @수금반영일자	= replace(@수금반영일자, '.', '')
	select @수금반영일자	= left(@수금반영일자, 8)

	select @최종월도		= replace(@최종월도, '-', '')
	select @최종월도		= replace(@최종월도, '/', '')
	select @최종월도		= replace(@최종월도, '.', '')
	select @최종월도		= left(@최종월도, 6)

	select @최종입금일		= replace(@최종입금일, '-', '')
	select @최종입금일		= replace(@최종입금일, '/', '')
	select @최종입금일		= replace(@최종입금일, '.', '')
	select @최종입금일		= left(@최종입금일, 8)

	select @계약일자		= replace(@계약일자, '-', '')
	select @계약일자		= replace(@계약일자, '/', '')
	select @계약일자		= replace(@계약일자, '.', '')
	select @계약일자		= left(@계약일자, 8)

	select @소멸일자		= replace(@소멸일자, '-', '')
	select @소멸일자		= replace(@소멸일자, '/', '')
	select @소멸일자		= replace(@소멸일자, '.', '')
	select @소멸일자		= left(@소멸일자, 8)


	if @구분 = 'd'
	begin
		delete	a
		from	계약_수금업로드 as a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		납입회차	= @납입회차
		and		일련번호	= @일련번호

		IF @@ROWCOUNT = 0
		BEGIN
			--다건에 대한 처리
			IF EXISTS (select '1' from 계약_수금업로드 (nolock) where 업적년월 = @업적년월 and 보험사코드 = @보험사코드 and 증권번호 = @증권번호)
			BEGIN
				delete	a
				from	계약_수금업로드 as a
				where	업적년월	= @업적년월
				and		보험사코드	= @보험사코드
				and		증권번호	= @증권번호
			END
		END
	end -- end of if 구분 = 'd'

	if @구분 = 'i'
	begin
		-- (업적년월 - 최종월도)
		/*
		if isnull(@최종월도, '') <> '' and @최종월도 <> '000000'
		begin
			select @n월차		= datediff(Month, @최종월도 + '01', @업적년월 + '01')
			select @n계약상태	= case when ((@n월차 <= 0) or (@n월차 = 1 and @입금보험료 = 0)) then 'IS01'
									   when ((@n월차  = 1 and @입금보험료 > 0) or (@n월차 = 2)) then 'IS02'
									   when ((@n월차  > 2)) then 'IS03' 
								  end

			select @n계약상태	= case when isnull(@n계약상태, '') = '' then '/' else @n계약상태 end
		end
		*/

		if isnull(@증권번호, '') <> ''
		begin
			-- Insert는 업로드 시 진행되므로, Update만 하도록 처리
			update	a
			set		수금반영일자	= @수금반영일자
			,		계약일자		= case	when isdate(@계약일자) = 0
											then
												계약일자
											else
												@계약일자
											end
			,		계약자명		= @계약자명
			,		계약자연락처	= case	when isnull(@계약자연락처, '') = ''
											then
												계약자연락처
											else
												@계약자연락처
											end
			,		보험료			= @보험료
			,		입금보험료		= @입금보험료
			,		최종월도		= @최종월도
			,		최종입금일		= case	when isnull(@최종입금일, '') = ''
											then
												최종입금일
											else
												@최종입금일
											end
			,		납입방법		= case	when isnull(@납입방법, '') = ''
											then
												납입방법
											else
												@납입방법
											end
			/*
			,		이체일자		= case	when isnull(@이체일자, '') = '' OR isnull(@이체일자, '') = '일'
											then
												이체일자
											else
												@이체일자
											end
			,		수금방법		= @수금방법
			,		수금상태		= case	when 입금보험료 = 0
											then
												수금상태
											else
												case	when (@업적년월 <= @최종월도 OR @입금보험료 > 0 OR @최종입금일 >= @업적년월)
														then
															'IS01'
														else
															'IS02'
														end
											end
			,		계약상태		= case	when isnull(@n계약상태, '') = ''
											then
												계약상태
											else
												@n계약상태
											end
			,		원수사계약상태	= case	when isnull(@원수사계약상태, '') = ''
											then
												원수사계약상태
											else
												@원수사계약상태
											end
			*/
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_수금업로드 as a (nolock)
			where	업적년월		= @업적년월
			and		보험사코드		= @보험사코드
			and		증권번호		= @증권번호
			and		납입회차		= @납입회차
			and		일련번호		= @일련번호
		end -- end of if isnull(@증권번호, '') <> ''
	end -- end of if 구분 = 'i'
END
