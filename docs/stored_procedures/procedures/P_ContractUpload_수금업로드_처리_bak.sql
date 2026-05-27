-- =============================================
-- Author:		오종민
-- Create date: 2016.05.24
-- Description:	계약_수금마스터

-- select * from 계약_수금업로드 where 작업일자 like '201603%'
-- delete from 계약_수금업로드 where 작업일자 like '201603%'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_처리_bak](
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
	, @상품명			varchar(200)	= ''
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

	if @보험사코드 ='ISR202'  -- 동부화재는 증권번호 앞 12자리만 사용.
	   set @증권번호 = left(@증권번호,12)

	if @구분 = 'd'
	begin
		delete	a
		from	계약_수금업로드 a
		where	업적년월	= @업적년월
		and		보험사코드	= @보험사코드
	end -- end of if 구분 = 'd'

	if @구분 = 'i'
	begin
		-- (업적년월 - 최종월도)
		if isdate(@최종월도 + '01') = 1
		begin
			select @n월차		= datediff(Month, @최종월도 + '01', @업적년월 + '01')
			select @n계약상태	= case when ((@n월차 <= 0) or (@n월차 = 1 and @입금보험료 = 0)) then 'IS01'
									   when ((@n월차  = 1 and @입금보험료 > 0) or (@n월차 = 2)) then 'IS02'
									   when ((@n월차  > 2)) then 'IS03' 
								  end

			select @n계약상태	= case when isnull(@n계약상태, '') = '' then '/' else @n계약상태 end
		end

		if isnull(@증권번호, '') <> ''
		begin
			select @n수금상태 = case when (@업적년월 <= @최종월도 or @입금보험료 > 0 or @최종입금일 >= @업적년월) then 'IS01' else 'IS02' end
			
			if @보험사코드 = 'ISR207' set @계약자연락처 = '0'+@계약자연락처  -- 현대해상. 연락처에 '0' 붙일것.

			if @보험사코드 = 'ISR212' set @계약일자 = LEFT(@계약일자,8)  -- 농협손보 계약일자 정리

			-- 업로드 테이블에 Insert
			insert into 계약_수금업로드(
				업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자
				, 계약일자, 소멸일자, 계약자명, 계약자연락처, 보험료, 입금보험료
				, 수금인사용인, 최종월도, 최종입금일, 이체일자
				, 수금방법, 수금상태, 계약상태, 원수사계약상태, 납입방법, 상품명, 등록사원코드, 수정사원코드
			) values (
				@업적년월, @보험사코드, @증권번호, @납입회차, @수금반영일자
				, @계약일자, @소멸일자, @계약자명, @계약자연락처, @보험료, @입금보험료
				, @수금인사용인, @최종월도, @최종입금일, @이체일자
				, @수금방법, @n수금상태, @n계약상태, @원수사계약상태, @납입방법, @상품명, @등록사원코드, @등록사원코드
			)
		end -- end of if isnull(@증권번호, '') <> ''
	end -- end of if 구분 = 'i'
END

