

-- =============================================
-- Author:		오종민
-- Create date: 2016.04.18
-- Description:	분급대상 증권 등록 - 조회(분급대상선정을 위한 신계약,환수,부활)

-- exec P_DistributeTargetSecurity_신계약_환수부활_조회 '0', '0000000001', '', '20150601', '20150630'
-- exec P_DistributeTargetSecurity_신계약_환수부활_조회 '1', '0000000001', '', '20150601', '20150630'
-- select * from AC_ROWRECORD_ISR100_TABLE01 where T01_F03 between '20150601' and '20150630' and CONTACTNO in ('101864940', '11879959')
-- select * from AC_ROWRECORD_ISR100_TABLE02 where T02_F03 between '20150601' and '20150630'
-- =============================================

CREATE PROC [dbo].[P_DistributeTargetSecurity_신계약_환수부활_조회](
	@조회구분		varchar(10)	= ''
	, @점포코드		varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''

	, @계약시작일자	varchar(8)	= ''	-- 계약일자(FROM)
	, @계약종료일자	varchar(8)	= ''	-- 계약일자(TO)
)
AS

BEGIN
	SET NOCOUNT ON;

	if @조회구분 = '0' -- 신계약 조회
	begin
		select	'0' as 분급대상, a.ACCYYMM as 업적년월, a.CONTACTNO as 증권번호, a.SEQNO as 순번, a.CD_BRANCH_M as 점포코드
				, a.ISRCORPCD as 보험사코드, isnull((select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = a.ISRCORPCD), '') as 보험사명
				, b.본부명, b.지사명, b.지점명
				, a.NO_EMP_M as 모집인사원코드, a.NM_EMP_M as 모집인사원명, a.T01_F01 as FP코드, a.T01_F02 as FP명
				, a.T01_F03 as 계약일자, a.T01_F04 as 계약자명, a.T01_F05 as 피보험자, a.T01_F06 as 상품명, a.T01_F07 as 납입방법
				, a.T01_F08 as 합계보험료, a.T01_F09 as 월납기준보험료, a.T01_F10 as 환산성적
				, a.T01_F11 as 모집수당, a.T01_F12 as 비월납수당, a.T01_F13 as 선지급수당
				, a.T01_F14 as 성과수수료, a.T01_F15 as 미임차수수료, a.T01_F16 as 기타수수료, a.T01_F17 as 수수료합계
				, a.T01_F18 as 비고
				, case when isnull(c.CONTACTNO, '') <> '' then 'T' else 'F' end as 지급대상등록여부
		from	AC_ROWRECORD_ISR100_TABLE01 as a
				inner join F_ORG_TopDown_현시점(@점포코드) as b
				on a.CD_BRANCH_M = b.점포코드
				-- 미등록건만 조회
				left outer join BR_DIVIEDPAY_TARGET_ROWDATA as c (nolock)
				on a.ISRCORPCD = c.ISRCORPCD
				and a.CONTACTNO = c.CONTACTNO
		where	c.CONTACTNO IS NULL

		-- 생보전체, 손보전체
		and		(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(a.ISRCORPCD, 4)
																	else a.ISRCORPCD
																	end
																end)
			=	(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(@보험사코드, 4)
																	else @보험사코드
																	end
																end)

		and		a.T01_F03 between @계약시작일자 and @계약종료일자
		order by b.순서1
	end -- end of if @조회구분 = '0'

	if @조회구분 = '1' -- 환수/부활 조회
	begin
		select	'0' as 분급대상, a.ACCYYMM as 업적년월, a.CONTACTNO as 증권번호, a.SEQNO as 순번, a.CD_BRANCH_M as 점포코드
				, a.ISRCORPCD as 보험사코드, isnull((select NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = a.ISRCORPCD), '') as 보험사명
				, b.본부명, b.지사명, b.지점명
				, a.NO_EMP_M as 모집인사원코드, a.NM_EMP_M as 모집인사원명, a.T02_F01 as FP코드, a.T02_F02 as FP명
				, a.T02_F03 as 계약일자, a.T02_F04 as 계약자명, a.T02_F05 as 상품명, a.T02_F06 as 납입방법
				, a.T02_F07 as 최종월도, a.T02_F08 as 납입회차, a.T02_F09 as 보험료
				, a.T02_F10 as 환산성적, a.T02_F11 as 환수부활환산, a.T02_F12 as 환수사유
				, a.T02_F13 as 수당환수, a.T02_F14 as 성적수당환수, a.T02_F15 as 환수합계, a.T02_F16 as 비고
				, case when isnull(c.CONTACTNO, '') <> '' then 'T' else 'F' end as 지급대상등록여부
				, case when isnull(d.CONTACTNO, '') <> '' then 'T' else 'F' end as 환수대상등록여부
		from	AC_ROWRECORD_ISR100_TABLE02	as a
				inner join F_ORG_TopDown_현시점(@점포코드) as b
				on a.CD_BRANCH_M = b.점포코드
				-- 분할로 등록된 건만 조회
				inner join BR_DIVIEDPAY_TARGET_ROWDATA as c (nolock)
				on a.ISRCORPCD = c.ISRCORPCD
				and a.CONTACTNO = c.CONTACTNO
				left outer join BR_DIVIEDRETURN_TARGET_ROWDATA as d (nolock)
				on a.ISRCORPCD = d.ISRCORPCD
				and a.CONTACTNO = d.CONTACTNO
		where	d.CONTACTNO IS NULL

		-- 생보전체, 손보전체
		and		(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(a.ISRCORPCD, 4)
																	else a.ISRCORPCD
																	end
																end)
			=	(case when @보험사코드 = '' OR @보험사코드 = '%' then '1'
																else
																	case when @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																	then left(@보험사코드, 4)
																	else @보험사코드
																	end
																end)

		and		a.T02_F03 between @계약시작일자 and @계약종료일자
		order by b.순서1
	end -- end of if @조회구분 = '1'
END
