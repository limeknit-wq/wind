-- =============================================
-- Author:		오종민
-- Create date: 2016.04.22
-- Description:	지급월별 분할지급 총액 조회

-- exec P_DistributeTargetSecurity_지급월별분할지급총액_조회 '0000000001', '201604', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_DistributeTargetSecurity_지급월별분할지급총액_조회](
	@점포코드	varchar(10)	= ''
	, @지급년월	varchar(6)	= ''
	, @사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @사원코드 = isnull(@사원코드, '')

    select	a.PAY_YYMM as 분급지급년월, b.본부명, b.지사명, b.지점명
			, a.NO_EMP as 사원코드, isnull((select 사원명 from 사원마스터 (nolock) where 사원코드 = a.NO_EMP), '') as 사원명
			, isnull(PT.PREMIUM_TOTAL, 0) as 분급수수료총액
			, isnull(PH.DIVIED_AMOUNT, 0) as 누적분할지급총액
			, isnull(CU.CURDIV_AMOUNT, 0) as 당월분할지급총액
			, isnull(PT.PREMIUM_TOTAL, 0) - isnull(PH.DIVIED_AMOUNT, 0) as 미지급총액
			, a.DIVIED_SUM as 차감분할지급액, a.RETURN_SUM as 환수발생잔액지급액
			, a.EXCEPT_SUM as 제외대상잔액지급액, a.PAY_TOTAL as 분할지급총액
			, isnull(c.CLOSE_YN, 'F') as 마감여부
	from	BR_DIVIEDPAY_TOTALAMOUNT as a
			inner join F_ORG_TopDown(@점포코드) as b
			on a.CD_BRANCH = b.점포코드
			left outer join BR_DIVIEDPAY_CLOSE c
			on a.PAY_YYMM = c.PAY_YYMM

			-- 2015.12.24 분급할 수수료총액
			left outer join	(
				select	NO_EMP
				,		PREMIUM_TOTAL = sum(PREMIUM_TOTAL)
				from	BR_DIVIEDPAY_TARGET_ROWDATA
				where	YN_TARGET = 'T'
				group by NO_EMP
			) as PT
			on a.NO_EMP = PT.NO_EMP

			-- 2015.12.24 분할지급한 누적총액
			/*left outer join	(
				select	NO_EMP
						, DIVIED_AMOUNT = sum(case when PAY_YYMM = EXP_YYMM then DIVIED_AMOUNT + HOLD_AMOUNT else DIVIED_AMOUNT end)
				from	BR_DIVIEDPAY_HISTORY
				where	PAY_YYMM <= @지급년월
				and		YN_FINISH = 'T'
				group by NO_EMP
			) as PH
			on a.NO_EMP = PH.NO_EMP
			*/

			--2015.12.24		분할지급한 누적총액
			LEFT OUTER JOIN	(
							SELECT	A.NO_EMP
							,		SUM(A.DIVIED_AMOUNT)	AS DIVIED_AMOUNT
							FROM	(
									--분할지급건만
									SELECT	NO_EMP
									,		DIVIED_AMOUNT	=	SUM(DIVIED_AMOUNT)
									FROM	BR_DIVIEDPAY_HISTORY
									WHERE	PAY_YYMM <= @지급년월
									AND		ISNULL(EXP_YYMM, '') = ''
									AND		YN_FINISH = 'T'
									GROUP BY NO_EMP
									UNION ALL
									--환수 또는 제외처리건만
									SELECT	NO_EMP
									,		DIVIED_AMOUNT	=	SUM(DIVIED_AMOUNT + HOLD_AMOUNT)
									FROM	BR_DIVIEDPAY_HISTORY
									WHERE	PAY_YYMM <= @지급년월
									AND		PAY_YYMM = EXP_YYMM
									AND		YN_FINISH = 'T'
									GROUP BY NO_EMP
									)	A
							GROUP BY A.NO_EMP
							)				PH	ON	a.NO_EMP = PH.NO_EMP



			-- 2015.12.24 당월 분할지급한 금액
			left outer join	(
				select	NO_EMP
						, CURDIV_AMOUNT = sum(DIVIED_AMOUNT)
				from	BR_DIVIEDPAY_HISTORY
				where	PAY_YYMM = @지급년월
				and		YN_TARGET = 'T'
				and		YN_FINISH = 'T'
				group by NO_EMP
			) as CU
			on a.NO_EMP = CU.NO_EMP
	where	a.PAY_YYMM = @지급년월
	and		case when @사원코드 = '' OR @사원코드 = '%' then '1' ELSE a.NO_EMP END
		=	case when @사원코드 = '' OR @사원코드 = '%' then '1' ELSE @사원코드 END
	order by b.순서1
END

