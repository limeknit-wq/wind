-- =============================================
-- Author:		오종민
-- Create date: 2017.09.18
-- Description:	신계약 장기건 업로드(지사)
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_장기신계약_지사](
	@구분					varchar(10)		= 'i'
	, @작업일자				varchar(8)		= ''
	, @등록사원코드			varchar(10)		= ''

	, @보험사명				varchar(50)		= ''
	, @증권번호				varchar(20)		= ''
	, @FP코드				varchar(20)		= ''
	, @사원명				varchar(50)		= ''

	, @보험료				numeric(18, 0)	= 0
	, @월납환산P			numeric(18, 0)	= 0
	, @환산성적				numeric(18, 0)	= 0
	, @보험가입금액			numeric(18, 0)	= 0

	, @계약일자				varchar(10)		= ''
	, @계약자명				varchar(50)		= ''
	, @주피보험자			varchar(50)		= ''
	, @상품명				varchar(100)	= ''
	, @보종					varchar(10)		= ''
	, @납입방법				varchar(10)		= ''
	
	, @계약자주민번호		varchar(15)		= ''
	, @계약자연락처			varchar(20)		= ''
	, @계약자주소			varchar(200)	= ''
	, @주피보험자주민번호	varchar(15)		= ''
	, @주피보험자연락처		varchar(20)		= ''
	, @주피보험자주소		varchar(200)	= ''
	, @자동이체은행명		varchar(30)		= ''
	, @자동이체계좌번호		varchar(30)		= ''
	, @자동이체예금주		varchar(30)		= ''
	, @이체일				varchar(10)		= ''

	, @비고					varchar(100)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @보험료			= isnull(@보험료, 0)
	select @월납환산P		= isnull(@월납환산P, 0)
	select @환산성적		= isnull(@환산성적, 0)
	select @보험가입금액	= isnull(@보험가입금액, 0)
	select @계약자명		= rtrim(ltrim(@계약자명))

	select @계약일자		= replace(@계약일자, '-', '')
	select @계약일자		= replace(@계약일자, '/', '')
	select @계약일자		= replace(@계약일자, '.', '')
	select @계약일자		= left(@계약일자, 8)

	declare
		@n본부코드		varchar(10)	= '' 
		, @n지사코드	varchar(10)	= ''
		, @n지점코드	varchar(10)	= ''

		, @n보험사코드	varchar(10)	= ''

	-- 로그인한 사원의 해당 지사가 올린 데이터만 삭제
	if @구분 = 'jisaD'
	begin
		select	@n본부코드		= 본부
				, @n지사코드	= isnull(지사, '')
		from	사원마스터v (nolock)
		where	사원코드		= @등록사원코드

		-- 로그인한 사원이 소속된 지사가 있는 경우에만 삭제 처리
		if isnull(@n지사코드, '') <> ''
		begin
			delete	a
			from	계약_장기신계약업로드 as a (nolock)				
					inner join 사원마스터v as b (nolock)
					on a.수정사원코드 = b.사원코드
			where	a.계약일자 like left(@작업일자, 6) + '%'
			and		b.본부 = @n본부코드
			and		b.지사 like @n지사코드 + '%'
			and		a.업로드구분 = '지사'
		end
		else
		begin
			Raiserror('현재 소속된 지사가 지정되어있지 않으므로, 데이터가 삭제되지 않았습니다.', 16, -1);
			return;
		end
	end -- end of if @구분 = 'jisaD'

	-- 로그인한 사원의 해당 지점이 올린 데이터만 삭제
	if @구분 = 'jijumD'
	begin
		select	@n본부코드		= 본부
				, @n지사코드	= isnull(지사, '')
				, @n지점코드	= isnull(지점, '')
		from	사원마스터v (nolock)
		where	사원코드		= @등록사원코드

		-- 로그인한 사원이 소속된 지사가 있는 경우에만 삭제 처리
		if isnull(@n지점코드, '') <> ''
		begin
			delete	a
			from	계약_장기신계약업로드 as a (nolock)				
					inner join 사원마스터v as b (nolock)
					on a.수정사원코드 = b.사원코드
			where	a.계약일자 like left(@작업일자, 6) + '%'
			and		b.본부 = @n본부코드
			and		b.지사 like @n지사코드 + '%'
			and		b.지점 like @n지점코드 + '%'
			and		a.업로드구분 = '지사'
		end
		else
		begin
			Raiserror('현재 소속된 지점이 지정되어있지 않으므로, 데이터가 삭제되지 않았습니다.', 16, -1);
			return;
		end
	end -- end of if @구분 = 'jijumD'

	if @구분 = 'i'
	begin
		if isnull(@증권번호, '') <> ''
		begin
			select	@n보험사코드 = CD_CODE
			from	SY_HRCODE (nolock)
			where	CL_CODE = 'IS01'
			and		NM_CODE = @보험사명

			if exists (	select	1
						from	계약_장기신계약업로드 (nolock)
						where	보험사코드					= @n보험사코드
						and		replace(증권번호, '-', '')	= replace(@증권번호, '-', '') )
			begin
				update	a
				set		모집인사원코드				= case when isnull(@FP코드, '')				= ''	then 모집인사원코드		else @FP코드				end
						, 모집인사원명				= case when isnull(@사원명, '')				= ''	then 모집인사원명		else @사원명				end

						, 원보험료					= case when isnull(@보험료, 0)				= 0		then 원보험료			else @보험료				end
						, 월납환산P					= case when isnull(@월납환산P, 0)			= 0		then 월납환산P			else @월납환산P				end
						, 환산보험료				= case when isnull(@환산성적, 0)			= 0		then 환산보험료			else @환산성적				end
						, 보험가입금액				= case when isnull(@보험가입금액, 0)		= 0		then 보험가입금액		else @보험가입금액			end

						, 계약일자					= case when isnull(@계약일자, '')			= ''	then 계약일자			else @계약일자				end
						, 계약자명					= case when isnull(@계약자명, '')			= ''	then 계약자명			else @계약자명				end
						, 주피보험자				= case when isnull(@주피보험자, '')			= ''	then 주피보험자			else @주피보험자			end
						, 상품명					= case when isnull(@상품명, '')				= ''	then 상품명				else @상품명				end
						, 보종코드					= case when isnull(@보종, '')				= ''	then 보종코드			else @보종					end
						, 납입방법					= case when isnull(@납입방법, '')			= ''	then 납입방법			else @납입방법				end

						, 계약자주민번호			= case when isnull(@계약자주민번호, '')		= ''	then 계약자주민번호		else @계약자주민번호		end
						, 계약자연락처				= case when isnull(@계약자연락처, '')		= ''	then 계약자연락처		else @계약자연락처			end
						, 계약자주소				= case when isnull(@계약자주소, '')			= ''	then 계약자주소			else @계약자주소			end

						, 주피보험자주민번호		= case when isnull(@주피보험자주민번호, '')	= ''	then 주피보험자주민번호	else @주피보험자주민번호	end
						, 주피보험자연락처			= case when isnull(@주피보험자연락처, '')	= ''	then 주피보험자연락처	else @주피보험자연락처		end
						, 자동이체은행명			= case when isnull(@자동이체은행명, '')		= ''	then 자동이체은행명		else @자동이체은행명		end
						, 자동이체계좌번호			= case when isnull(@자동이체계좌번호, '')	= ''	then 자동이체계좌번호	else @자동이체계좌번호		end
						, 자동이체예금주			= case when isnull(@자동이체예금주, '')		= ''	then 자동이체예금주		else @자동이체예금주		end

						, 비고						= case when isnull(@비고, '')				= ''	then 비고				else @비고					end
						, 업로드구분				= '지사'

						, 수정사원코드				= @등록사원코드
						, 수정일자					= getdate()
				from	계약_장기신계약업로드 as a
				where	보험사코드					= @n보험사코드
				and		replace(증권번호, '-', '')	= replace(@증권번호, '-', '')
			end
			else
			begin
				select @작업일자 = convert(varchar(8), getdate(), 112)

				insert into 계약_장기신계약업로드(
					보험사코드, 증권번호, 작업일자, 접수상태, 모집인사원코드, 모집인사원명
					, 원보험료, 월납환산P, 환산보험료, 보험가입금액
					, 계약일자, 계약자명, 주피보험자, 상품명, 보종코드, 납입방법
					, 계약자주민번호, 계약자연락처, 계약자주소
					, 주피보험자주민번호, 주피보험자연락처, 자동이체은행명, 자동이체계좌번호, 자동이체예금주
					, 비고, 업로드구분
					, 등록사원코드, 수정사원코드
				) values (
					@n보험사코드, @증권번호, @작업일자, '접수', @FP코드, @사원명
					, @보험료, @월납환산P, @환산성적, @보험가입금액
					, @계약일자, @계약자명, @주피보험자, @상품명, @보종, @납입방법
					, @계약자주민번호, @계약자연락처, @계약자주소
					, @주피보험자주민번호, @주피보험자연락처, @자동이체은행명, @자동이체계좌번호, @자동이체예금주
					, @비고, '지사'
					, @등록사원코드, @등록사원코드
				)
			end
		end -- end of if isnull(@증권번호, '') <> ''
	end -- end of if @구분 = 'i'
END
