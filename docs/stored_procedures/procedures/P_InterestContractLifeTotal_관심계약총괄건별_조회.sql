-- =============================================
-- Author:		오종민
-- Create date: 2016.07.05
-- Description:	관심계약총괄(생보) 건별 조회

-- exec P_InterestContractLifeTotal_관심계약총괄건별_조회 '0000000001', '201605', '', '', 'T', 40, 100
-- =============================================
CREATE PROCEDURE [dbo].[P_InterestContractLifeTotal_관심계약총괄건별_조회](
	@점포코드		varchar(10)	= ''
	, @계약년월		varchar(6)	= ''
	, @점포유형		varchar(10)	= ''
	, @모집사원코드	varchar(10)	= ''
	, @월납조회여부	varchar(1)	= ''
	, @월납시작금액	bigint		= 0
	, @월납종료금액	bigint		= 0
)
AS
BEGIN
	SET NOCOUNT ON;

	select @모집사원코드 = isnull(@모집사원코드, '')
	select @월납시작금액 = @월납시작금액 * 10000
	select @월납종료금액 = @월납종료금액 * 10000


	select	row_number() over(order by c.순서3, a.모집인사원코드) as SEQ
			, b.본부, b.본부명, b.지사, b.지사명, b.지점, b.지점명, b.사원코드, b.사원명
			, a.보험사코드, s1.NM_CODE as 보험사명, a.증권번호, a.원보험료 as 보험료, a.월납P
			, G.납입주기 as 납입방법, G.보종코드, s2.NM_CODE as 보종명, G.상품명
			, G.계약일자, G.계약자명, G.주피보험자명 as 피보험자명
	from	계약_장기신계약업로드 as a (nolock)
			left outer join 계약마스터 as G (nolock)
			on a.보험사코드 = G.보험사코드
			and a.증권번호 = G.증권번호

			left outer join 사원마스터v as b
			on a.모집인사원코드 = b.사원코드

			left outer join F_ORG_TopDown_현시점(@점포코드) as c
			on b.팀 = c.점포코드

			left outer join SY_HRCODE as s1 (nolock)
			on a.보험사코드 = s1.CD_CODE
			and s1.CL_CODE = 'IS01'

			left outer join SY_HRCODE as s2 (nolock)
			on G.보종코드 = s2.CD_CODE
			and s2.CL_CODE = 'IS22'
	where	left(a.보험사코드, 4) = 'ISR1'
	and		G.납입주기 = '월납'
	and		left(a.계약일자, 6) = @계약년월

	and		case when left(a.보험사코드, 4) = 'ISR2' and G.보종코드 = '일반' then '0' else '1' end
		=	case when left(a.보험사코드, 4) = 'ISR2' and G.보종코드 = '일반' then '1' else '1' end
	
	and		case when @월납조회여부 = 'F' then '1'
			else
				case
				when	left(a.보험사코드, 4) = 'ISR1' and G.납입주기 = '월납' and G.보종코드 = '생종' and a.월납P >= @월납시작금액
					or	left(a.보험사코드, 4) = 'ISR1' and G.납입주기 = '월납' and G.보종코드 = '생연' and a.월납P >= @월납종료금액
				then	'1'
				else	'1'
				end
			end
		=	case when @월납조회여부 = 'F' then '1'
			else
				case
				when	left(a.보험사코드, 4) = 'ISR1' and G.납입주기 = '월납' and G.보종코드 = '생종' and a.월납P >= @월납시작금액
					or	left(a.보험사코드, 4) = 'ISR1' and G.납입주기 = '월납' and G.보종코드 = '생연' and a.월납P >= @월납종료금액
				then	'1'
				else	'0'
				end
			end

	and		case when @모집사원코드 = '' or @모집사원코드 = '%' then '1' else b.사원코드 end
		=	case when @모집사원코드 = '' or @모집사원코드 = '%' then '1' else @모집사원코드 end

	and		case when @점포유형 = '' or @점포유형 = '%' then '1' else c.점포유형 end
		=	case when @점포유형 = '' or @점포유형 = '%' then '1' else @점포유형 end
	order by c.순서3, a.모집인사원코드
END
