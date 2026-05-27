
-- =============================================
-- Author:		오종민
-- Create date: 2016.04.18
-- Description:	분급대상 증권 등록 - 조회(분급처리대상건)

-- exec P_DistributeTargetSecurity_분급대상증권_조회 '0', '0000000001', '201608', '201609', ''
-- =============================================
CREATE PROC [dbo].[P_DistributeTargetSecurity_분급대상증권_조회](
	@조회구분		varchar(10)	= ''
	, @점포코드		varchar(10)	= ''
	, @업적시작년월	varchar(6)	= ''	-- 분급처리시작년월
	, @업적종료년월	varchar(6)	= ''	-- 분급처리시작년월
	, @사원코드		varchar(10)	= ''
)
AS

BEGIN
	SET NOCOUNT ON;

	select @사원코드 = isnull(@사원코드, '')

	if @조회구분 = '0' -- 지급대상 조회
	begin
		select	b.지점명, a.S_PAYYYMM as 업적년월, a.CD_BRANCH as 점포코드
				, a.ISRCORPCD as 보험사코드, isnull(s1.NM_CODE, '') as 보험사명
				, a.CONTACTNO as 증권번호, a.CONTACTDT as 계약일자, a.BOJONG_CODE as 보종코드
				, a.NO_EMP as 사원코드, a.NM_KORNAME as 사원명
				, a.PAIDMETHOD as 납입방법, a.INSURANCEFEE as 월보험료, a.CONVERTFEE as 환산보험료
				, a.PREMIUM_TOTAL as 분급총수수료, a.YN_TARGET as 대상여부
				, (select count(*) from BR_DIVIEDPAY_HISTORY where ISRCORPCD = a.ISRCORPCD and CONTACTNO = a.CONTACTNO) as 이력수
		from	BR_DIVIEDPAY_TARGET_ROWDATA as a

				inner join 사원마스터V as b
				on a.NO_EMP = b.사원코드

				inner join F_ORG_TopDown(@점포코드) as c
				on b.직상점포코드 = c.점포코드

				left outer join SY_HRCODE as s1
				on a.ISRCORPCD = s1.CD_CODE
				and s1.CL_CODE = 'IS01'
		where	a.S_PAYYYMM between @업적시작년월 and @업적종료년월

		and		case when @사원코드 = '' or @사원코드 = '%' then '1' else a.NO_EMP end
			=	case when @사원코드 = '' or @사원코드 = '%' then '1' else @사원코드 end

		order by c.순서3
	end -- end of if @조회구분 = '0'

	if @조회구분 = '1' -- 환수대상 조회
	begin
		select	b.지점명, a.RTN_YYMM as 환수처리분급년월, a.CD_BRANCH as 점포코드
				, a.ISRCORPCD as 보험사코드, isnull(s1.NM_CODE, '') as 보험사명
				, a.CONTACTNO as 증권번호, a.CONTACTDT as 계약일자, a.BOJONG_CODE as 보종코드
				, a.NO_EMP as 사원코드, a.NM_KORNAME as 사원명
				, a.PAIDMETHOD as 납입방법, a.INSURANCEFEE as 월보험료, a.CONVERTFEE as 환산보험료
				, a.RETURN_TOTAL as 환산총수수료, 'T' AS 대상여부
		from	BR_DIVIEDRETURN_TARGET_ROWDATA as a

				inner join 사원마스터V as b
				on a.NO_EMP = b.사원코드

				inner join F_ORG_TopDown(@점포코드) as c
				on b.직상점포코드 = c.점포코드

				left outer join SY_HRCODE as s1
				on a.ISRCORPCD = s1.CD_CODE
				and s1.CL_CODE = 'IS01'
		where	a.RTN_YYMM between @업적시작년월 and @업적종료년월

		and		case when @사원코드 = '' or @사원코드 = '%' then '1' else a.NO_EMP end
			=	case when @사원코드 = '' or @사원코드 = '%' then '1' else @사원코드 end

		order by c.순서3
	end -- end of if @조회구분 = '1'
END
