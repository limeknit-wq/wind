-- =============================================
-- Author:		오종민
-- Create date: 2016.05.20
-- Description:	계약업로드 공란 값 매칭처리
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_매칭처리](
	@매칭구분		varchar(10)		= ''
	, @계약구분		varchar(50)		= ''
	, @업로드구분	varchar(50)		= ''
	, @보험사코드	varchar(10)		= ''
	, @상품명		varchar(100)	= ''
	, @보종코드		varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n접수상태	varchar(10) ,
		@계약보종구분   varchar(10)

	select @보험사코드	= isnull(@보험사코드, '')
	select @n접수상태	= case when @계약구분 = '0' then '접수' when @계약구분 = '1' then '정산' else '' end
	select @계약보종구분 = STR_RELATION1 from SY_HRCODE where cl_code='IS22' and CD_CODE = @보종코드 

	if @매칭구분 = '보종'
	begin
		if @계약구분 in ('0', '1')
		begin
			if @보종코드 <> ''
			begin
				if @업로드구분 = '신계약'  --------------------------------------------------------
				begin
					select	계약일자, 보험사코드, 증권번호
					into	#계약_장기신계약업로드
					from	신계약마스터 as a
					where	replace(상품명,' ','') = replace(@상품명,' ','')
					and		보험사코드	like @보험사코드 + '%'
					and		접수상태	like @n접수상태 + '%'

					-- 계약업로드 데이터에 업데이트
					update	a
					set		보종코드		= @보종코드
					        , 계약구분      = @계약보종구분
							, 수정사원코드	= @등록사원코드
							, 수정일자		= getdate()
					from	신계약마스터 as a
							inner join #계약_장기신계약업로드 as b
							on a.계약일자 = b.계약일자
							and a.보험사코드 = b.보험사코드
							and a.증권번호 = b.증권번호

					-- 계약마스터에 업데이트
					update	a
					set		보종코드		= @보종코드
					        , 계약구분      = @계약보종구분
							, 수정사원코드	= @등록사원코드
							, 수정일자		= getdate()
					from	계약마스터 as a
							inner join #계약_장기신계약업로드 as b
							on a.보험사코드 = b.보험사코드
							and a.증권번호 = b.증권번호
				end -- end of if @업로드구분 : '신계약'
				
				else

				begin  -- 보유계약.... 처리.... ---------------------------------------------------

					select	계약일자, 보험사코드, 증권번호
					into	#계약_장기보유계약업로드
					from	계약_장기보유계약업로드 as a
					where	replace(상품명,' ','') = replace(@상품명,' ','')
					and		보험사코드 like @보험사코드 + '%'
					and		isnull(보종코드, '') in ('', '없음')

					-- 계약업로드 데이터에 업데이트
					update	a
					set		보종코드		= @보종코드
					       -- , 계약구분      = @계약보종구분
							, 수정사원코드	= @등록사원코드
							, 수정일자		= getdate()
					from	계약_장기보유계약업로드 as a
							inner join #계약_장기보유계약업로드 as b
							on a.계약일자 = b.계약일자
							and a.보험사코드 = b.보험사코드
							and a.증권번호 = b.증권번호

					-- 계약마스터에 업데이트
					update	a
					set		보종코드		= @보종코드
					        , 계약구분      = @계약보종구분
							, 수정사원코드	= @등록사원코드
							, 수정일자		= getdate()
					from	계약마스터 as a
							inner join #계약_장기보유계약업로드 as b
							on a.보험사코드 = b.보험사코드
							and a.증권번호 = b.증권번호
				end -- end of if @업로드구분 : '보유계약'
			end
		end -- end of if @계약구분 : 장기
	 
	 /*
		if @계약구분 = '2'
		begin
			if @보종코드 <> ''
			begin
				select	보험사코드, 증권번호, 업로드구분, 영수일자, 원보험료
				into	#계약_일반계약업로드
				from	계약_일반계약업로드 a
				where	업로드구분				= @업로드구분
				and		상품명					= @상품명
				and		보험사코드 like @보험사코드 + '%'
				and		isnull(보종코드, '')	= ''

				-- 계약업로드 데이터에 업데이트
				update	a
				set		보종코드				= @보종코드
						, 수정사원코드			= @등록사원코드
						, 수정일자				= getdate()
				from	계약_일반계약업로드 a
						inner join #계약_일반계약업로드 b
						on a.보험사코드 = b.보험사코드
						and a.증권번호 = b.증권번호
						and a.업로드구분 = b.업로드구분
						and a.영수일자 = b.영수일자
						and a.원보험료 = b.원보험료

				-- 계약마스터에 업데이트
				update	a
				set		보종코드		= @보종코드
						, 수정사원코드	= @등록사원코드
						, 수정일자		= getdate()
				from	계약마스터 a
						inner join #계약_일반계약업로드 b
						on a.보험사코드 = b.보험사코드
						and a.증권번호 = b.증권번호
			end
		end -- end of if @계약구분 : 일반

		*/
	end -- end of if @매칭구분 : 보종

END

