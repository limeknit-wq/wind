-- =============================================
-- Create Author:	오종민
-- Create date:		2016.11.08
-- Description:		신계약 납입방법 매칭 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_납방매칭_처리](
	@구분			varchar(2)	= 'NB'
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
		@n접수상태	varchar(10)

	if @계약구분 = '0' select @n접수상태 = '접수'
	if @계약구분 = '1' select @n접수상태 = '정산'

	SET @시작일자 = CASE WHEN @시작일자 = 'null' THEN '' ELSE @시작일자 END
	SET @종료일자 = CASE WHEN @종료일자 = 'null' THEN '' ELSE @종료일자 END
	SET @계약시작일자 = CASE WHEN @계약시작일자 = 'null' THEN '' ELSE @계약시작일자 END
	SET @계약종료일자 = CASE WHEN @계약종료일자 = 'null' THEN '' ELSE @계약종료일자 END

	if @구분 = 'NB'
	begin
		if @계약구분 in ('0', '1')
		begin
			update	a
			set		납입방법		=	case	when a.보험사코드 = 'ISR207' and a.접수상태 = '정산' then G.납입주기
												else isnull(b.계약상태, a.납입방법) end
			from	계약_장기신계약업로드 as a (nolock)
					left outer join 계약_계약상태값관리 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and isnull(a.납입방법, '') = b.원수사계약상태
					and b.구분 = '납방'

					left outer join 계약마스터 as G (nolock)
					on a.보험사코드 = G.보험사코드
					and a.증권번호 = G.증권번호
			where	a.증권번호		<> ''
			and		a.접수상태		= @n접수상태
			and		a.계약일자		between @계약시작일자 and @계약종료일자
			and		a.보험사코드	= @보험사코드

			update	a
			set		월납P			= case when isnull(a.납입방법, '') = '월납'
										then a.원보험료 
										else 0 end
			from	계약_장기신계약업로드 as a (nolock)
			where	a.증권번호		<> ''
			and		a.접수상태		= @n접수상태
			and		a.계약일자		between @계약시작일자 and @계약종료일자
			and		a.보험사코드	= @보험사코드

			-- 계약에 사원코드 Update
			update	a
			set		납입주기		= case when isnull(b.납입방법, '') = '' then a.납입주기 else b.납입방법 end
			,		월납P			= case when isnull(b.납입방법, '') = '월납'
										then a.원보험료 
										else 0 end
			from	계약마스터 as a (nolock)
					inner join 계약_장기신계약업로드 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and a.증권번호 = b.증권번호
			where	b.증권번호		<> ''
			and		b.접수상태		= @n접수상태
			and		b.계약일자		between @계약시작일자 and @계약종료일자
			and		b.보험사코드	= @보험사코드
		end

		if @계약구분 = '2'
		begin
			update	a
			set		납입주기		=	isnull(c.계약상태, a.납입주기)
			from	계약_일반계약업로드 as a (nolock)
					left outer join 계약_계약상태값관리 as c (nolock)
					on a.보험사코드 = c.보험사코드
					and a.납입주기 = c.원수사계약상태
					and c.구분 = '납방'
			where	a.증권번호		<> ''
			and		a.영수일자		between @계약시작일자 and @계약종료일자
			and		a.보험사코드	= @보험사코드

			-- 계약에 사원코드 Update
			update	a
			set		납입주기		= case when isnull(b.납입주기, '') = '' then a.납입주기 else b.납입주기 end
			from	계약마스터 as a (nolock)
					inner join 계약_일반계약업로드 as b (nolock)
					on a.보험사코드 = b.보험사코드
					and a.증권번호 = b.증권번호
			where	b.증권번호		<> ''
			and		b.영수일자		between @계약시작일자 and @계약종료일자
			and		b.보험사코드	= @보험사코드

		end
	end
END

