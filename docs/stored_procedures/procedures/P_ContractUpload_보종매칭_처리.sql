-- =============================================
-- Create Author:	BSPARK
-- Create date:		2017.03.14
-- Description:
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_보종매칭_처리](
	@구분			varchar(2)	= 'BJ'
	, @계약구분		varchar(20)	= '1'	-- 0:접수,1:정산,2:일반
	, @시작일자		varchar(8)	= ''
	, @종료일자		varchar(8)	= ''
	, @계약시작일자		varchar(8)	= ''
	, @계약종료일자		varchar(8)	= ''
	, @보험사코드	varchar(10)	= ''
	, @업로드구분	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		 @n접수상태		varchar(10)
		,@n보종			varchar(10)

	-- 보험사가 생보는 '생'으로 시작하는 보종코드, 손보는 '손'으로 시작하는 보종코드만 가져올 수 있도록 하는 값 셋팅
	select @n보종		= case	when @보험사코드 like 'ISR1%' then '생'
								when @보험사코드 like 'ISR2%' then '손'
								else '' end

	if @계약구분 = '0' select @n접수상태 = '접수'
	if @계약구분 = '1' select @n접수상태 = '정산'

	SET @시작일자 = CASE WHEN @시작일자 = 'null' THEN '' ELSE @시작일자 END
	SET @종료일자 = CASE WHEN @종료일자 = 'null' THEN '' ELSE @종료일자 END
	SET @계약시작일자 = CASE WHEN @계약시작일자 = 'null' THEN '' ELSE @계약시작일자 END
	SET @계약종료일자 = CASE WHEN @계약종료일자 = 'null' THEN '' ELSE @계약종료일자 END

	if @구분 = 'BJ'
	begin
		if @계약구분 in ('0', '1')
		begin

			update	a
			set		보종코드		= isnull(
									  case	when a.보험사코드 = 'ISR205' then p1.보종코드
											else p2.보종코드 end
									  , '없음')
					, 상품명		= case	when a.보험사코드 = 'ISR205' then p1.보험상품명
											else a.상품명 end
			from	계약_장기신계약업로드 as a (nolock)

					left outer join 상품보험사별 as p1 (nolock)
					on a.보험사코드 = p1.보험사코드
					and p1.보험상품코드 = left(a.증권번호, len(p1.보험상품코드))

					left outer join 상품보종마스터 as p2 (nolock)
					on a.보험사코드 = p2.보험사코드
					and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
					--and p2.보종코드 like @n보종 + '%' -- 보험사에 맞는 보종코드만 가져오도록 조건 추가

					left outer join 계약마스터 as G (nolock)
					on a.보험사코드 = G.보험사코드
					and a.증권번호 = G.증권번호

			where	a.계약일자	between @계약시작일자 and @계약종료일자
			and		isnull(a.보종코드, '') in ('', '없음')
			and		a.보험사코드	= @보험사코드
			and		a.접수상태		like @n접수상태 + '%'
			and     case	when a.보험사코드 = 'ISR205' 
							then p1.보종코드
							else p2.보종코드 end is not null


			-- 계약에 Update
			update	a
			set		a.보종코드		= isnull(
									  case	when a.보험사코드 = 'ISR205' then p1.보종코드
											else p2.보종코드 end
									  , '없음')
					, a.상품명		= case	when a.보험사코드 = 'ISR205' then p1.보험상품명
											else a.상품명 end
			from	계약마스터 as a (nolock)
					inner join 계약_장기신계약업로드 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and a.증권번호 = b.증권번호

					left outer join 상품보험사별 as p1 (nolock)
					on a.보험사코드 = p1.보험사코드
					and p1.보험상품코드 = left(a.증권번호, len(p1.보험상품코드))

					left outer join 상품보종마스터 as p2 (nolock)
					on a.보험사코드 = p2.보험사코드
					and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
					--and p2.보종코드 like @n보종 + '%' -- 보험사에 맞는 보종코드만 가져오도록 조건 추가

			where	b.증권번호		<> ''
			and		b.접수상태		= @n접수상태
			and		b.계약일자		between @계약시작일자 and @계약종료일자
			and		isnull(b.보종코드, '') in ('', '없음')
			and		b.보험사코드	= @보험사코드
			and     case	when b.보험사코드 = 'ISR205' 
							then p1.보종코드
							else p2.보종코드 end is not null
		end

		/*
		if @계약구분 = '2'
		begin
				

		end
		*/

	end
END

