-- =============================================
-- Author:		오종민
-- Create date: 2016.03.09
-- Description:	신계약 일반 업로드

-- select * from 계약_일반계약업로드 where 업로드구분 = '신계약'
-- delete from 계약_일반계약업로드 where 작업일자 like '201603%' and 업로드구분 = '신계약'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_일반신계약](
	@구분			varchar(10)		= 'i'
	, @영수일자		varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''

	, @보험사코드	varchar(15)		= ''
	, @증권번호		varchar(20)		= ''
	, @FP코드		varchar(20)		= ''
	, @보험료		numeric(18, 0)	= 0
	, @계약일자		varchar(10)		= ''
	, @계약자명		varchar(50)		= ''
	, @상품코드		varchar(20)		= ''
	, @상품명		varchar(100)	= ''
	, @납입방법		varchar(10)		= ''	-- 납입주기
	, @배서구분		varchar(10)		= ''
	, @회차			bigint			= 0
	, @보험만기일   varchar(10)      = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @보험료		= isnull(@보험료, 0)
	select @영수일자	= case when isnull(@영수일자, '') = '' then @계약일자 else @영수일자 end
	select @계약일자	= case when isnull(@계약일자, '') = '' then @영수일자 else @계약일자 end
	select @계약자명	= rtrim(ltrim(@계약자명))

	select @계약일자	= replace(@계약일자, '-', '')
	select @계약일자	= replace(@계약일자, '/', '')
	select @계약일자	= replace(@계약일자, '.', '')
	select @계약일자	= left(@계약일자, 8)

	select @영수일자	= replace(@영수일자, '-', '')
	select @영수일자	= replace(@영수일자, '/', '')
	select @영수일자	= replace(@영수일자, '.', '')
	select @영수일자	= left(@영수일자, 8)

	select @보험만기일	= replace(@보험만기일, '-', '')
	select @보험만기일	= replace(@보험만기일, '/', '')
	select @보험만기일	= replace(@보험만기일, '.', '')
	select @보험만기일	= left(@보험만기일, 8)


    if @구분 = 'd'
	begin
		delete	a
		from	계약_일반계약업로드 a
		where	보험사코드 = @보험사코드
		and		영수일자 like left(@영수일자, 6) + '%'
	end -- end of if @구분 = 'd'

	-- 로그인한 사원의 해당 지사가 올린 데이터만 삭제
	if @구분 = 'jisaD'
	begin
		declare
			@n본부코드		varchar(10)	= '' 
			, @n지사코드	varchar(10)	= ''

		select	@n본부코드		= 본부
				, @n지사코드	= 지사
		from	사원마스터v (nolock)
		where	사원코드		= @등록사원코드

		-- 로그인한 사원이 소속된 지사가 있는 경우에만 삭제 처리
		if isnull(@n지사코드, '') <> ''
		begin
			delete	a
			from	계약_일반계약업로드 as a (nolock)
					inner join 사원마스터v as b (nolock)
					on a.등록사원코드 = b.사원코드
			where	a.보험사코드 = @보험사코드
			and		a.영수일자 like left(@영수일자, 6) + '%'
			and		b.본부 = @n본부코드
			and		b.지사 = @n지사코드
		end
		else
		begin
			Raiserror('소속된 지사가 없으므로, 데이터를 삭제할 수 없습니다.', 16, -1);
			return;
		end
	end -- end of if @구분 = 'jisaD'

	if @구분 = 'i'
	begin
		if isnull(@증권번호, '') <> ''
		begin
			if exists (	select	1
						from	계약_일반계약업로드 (nolock)
						where	보험사코드					= @보험사코드
						and		replace(증권번호, '-', '')	= replace(@증권번호, '-', '')
						and		업로드구분					= '신계약'
						and		영수일자					= @영수일자
						and		원보험료					= @보험료 )
			begin
				update	a
				set		모집인사용인코드			= case when isnull(@FP코드, '') = '' then 모집인사용인코드 else @FP코드 end
						, 상품코드					= case when isnull(@상품코드, '') = '' then 상품코드 else @상품코드 end
						, 상품명					= case when isnull(@상품명, '') = '' then 상품명 else @상품명 end
						, 계약일자					= case when isnull(@계약일자, '') = '' then 계약일자 else @계약일자 end
						, 계약자명					= case when isnull(@계약자명, '') = '' then 계약자명 else @계약자명 end
						--, 보종코드					= case when isnull(@보종, '') = '' then 보종코드 else @보종 end
						, 납입주기					= case when isnull(@납입방법, '') = '' then 납입주기 else @납입방법 end
						, 배서구분					= case when isnull(@배서구분, '') = '' then 배서구분 else @배서구분 end
						, 회차						= case when isnull(@회차, '') = '' then 회차 else @회차 end
						, 보험만기일				= case when isnull(@보험만기일, '') = '' then 보험만기일 else @보험만기일 end
						, 수정사원코드				= @등록사원코드
						, 수정일자					= getdate()
				from	계약_일반계약업로드 a
				where	보험사코드					= @보험사코드
				and		replace(증권번호, '-', '')	= replace(@증권번호, '-', '')
				and		업로드구분					= '신계약'
				and		영수일자					= @영수일자
				and		원보험료					= @보험료
			end
			else
			begin
				insert into 계약_일반계약업로드(
					보험사코드,증권번호,업로드구분,영수일자,원보험료,모집인사용인코드
					,상품코드,상품명,계약일자,계약자명,보종코드,납입주기,배서구분,회차,보험만기일
					,등록사원코드,수정사원코드
				) values (
					@보험사코드,@증권번호,'신계약',@영수일자,@보험료,@FP코드
					,@상품코드,@상품명,@계약일자,@계약자명,'일반',@납입방법,@배서구분,@회차,@보험만기일
					,@등록사원코드,@등록사원코드
				)
			end
		end -- end of if isnull(@증권번호, '') <> ''
	end -- end of if @구분 = 'i'
END

