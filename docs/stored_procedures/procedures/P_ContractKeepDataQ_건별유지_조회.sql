-- =============================================
-- Author:		오종민
-- Create date: 2016.07.25
-- Description:	건별 유지 조회

-- exec P_ContractKeepDataQ_건별유지_조회 'S', '201606', '0000000001', '', 1, 99, ''
-- exec P_ContractKeepDataQ_건별유지_조회 'S', '201511', '0000000001', '', 1, 99, ''
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractKeepDataQ_건별유지_조회](
	@조회구분		varchar(10)	= ''
	, @기준년월		varchar(10)	= ''
	, @점포코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @조회시작회차	int			= 0
	, @조회종료회차	int			= 0
	, @사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험사코드	varchar(15)
		, @n사원코드	varchar(10)

	select @n보험사코드	= case when isnull(@보험사코드, '')	= '' then '%%' else '%' + @보험사코드	+ '%' end
	select @n사원코드	= case when isnull(@사원코드, '')	= '' then '%%' else '%' + @사원코드		+ '%' end


	if @조회구분 = 'S'
	begin
		with CTE_계약마스터_건별유지내역(
			본부명, 지사명, 지점명, 팀명
			, 본부코드, 지사코드, 지점코드, 팀코드
			, 보험사코드, 보험사명, 증권번호, 회차, 상품명
			, 계약년월, 계약자명, 수금방법
			, 보험료, 유지보험료, 모집환산료, 유지환산료
			, 최종월도, 계약상태, 이체일자
			, 사용인코드, 사용인명
			, 순서1, 순서2
		) as (
			select	'회사계' as 본부명, '' as 지사명, '' as 지점명, '' as 팀명
					, 'ALL' as 본부코드, '' as 지사코드, '' as 지점코드, '' as 팀코드
					, '' as 보험사코드, '' as 보험사명, '' as 증권번호, '' as 회차, '' as 상품명
					, '' as 계약년월, '' as 계약자명, '' as 수금방법
					, convert(numeric(18, 0), sum(isnull(보험료, 0))) as 보험료
					, convert(numeric(18, 0), sum(isnull(유지보험료, 0))) as 유지보험료
					, convert(numeric(18, 0), sum(isnull(모집환산료, 0))) as 모집환산료
					, convert(numeric(18, 0), sum(isnull(유지환산료, 0))) as 유지환산료
					, '' as 최종월도, '' as 계약상태, '' as 이체일자
					, '' as 사용인코드, '' as 사용인명
					, 0 as 순서1, 0 as 순서2
			from	계약마스터_건별유지내역
			where	기준년월 = @기준년월
			group by 기준년월

			union all
			(
				select	B.본부명, B.지사명, B.지점명, B.팀명
						, B.본부 as 본부코드, B.지사 as 지사코드, B.지점 as 지점코드, B.팀 as 팀코드
						, A.보험사코드, A.보험사명, A.증권번호, A.회차, A.상품명
						, A.계약년월, A.계약자명, A.수금방법
						, A.보험료, A.유지보험료, A.모집환산료, A.유지환산료
						, A.최종월도, A.계약상태, A.이체일자
						, A.사용인코드, A.사용인명
						, C.순서1 as 순서1, C.순서2 as 순서2
				from	(
							select	a.보험사코드, isnull(s1.NM_CODE, '') as 보험사명, a.증권번호, a.회차, a.상품명
									, a.계약년월, a.계약자명, a.수금방법
									, a.보험료, a.유지보험료, a.모집환산료, a.유지환산료
									, a.최종월도, a.계약상태, a.이체일자
									, a.사용인코드, a.사용인명
									, c.사원코드
							from	계약마스터_건별유지내역 as a

									left outer join 사원_사용인코드 as c
									on a.보험사코드 = c.보험사코드
									and a.사용인코드 = c.사용인코드

									left outer join SY_HRCODE as S1
									on S1.CL_CODE = 'IS01'
									and a.보험사코드 = S1.CD_CODE
							where	a.기준년월 = @기준년월
							and		a.보험사코드 like @n보험사코드
							and		c.사원코드 like @n사원코드
							and		(@조회시작회차 = 0 or @조회종료회차 = 0 or convert(int, a.회차) between @조회시작회차 and @조회종료회차)
						) as A
						inner join 사원마스터_시점별V as B
						on A.사원코드 = B.사원코드
						and @기준년월 between left(B.시작년월, 6) and left(B.종료년월, 6)

						inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @기준년월) as C
						on B.팀 = C.점포코드
			)
		)

		select	AA.본부명, AA.지사명, AA.지점명, AA.팀명
				, AA.본부코드, AA.지사코드, AA.지점코드, AA.팀코드
				, AA.보험사코드, AA.보험사명, AA.증권번호, AA.회차, AA.상품명
				, AA.계약년월, AA.계약자명, AA.수금방법
				, AA.보험료, AA.유지보험료, AA.모집환산료, AA.유지환산료
				, AA.최종월도, AA.계약상태, AA.이체일자
				, AA.사용인코드, AA.사용인명
				, AA.순서1, AA.순서2, AA.순서3
		from	(
					select	본부명, 지사명, 지점명, 팀명
							, 본부코드, 지사코드, 지점코드, 팀코드
							, 보험사코드, 보험사명, 증권번호, 회차, 상품명
							, 계약년월, 계약자명, 수금방법
							, 보험료, 유지보험료, 모집환산료, 유지환산료
							, 최종월도, 계약상태, 이체일자
							, 사용인코드, 사용인명
							, 순서1, 순서2, 99 as 순서3
					from	CTE_계약마스터_건별유지내역
					where	본부코드 = 'ALL'

					union all

					------------------------------------------------------------------------------------------------
					--지역별 / 관리지사별 / 지점별 / 증권번호별 소계조회
					-- 4 : 지사계
					-- 3 : 지역별
					-- 2 : 관리지사별
					-- 1 : 지점별
					-- 0 : 증권번호별
					--------------------------------------------------------------------------------------------------
					select	본부명			=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(A.본부명)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then max(A.본부명) + ' 계'
												when 5 then '지사계'
												end
							, 지사명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(A.지사명)
												when 1 then ''
												when 2 then ''
												when 3 then max(A.지사명) + ' 계'
												when 4 then ''
												when 5 then ''
												end
							, 지점명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(A.지점명)
												when 1 then ''
												when 2 then max(A.지점명) + ' 계'
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 팀명			=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(A.팀명)
												when 1 then max(A.팀명) + ' 계'
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end

							, 본부코드		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then A.본부코드
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then A.본부코드
												when 5 then ''
												end
							, 지사코드		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then A.지사코드
												when 1 then ''
												when 2 then ''
												when 3 then A.지사코드
												when 4 then ''
												when 5 then ''
												end
							, 지점코드		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then A.지점코드
												when 1 then ''
												when 2 then A.지점코드
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 팀코드		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then A.팀코드
												when 1 then A.팀코드
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end

							, 보험사코드	=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(보험사코드)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 보험사명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(보험사명)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 증권번호		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then 증권번호
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 회차			=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(회차)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 상품명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(상품명)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end

							, 계약년월		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(계약년월)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 계약자명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(계약자명)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 수금방법		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(수금방법)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end

							, sum(보험료)
							, sum(유지보험료)
							, sum(모집환산료)
							, sum(유지환산료)

							, 최종월도		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(최종월도)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 계약상태		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(계약상태)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 이체일자		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(이체일자)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end

							, 사용인코드	=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(사용인코드)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							, 사용인명		=	case (grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호))
												when 0 then max(사용인명)
												when 1 then ''
												when 2 then ''
												when 3 then ''
												when 4 then ''
												when 5 then ''
												end
							
							, 순서1			=	MIN(순서1)
							, 순서2			=	MIN(순서2)
							, 순서3			=	grouping(A.본부코드) + grouping(A.지사코드) + grouping(A.지점코드) + grouping(A.팀코드) + grouping(증권번호)
					from	CTE_계약마스터_건별유지내역 as A
					where	A.본부코드 <> 'ALL'
					group by A.본부코드, A.지사코드, A.지점코드, A.팀코드, A.증권번호
					with rollup
				) as AA
		order by 순서1, 순서2, 순서3 desc
	end

	if @조회구분 = 'LD'
	begin
		select	convert(varchar(22), dateadd(d, 0, max(A.수정일자)), 120) + ' 현재' as 최종작업일자
		from	(
					select	a.점포코드, a.수정일자, b.사원코드
					from	계약마스터_건별유지내역 as a
							left outer join 사원_사용인코드 as b
							on a.사용인코드 = b.사용인코드
					where	a.기준년월 = @기준년월
					and		a.보험사코드 like @n보험사코드
					and		b.사원코드 like @n사원코드
					and		(@조회시작회차 = 0 or @조회종료회차 = 0 or convert(int, a.회차) between @조회시작회차 and @조회종료회차)
				) as A
				inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @기준년월) as B
				on A.점포코드 = B.점포코드
	end
END

