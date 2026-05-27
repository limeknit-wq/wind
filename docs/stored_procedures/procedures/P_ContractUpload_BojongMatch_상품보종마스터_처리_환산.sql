-- =============================================
-- Author:		오종민
-- Create date: 2016.05.19
-- Description:	상품보종마스터 저장 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_BojongMatch_상품보종마스터_처리_환산](
	@구분			varchar(2)		= 'i'
	, @업적년월		varchar(8)		= ''
	, @보험사코드	varchar(10)		= ''
	--, @증권번호     varchar(20)     = ''
	, @상품명		varchar(100)	= ''
	, @보종코드		varchar(10)		= ''
	, @보종상세코드	varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;


	declare
		@n보종명 varchar(30)

	if @구분 = 'i'
	begin
		select @n보종명 = NM_CODE from SY_HRCODE where CL_CODE = 'IS22' and CD_CODE = @보종코드

		if @보종코드 NOT IN ( '','없음' )
		begin
			update	a
			set		보종코드		= @보종코드
					, 보종명		= @n보종명
					, 보종상세코드	= @보종상세코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
					, 등록구분      = '환산반영'
			from	상품보종마스터 a
			where	보험사코드		= @보험사코드
			and		상품명			= @상품명

			if @@ROWCOUNT = 0
			begin
				insert into 상품보종마스터(보험사코드, 상품명, 보종코드, 보종명, 보종상세코드, 등록구분, 등록사원코드, 수정사원코드)
				values(@보험사코드, @상품명, @보종코드, @n보종명, @보종상세코드, '환산반영', @등록사원코드, @등록사원코드)
			end

			update a
			set 보종코드		= @보종코드
			,   수정자			= @등록사원코드
			,   수정일자		= getdate()
			from Pay_증권번호별_환산기초 a
			where 보험사코드		= @보험사코드
			and	  상품명			= @상품명
			and   업적년월			= @업적년월
			--and	  증권번호			= @증권번호

			update a
			set 보종코드	    = @보종코드
			/*,   수정사원코드	= @등록사원코드
			,   수정일자		= getdate()
			,	비고			= '환산보종매칭'*/
			from 계약마스터 a
			where 보험사코드	= @보험사코드
			and	  상품명		= @상품명					-- 해당 상품명 전체 업데이트
			and   ISNULL(@보종코드,'없음') <> '없음'		-- 없음 제외
			--and	  증권번호	= @증권번호

		end
	end -- end of if @구분 = 'i'
END

