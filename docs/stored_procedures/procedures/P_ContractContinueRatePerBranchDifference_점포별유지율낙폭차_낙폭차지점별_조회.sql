-- =============================================
-- Author:		오종민
-- Create date: 2016.11.21
-- Description:	점포별 유지율 낙폭차(본사용) 지점별(낙폭차) 조회

/*
	-- 월납P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_낙폭차지점별_조회 '0000000001', '', '201608', 'A'

	-- 환산/수정P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_낙폭차지점별_조회 '0000000001', '', '201608', 'B'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_낙폭차지점별_조회](
	@점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''
	, @기준년월			varchar(6)	= ''
	, @보험료금액구분	varchar(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n유지시작회차		int
		, @n유지종료회차	int

		, @n본부코드		varchar(10)		= ''
		, @n지사코드		varchar(10)		= ''
		, @n지점코드		varchar(10)		= ''

	select @n유지시작회차	= 2
	select @n유지종료회차	= 26

	select @사원코드		= isnull(@사원코드, '')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	select	@n본부코드		= isnull(본부, '')
			, @n지사코드	= isnull(지사, '')
			, @n지점코드	= isnull(지점, '')
	from	점포마스터_시점별v
	where	점포코드 = @점포코드
	and		@기준년월 between 시작년월 and 종료년월


	-- 유지 데이터 기본 데이터 집계
	select	기준년월, 당월연체구분, 보험료금액구분
			, 본부코드, 지사코드, 지점코드, 팀코드
			, 본부명, 지사명, 지점명, 팀명
			, 사원코드, 사원명
			, 보험사코드, 성립료전체, 유지료전체, 유지회차
	into	#계약마스터_일자별유지내역
	from	계약마스터_일자별유지내역
	where	기준년월		= @기준년월
	and		보험료금액구분	= @보험료금액구분
	and		유지회차 between @n유지시작회차 and @n유지종료회차
	and		사원코드 like @사원코드 + '%'


	-- 연체 내역 재집계(전체)
	select	'1' as 본부코드, '2' as 지사코드, '3' as 지점코드, '회사전체' as 본부명, '' as 지사명, '' as 지점명, 0 as 순서3

			-- 생보
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 성립료전체 else 0 end) as 생보_성립료_02
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 유지료전체 else 0 end) as 생보_유지료_02
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_02

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 성립료전체 else 0 end) as 생보_성립료_04
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 유지료전체 else 0 end) as 생보_유지료_04
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_04

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 성립료전체 else 0 end) as 생보_성립료_07
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 유지료전체 else 0 end) as 생보_유지료_07
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_07

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 성립료전체 else 0 end) as 생보_성립료_13
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 유지료전체 else 0 end) as 생보_유지료_13
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_13

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 성립료전체 else 0 end) as 생보_성립료_18
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 유지료전체 else 0 end) as 생보_유지료_18
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_18

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 성립료전체 else 0 end) as 생보_성립료_25
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 유지료전체 else 0 end) as 생보_유지료_25
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_25

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 생보_성립료_0206
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 생보_유지료_0206
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0206

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 생보_성립료_0213
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 생보_유지료_0213
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0213

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 성립료전체 else 0 end) as 생보_성립료_0218
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 유지료전체 else 0 end) as 생보_유지료_0218
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0218

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 성립료전체 else 0 end) as 생보_성립료_0225
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 유지료전체 else 0 end) as 생보_유지료_0225
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0225

			-- 손보
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 성립료전체 else 0 end) as 손보_성립료_02
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 유지료전체 else 0 end) as 손보_유지료_02
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_02

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 성립료전체 else 0 end) as 손보_성립료_04
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 유지료전체 else 0 end) as 손보_유지료_04
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_04

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 성립료전체 else 0 end) as 손보_성립료_07
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 유지료전체 else 0 end) as 손보_유지료_07
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_07

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 성립료전체 else 0 end) as 손보_성립료_13
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 유지료전체 else 0 end) as 손보_유지료_13
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_13

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 손보_성립료_0206
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 손보_유지료_0206
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0206

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 손보_성립료_0213
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 손보_유지료_0213
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0213
	into	#계약마스터_일자별유지내역_연체_GRP_전체
	from	#계약마스터_일자별유지내역
	where	당월연체구분 = 'B'

	-- 당월 내역 재집계(전체)
	select	'1' as 본부코드, '2' as 지사코드, '3' as 지점코드, '회사전체' as 본부명, '' as 지사명, '' as 지점명, 0 as 순서3

			-- 생보
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 성립료전체 else 0 end) as 생보_성립료_03
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 유지료전체 else 0 end) as 생보_유지료_03
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_03

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 성립료전체 else 0 end) as 생보_성립료_05
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 유지료전체 else 0 end) as 생보_유지료_05
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_05

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 성립료전체 else 0 end) as 생보_성립료_08
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 유지료전체 else 0 end) as 생보_유지료_08
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_08

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 성립료전체 else 0 end) as 생보_성립료_14
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 유지료전체 else 0 end) as 생보_유지료_14
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_14

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 성립료전체 else 0 end) as 생보_성립료_19
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 유지료전체 else 0 end) as 생보_유지료_19
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_19

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 성립료전체 else 0 end) as 생보_성립료_26
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 유지료전체 else 0 end) as 생보_유지료_26
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_26

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 생보_성립료_0307
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 생보_유지료_0307
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0307

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 생보_성립료_0314
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 생보_유지료_0314
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0314

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 성립료전체 else 0 end) as 생보_성립료_0319
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 유지료전체 else 0 end) as 생보_유지료_0319
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0319

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 성립료전체 else 0 end) as 생보_성립료_0326
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 유지료전체 else 0 end) as 생보_유지료_0326
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0326

			-- 손보
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 성립료전체 else 0 end) as 손보_성립료_03
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 유지료전체 else 0 end) as 손보_유지료_03
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_03

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 성립료전체 else 0 end) as 손보_성립료_05
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 유지료전체 else 0 end) as 손보_유지료_05
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_05

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 성립료전체 else 0 end) as 손보_성립료_08
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 유지료전체 else 0 end) as 손보_유지료_08
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_08

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 성립료전체 else 0 end) as 손보_성립료_14
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 유지료전체 else 0 end) as 손보_유지료_14
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_14

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 손보_성립료_0307
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 손보_유지료_0307
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0307

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 손보_성립료_0314
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 손보_유지료_0314
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0314
	into	#계약마스터_일자별유지내역_당월_GRP_전체
	from	#계약마스터_일자별유지내역
	where	당월연체구분 = 'A'


	-- 연체 내역 재집계
	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, b.순서3

			-- 생보
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 성립료전체 else 0 end) as 생보_성립료_02
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 유지료전체 else 0 end) as 생보_유지료_02
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_02

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 성립료전체 else 0 end) as 생보_성립료_04
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 유지료전체 else 0 end) as 생보_유지료_04
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_04

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 성립료전체 else 0 end) as 생보_성립료_07
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 유지료전체 else 0 end) as 생보_유지료_07
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_07

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 성립료전체 else 0 end) as 생보_성립료_13
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 유지료전체 else 0 end) as 생보_유지료_13
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_13

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 성립료전체 else 0 end) as 생보_성립료_18
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 유지료전체 else 0 end) as 생보_유지료_18
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_18

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 성립료전체 else 0 end) as 생보_성립료_25
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 유지료전체 else 0 end) as 생보_유지료_25
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_25

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 생보_성립료_0206
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 생보_유지료_0206
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0206

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 생보_성립료_0213
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 생보_유지료_0213
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0213

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 성립료전체 else 0 end) as 생보_성립료_0218
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 유지료전체 else 0 end) as 생보_유지료_0218
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0218

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 성립료전체 else 0 end) as 생보_성립료_0225
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 유지료전체 else 0 end) as 생보_유지료_0225
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0225

			-- 손보
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 성립료전체 else 0 end) as 손보_성립료_02
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 유지료전체 else 0 end) as 손보_유지료_02
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_02

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 성립료전체 else 0 end) as 손보_성립료_04
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 유지료전체 else 0 end) as 손보_유지료_04
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_04

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 성립료전체 else 0 end) as 손보_성립료_07
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 유지료전체 else 0 end) as 손보_유지료_07
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_07

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 성립료전체 else 0 end) as 손보_성립료_13
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 유지료전체 else 0 end) as 손보_유지료_13
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_13

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 손보_성립료_0206
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 손보_유지료_0206
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0206

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 손보_성립료_0213
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 손보_유지료_0213
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0213
	into	#계약마스터_일자별유지내역_연체_GRP
	from	#계약마스터_일자별유지내역 as a
			inner join 점포마스터 as b (nolock)
			on a.지점코드 = b.점포코드
	where	당월연체구분 = 'B'
	and		본부코드 like @n본부코드 + '%'
	and		지사코드 like @n지사코드 + '%'
	and		지점코드 like @n지점코드 + '%'
	group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, b.순서3

	-- 당월 내역 재집계
	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, b.순서3

			-- 생보
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 성립료전체 else 0 end) as 생보_성립료_03
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 유지료전체 else 0 end) as 생보_유지료_03
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_03

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 성립료전체 else 0 end) as 생보_성립료_05
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 유지료전체 else 0 end) as 생보_유지료_05
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_05

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 성립료전체 else 0 end) as 생보_성립료_08
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 유지료전체 else 0 end) as 생보_유지료_08
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_08

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 성립료전체 else 0 end) as 생보_성립료_14
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 유지료전체 else 0 end) as 생보_유지료_14
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_14

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 성립료전체 else 0 end) as 생보_성립료_19
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 유지료전체 else 0 end) as 생보_유지료_19
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_19

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 성립료전체 else 0 end) as 생보_성립료_26
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 유지료전체 else 0 end) as 생보_유지료_26
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_26

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 생보_성립료_0307
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 생보_유지료_0307
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0307

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 생보_성립료_0314
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 생보_유지료_0314
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0314

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 성립료전체 else 0 end) as 생보_성립료_0319
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 유지료전체 else 0 end) as 생보_유지료_0319
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0319

			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 성립료전체 else 0 end) as 생보_성립료_0326
			, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 유지료전체 else 0 end) as 생보_유지료_0326
			, convert(numeric(18, 1), 0.0)																			as 생보_유지율_0326

			-- 손보
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 성립료전체 else 0 end) as 손보_성립료_03
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 유지료전체 else 0 end) as 손보_유지료_03
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_03

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 성립료전체 else 0 end) as 손보_성립료_05
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 유지료전체 else 0 end) as 손보_유지료_05
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_05

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 성립료전체 else 0 end) as 손보_성립료_08
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 유지료전체 else 0 end) as 손보_유지료_08
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_08

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 성립료전체 else 0 end) as 손보_성립료_14
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 유지료전체 else 0 end) as 손보_유지료_14
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_14

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 손보_성립료_0307
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 손보_유지료_0307
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0307

			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 손보_성립료_0314
			, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 손보_유지료_0314
			, convert(numeric(18, 1), 0.0)																			as 손보_유지율_0314
	into	#계약마스터_일자별유지내역_당월_GRP
	from	#계약마스터_일자별유지내역 as a
			inner join 점포마스터 as b (nolock)
			on a.지점코드 = b.점포코드
	where	당월연체구분 = 'A'
	and		본부코드 like @n본부코드 + '%'
	and		지사코드 like @n지사코드 + '%'
	and		지점코드 like @n지점코드 + '%'
	group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, b.순서3


	-- 연체 유지율 계산(전체)
	update	a
	set		-- 2회차
			생보_유지율_02		= case	when 생보_유지료_02 > 생보_성립료_02
										then
											100
										else
											case	when isnull(생보_성립료_02, 0) = 0
													then
														0
													else
														round(생보_유지료_02 / 생보_성립료_02 * 100, 1)
													end
										end

			-- 4회차
			, 생보_유지율_04	= case	when 생보_유지료_04 > 생보_성립료_04
										then
											100
										else
											case	when isnull(생보_성립료_04, 0) = 0
													then
														0
													else
														round(생보_유지료_04 / 생보_성립료_04 * 100, 1)
													end
										end

			-- 7회차
			, 생보_유지율_07	= case	when 생보_유지료_07 > 생보_성립료_07
										then
											100
										else
											case	when isnull(생보_성립료_07, 0) = 0
													then
														0
													else
														round(생보_유지료_07 / 생보_성립료_07 * 100, 1)
													end
										end

			-- 13회차
			, 생보_유지율_13	= case	when 생보_유지료_13 > 생보_성립료_13
										then
											100
										else
											case	when isnull(생보_성립료_13, 0) = 0
													then
														0
													else
														round(생보_유지료_13 / 생보_성립료_13 * 100, 1)
													end
										end

			-- 18회차
			, 생보_유지율_18	= case	when 생보_유지료_18 > 생보_성립료_18
										then
											100
										else
											case	when isnull(생보_성립료_18, 0) = 0
													then
														0
													else
														round(생보_유지료_18 / 생보_성립료_18 * 100, 1)
													end
										end

			-- 25회차
			, 생보_유지율_25	= case	when 생보_유지료_25 > 생보_성립료_25
										then
											100
										else
											case	when isnull(생보_성립료_25, 0) = 0
													then
														0
													else
														round(생보_유지료_25 / 생보_성립료_25 * 100, 1)
													end
										end

			-- 2~6회차
			, 생보_유지율_0206	= case	when 생보_유지료_0206 > 생보_성립료_0206
										then
											100
										else
											case	when isnull(생보_성립료_0206, 0) = 0
													then
														0
													else
														round(생보_유지료_0206 / 생보_성립료_0206 * 100, 1)
													end
										end

			-- 2~13회차
			, 생보_유지율_0213	= case	when 생보_유지료_0213 > 생보_성립료_0213
										then
											100
										else
											case	when isnull(생보_성립료_0213, 0) = 0
													then
														0
													else
														round(생보_유지료_0213 / 생보_성립료_0213 * 100, 1)
													end
										end

			-- 2~18회차
			, 생보_유지율_0218	= case	when 생보_유지료_0218 > 생보_성립료_0218
										then
											100
										else
											case	when isnull(생보_성립료_0218, 0) = 0
													then
														0
													else
														round(생보_유지료_0218 / 생보_성립료_0218 * 100, 1)
													end
										end

			-- 2~25회차
			, 생보_유지율_0225	= case	when 생보_유지료_0225 > 생보_성립료_0225
										then
											100
										else
											case	when isnull(생보_성립료_0225, 0) = 0
													then
														0
													else
														round(생보_유지료_0225 / 생보_성립료_0225 * 100, 1)
													end
										end

			/* 손보 */
			-- 2회차
			, 손보_유지율_02	= case	when 손보_유지료_02 > 손보_성립료_02
										then
											100
										else
											case	when isnull(손보_성립료_02, 0) = 0
													then
														0
													else
														round(손보_유지료_02 / 손보_성립료_02 * 100, 1)
													end
										end

			-- 4회차
			, 손보_유지율_04	= case	when 손보_유지료_04 > 손보_성립료_04
										then
											100
										else
											case	when isnull(손보_성립료_04, 0) = 0
													then
														0
													else
														round(손보_유지료_04 / 손보_성립료_04 * 100, 1)
													end
										end

			-- 7회차
			, 손보_유지율_07	= case	when 손보_유지료_07 > 손보_성립료_07
										then
											100
										else
											case	when isnull(손보_성립료_07, 0) = 0
													then
														0
													else
														round(손보_유지료_07 / 손보_성립료_07 * 100, 1)
													end
										end

			-- 13회차
			, 손보_유지율_13	= case	when 손보_유지료_13 > 손보_성립료_13
										then
											100
										else
											case	when isnull(손보_성립료_13, 0) = 0
													then
														0
													else
														round(손보_유지료_13 / 손보_성립료_13 * 100, 1)
													end
										end

			-- 2~6회차
			, 손보_유지율_0206	= case	when 손보_유지료_0206 > 손보_성립료_0206
										then
											100
										else
											case	when isnull(손보_성립료_0206, 0) = 0
													then
														0
													else
														round(손보_유지료_0206 / 손보_성립료_0206 * 100, 1)
													end
										end

			-- 2~13회차
			, 손보_유지율_0213	= case	when 손보_유지료_0213 > 손보_성립료_0213
										then
											100
										else
											case	when isnull(손보_성립료_0213, 0) = 0
													then
														0
													else
														round(손보_유지료_0213 / 손보_성립료_0213 * 100, 1)
													end
										end
	from	#계약마스터_일자별유지내역_연체_GRP_전체 as a

	-- 당월 유지율 계산(전체)
	update	a
	set		-- 3회차
			생보_유지율_03		= case	when 생보_유지료_03 > 생보_성립료_03
										then
											100
										else
											case	when isnull(생보_성립료_03, 0) = 0
													then
														0
													else
														round(생보_유지료_03 / 생보_성립료_03 * 100, 1)
													end
										end

			-- 5회차
			, 생보_유지율_05	= case	when 생보_유지료_05 > 생보_성립료_05
										then
											100
										else
											case	when isnull(생보_성립료_05, 0) = 0
													then
														0
													else
														round(생보_유지료_05 / 생보_성립료_05 * 100, 1)
													end
										end

			-- 8회차
			, 생보_유지율_08	= case	when 생보_유지료_08 > 생보_성립료_08
										then
											100
										else
											case	when isnull(생보_성립료_08, 0) = 0
													then
														0
													else
														round(생보_유지료_08 / 생보_성립료_08 * 100, 1)
													end
										end

			-- 14회차
			, 생보_유지율_14	= case	when 생보_유지료_14 > 생보_성립료_14
										then
											100
										else
											case	when isnull(생보_성립료_14, 0) = 0
													then
														0
													else
														round(생보_유지료_14 / 생보_성립료_14 * 100, 1)
													end
										end

			-- 19회차
			, 생보_유지율_19	= case	when 생보_유지료_19 > 생보_성립료_19
										then
											100
										else
											case	when isnull(생보_성립료_19, 0) = 0
													then
														0
													else
														round(생보_유지료_19 / 생보_성립료_19 * 100, 1)
													end
										end

			-- 26회차
			, 생보_유지율_26	= case	when 생보_유지료_26 > 생보_성립료_26
										then
											100
										else
											case	when isnull(생보_성립료_26, 0) = 0
													then
														0
													else
														round(생보_유지료_26 / 생보_성립료_26 * 100, 1)
													end
										end

			-- 3~7회차
			, 생보_유지율_0307	= case	when 생보_유지료_0307 > 생보_성립료_0307
										then
											100
										else
											case	when isnull(생보_성립료_0307, 0) = 0
													then
														0
													else
														round(생보_유지료_0307 / 생보_성립료_0307 * 100, 1)
													end
										end

			-- 3~14회차
			, 생보_유지율_0314	= case	when 생보_유지료_0314 > 생보_성립료_0314
										then
											100
										else
											case	when isnull(생보_성립료_0314, 0) = 0
													then
														0
													else
														round(생보_유지료_0314 / 생보_성립료_0314 * 100, 1)
													end
										end

			-- 3~19회차
			, 생보_유지율_0319	= case	when 생보_유지료_0319 > 생보_성립료_0319
										then
											100
										else
											case	when isnull(생보_성립료_0319, 0) = 0
													then
														0
													else
														round(생보_유지료_0319 / 생보_성립료_0319 * 100, 1)
													end
										end

			-- 3~26회차
			, 생보_유지율_0326	= case	when 생보_유지료_0326 > 생보_성립료_0326
										then
											100
										else
											case	when isnull(생보_성립료_0326, 0) = 0
													then
														0
													else
														round(생보_유지료_0326 / 생보_성립료_0326 * 100, 1)
													end
										end

			/* 손보 */
			-- 3회차
			, 손보_유지율_03	= case	when 손보_유지료_03 > 손보_성립료_03
										then
											100
										else
											case	when isnull(손보_성립료_03, 0) = 0
													then
														0
													else
														round(손보_유지료_03 / 손보_성립료_03 * 100, 1)
													end
										end

			-- 5회차
			, 손보_유지율_05	= case	when 손보_유지료_05 > 손보_성립료_05
										then
											100
										else
											case	when isnull(손보_성립료_05, 0) = 0
													then
														0
													else
														round(손보_유지료_05 / 손보_성립료_05 * 100, 1)
													end
										end

			-- 8회차
			, 손보_유지율_08	= case	when 손보_유지료_08 > 손보_성립료_08
										then
											100
										else
											case	when isnull(손보_성립료_08, 0) = 0
													then
														0
													else
														round(손보_유지료_08 / 손보_성립료_08 * 100, 1)
													end
										end

			-- 14회차
			, 손보_유지율_14	= case	when 손보_유지료_14 > 손보_성립료_14
										then
											100
										else
											case	when isnull(손보_성립료_14, 0) = 0
													then
														0
													else
														round(손보_유지료_14 / 손보_성립료_14 * 100, 1)
													end
										end

			-- 3~7회차
			, 손보_유지율_0307	= case	when 손보_유지료_0307 > 손보_성립료_0307
										then
											100
										else
											case	when isnull(손보_성립료_0307, 0) = 0
													then
														0
													else
														round(손보_유지료_0307 / 손보_성립료_0307 * 100, 1)
													end
										end

			-- 3~14회차
			, 손보_유지율_0314	= case	when 손보_유지료_0314 > 손보_성립료_0314
										then
											100
										else
											case	when isnull(손보_성립료_0314, 0) = 0
													then
														0
													else
														round(손보_유지료_0314 / 손보_성립료_0314 * 100, 1)
													end
										end
	from	#계약마스터_일자별유지내역_당월_GRP_전체 as a

	-- 연체 유지율 계산
	update	a
	set		-- 2회차
			생보_유지율_02		= case	when 생보_유지료_02 > 생보_성립료_02
										then
											100
										else
											case	when isnull(생보_성립료_02, 0) = 0
													then
														0
													else
														round(생보_유지료_02 / 생보_성립료_02 * 100, 1)
													end
										end

			-- 4회차
			, 생보_유지율_04	= case	when 생보_유지료_04 > 생보_성립료_04
										then
											100
										else
											case	when isnull(생보_성립료_04, 0) = 0
													then
														0
													else
														round(생보_유지료_04 / 생보_성립료_04 * 100, 1)
													end
										end

			-- 7회차
			, 생보_유지율_07	= case	when 생보_유지료_07 > 생보_성립료_07
										then
											100
										else
											case	when isnull(생보_성립료_07, 0) = 0
													then
														0
													else
														round(생보_유지료_07 / 생보_성립료_07 * 100, 1)
													end
										end

			-- 13회차
			, 생보_유지율_13	= case	when 생보_유지료_13 > 생보_성립료_13
										then
											100
										else
											case	when isnull(생보_성립료_13, 0) = 0
													then
														0
													else
														round(생보_유지료_13 / 생보_성립료_13 * 100, 1)
													end
										end

			-- 18회차
			, 생보_유지율_18	= case	when 생보_유지료_18 > 생보_성립료_18
										then
											100
										else
											case	when isnull(생보_성립료_18, 0) = 0
													then
														0
													else
														round(생보_유지료_18 / 생보_성립료_18 * 100, 1)
													end
										end

			-- 25회차
			, 생보_유지율_25	= case	when 생보_유지료_25 > 생보_성립료_25
										then
											100
										else
											case	when isnull(생보_성립료_25, 0) = 0
													then
														0
													else
														round(생보_유지료_25 / 생보_성립료_25 * 100, 1)
													end
										end

			-- 2~6회차
			, 생보_유지율_0206	= case	when 생보_유지료_0206 > 생보_성립료_0206
										then
											100
										else
											case	when isnull(생보_성립료_0206, 0) = 0
													then
														0
													else
														round(생보_유지료_0206 / 생보_성립료_0206 * 100, 1)
													end
										end

			-- 2~13회차
			, 생보_유지율_0213	= case	when 생보_유지료_0213 > 생보_성립료_0213
										then
											100
										else
											case	when isnull(생보_성립료_0213, 0) = 0
													then
														0
													else
														round(생보_유지료_0213 / 생보_성립료_0213 * 100, 1)
													end
										end

			-- 2~18회차
			, 생보_유지율_0218	= case	when 생보_유지료_0218 > 생보_성립료_0218
										then
											100
										else
											case	when isnull(생보_성립료_0218, 0) = 0
													then
														0
													else
														round(생보_유지료_0218 / 생보_성립료_0218 * 100, 1)
													end
										end

			-- 2~25회차
			, 생보_유지율_0225	= case	when 생보_유지료_0225 > 생보_성립료_0225
										then
											100
										else
											case	when isnull(생보_성립료_0225, 0) = 0
													then
														0
													else
														round(생보_유지료_0225 / 생보_성립료_0225 * 100, 1)
													end
										end

			/* 손보 */
			-- 2회차
			, 손보_유지율_02	= case	when 손보_유지료_02 > 손보_성립료_02
										then
											100
										else
											case	when isnull(손보_성립료_02, 0) = 0
													then
														0
													else
														round(손보_유지료_02 / 손보_성립료_02 * 100, 1)
													end
										end

			-- 4회차
			, 손보_유지율_04	= case	when 손보_유지료_04 > 손보_성립료_04
										then
											100
										else
											case	when isnull(손보_성립료_04, 0) = 0
													then
														0
													else
														round(손보_유지료_04 / 손보_성립료_04 * 100, 1)
													end
										end

			-- 7회차
			, 손보_유지율_07	= case	when 손보_유지료_07 > 손보_성립료_07
										then
											100
										else
											case	when isnull(손보_성립료_07, 0) = 0
													then
														0
													else
														round(손보_유지료_07 / 손보_성립료_07 * 100, 1)
													end
										end

			-- 13회차
			, 손보_유지율_13	= case	when 손보_유지료_13 > 손보_성립료_13
										then
											100
										else
											case	when isnull(손보_성립료_13, 0) = 0
													then
														0
													else
														round(손보_유지료_13 / 손보_성립료_13 * 100, 1)
													end
										end

			-- 2~6회차
			, 손보_유지율_0206	= case	when 손보_유지료_0206 > 손보_성립료_0206
										then
											100
										else
											case	when isnull(손보_성립료_0206, 0) = 0
													then
														0
													else
														round(손보_유지료_0206 / 손보_성립료_0206 * 100, 1)
													end
										end

			-- 2~13회차
			, 손보_유지율_0213	= case	when 손보_유지료_0213 > 손보_성립료_0213
										then
											100
										else
											case	when isnull(손보_성립료_0213, 0) = 0
													then
														0
													else
														round(손보_유지료_0213 / 손보_성립료_0213 * 100, 1)
													end
										end
	from	#계약마스터_일자별유지내역_연체_GRP as a

	-- 당월 유지율 계산
	update	a
	set		-- 3회차
			생보_유지율_03		= case	when 생보_유지료_03 > 생보_성립료_03
										then
											100
										else
											case	when isnull(생보_성립료_03, 0) = 0
													then
														0
													else
														round(생보_유지료_03 / 생보_성립료_03 * 100, 1)
													end
										end

			-- 5회차
			, 생보_유지율_05	= case	when 생보_유지료_05 > 생보_성립료_05
										then
											100
										else
											case	when isnull(생보_성립료_05, 0) = 0
													then
														0
													else
														round(생보_유지료_05 / 생보_성립료_05 * 100, 1)
													end
										end

			-- 8회차
			, 생보_유지율_08	= case	when 생보_유지료_08 > 생보_성립료_08
										then
											100
										else
											case	when isnull(생보_성립료_08, 0) = 0
													then
														0
													else
														round(생보_유지료_08 / 생보_성립료_08 * 100, 1)
													end
										end

			-- 14회차
			, 생보_유지율_14	= case	when 생보_유지료_14 > 생보_성립료_14
										then
											100
										else
											case	when isnull(생보_성립료_14, 0) = 0
													then
														0
													else
														round(생보_유지료_14 / 생보_성립료_14 * 100, 1)
													end
										end

			-- 19회차
			, 생보_유지율_19	= case	when 생보_유지료_19 > 생보_성립료_19
										then
											100
										else
											case	when isnull(생보_성립료_19, 0) = 0
													then
														0
													else
														round(생보_유지료_19 / 생보_성립료_19 * 100, 1)
													end
										end

			-- 26회차
			, 생보_유지율_26	= case	when 생보_유지료_26 > 생보_성립료_26
										then
											100
										else
											case	when isnull(생보_성립료_26, 0) = 0
													then
														0
													else
														round(생보_유지료_26 / 생보_성립료_26 * 100, 1)
													end
										end

			-- 3~7회차
			, 생보_유지율_0307	= case	when 생보_유지료_0307 > 생보_성립료_0307
										then
											100
										else
											case	when isnull(생보_성립료_0307, 0) = 0
													then
														0
													else
														round(생보_유지료_0307 / 생보_성립료_0307 * 100, 1)
													end
										end

			-- 3~14회차
			, 생보_유지율_0314	= case	when 생보_유지료_0314 > 생보_성립료_0314
										then
											100
										else
											case	when isnull(생보_성립료_0314, 0) = 0
													then
														0
													else
														round(생보_유지료_0314 / 생보_성립료_0314 * 100, 1)
													end
										end

			-- 3~19회차
			, 생보_유지율_0319	= case	when 생보_유지료_0319 > 생보_성립료_0319
										then
											100
										else
											case	when isnull(생보_성립료_0319, 0) = 0
													then
														0
													else
														round(생보_유지료_0319 / 생보_성립료_0319 * 100, 1)
													end
										end

			-- 3~26회차
			, 생보_유지율_0326	= case	when 생보_유지료_0326 > 생보_성립료_0326
										then
											100
										else
											case	when isnull(생보_성립료_0326, 0) = 0
													then
														0
													else
														round(생보_유지료_0326 / 생보_성립료_0326 * 100, 1)
													end
										end

			/* 손보 */
			-- 3회차
			, 손보_유지율_03	= case	when 손보_유지료_03 > 손보_성립료_03
										then
											100
										else
											case	when isnull(손보_성립료_03, 0) = 0
													then
														0
													else
														round(손보_유지료_03 / 손보_성립료_03 * 100, 1)
													end
										end

			-- 5회차
			, 손보_유지율_05	= case	when 손보_유지료_05 > 손보_성립료_05
										then
											100
										else
											case	when isnull(손보_성립료_05, 0) = 0
													then
														0
													else
														round(손보_유지료_05 / 손보_성립료_05 * 100, 1)
													end
										end

			-- 8회차
			, 손보_유지율_08	= case	when 손보_유지료_08 > 손보_성립료_08
										then
											100
										else
											case	when isnull(손보_성립료_08, 0) = 0
													then
														0
													else
														round(손보_유지료_08 / 손보_성립료_08 * 100, 1)
													end
										end

			-- 14회차
			, 손보_유지율_14	= case	when 손보_유지료_14 > 손보_성립료_14
										then
											100
										else
											case	when isnull(손보_성립료_14, 0) = 0
													then
														0
													else
														round(손보_유지료_14 / 손보_성립료_14 * 100, 1)
													end
										end

			-- 3~7회차
			, 손보_유지율_0307	= case	when 손보_유지료_0307 > 손보_성립료_0307
										then
											100
										else
											case	when isnull(손보_성립료_0307, 0) = 0
													then
														0
													else
														round(손보_유지료_0307 / 손보_성립료_0307 * 100, 1)
													end
										end

			-- 3~14회차
			, 손보_유지율_0314	= case	when 손보_유지료_0314 > 손보_성립료_0314
										then
											100
										else
											case	when isnull(손보_성립료_0314, 0) = 0
													then
														0
													else
														round(손보_유지료_0314 / 손보_성립료_0314 * 100, 1)
													end
										end
	from	#계약마스터_일자별유지내역_당월_GRP as a


	-- 최종결과
	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
			, '연체' as 구분, 순서3, '1' as 순서4

			-- 생보
			, 생보_성립료_02
			, 생보_유지료_02
			, 생보_유지율_02

			, 생보_성립료_04
			, 생보_유지료_04
			, 생보_유지율_04

			, 생보_성립료_07
			, 생보_유지료_07
			, 생보_유지율_07

			, 생보_성립료_13
			, 생보_유지료_13
			, 생보_유지율_13

			, 생보_성립료_18
			, 생보_유지료_18
			, 생보_유지율_18

			, 생보_성립료_25
			, 생보_유지료_25
			, 생보_유지율_25

			, 생보_성립료_0206
			, 생보_유지료_0206
			, 생보_유지율_0206

			, 생보_성립료_0213
			, 생보_유지료_0213
			, 생보_유지율_0213

			, 생보_성립료_0218
			, 생보_유지료_0218
			, 생보_유지율_0218

			, 생보_성립료_0225
			, 생보_유지료_0225
			, 생보_유지율_0225

			-- 손보
			, 손보_성립료_02
			, 손보_유지료_02
			, 손보_유지율_02

			, 손보_성립료_04
			, 손보_유지료_04
			, 손보_유지율_04

			, 손보_성립료_07
			, 손보_유지료_07
			, 손보_유지율_07

			, 손보_성립료_13
			, 손보_유지료_13
			, 손보_유지율_13

			, 손보_성립료_0206
			, 손보_유지료_0206
			, 손보_유지율_0206

			, 손보_성립료_0213
			, 손보_유지료_0213
			, 손보_유지율_0213
	from	#계약마스터_일자별유지내역_연체_GRP_전체
	union all
	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
			, '당월' as 구분, 순서3, '2' as 순서4

			-- 생보
			, 생보_성립료_03
			, 생보_유지료_03
			, 생보_유지율_03

			, 생보_성립료_05
			, 생보_유지료_05
			, 생보_유지율_05

			, 생보_성립료_08
			, 생보_유지료_08
			, 생보_유지율_08

			, 생보_성립료_14
			, 생보_유지료_14
			, 생보_유지율_14

			, 생보_성립료_19
			, 생보_유지료_19
			, 생보_유지율_19

			, 생보_성립료_26
			, 생보_유지료_26
			, 생보_유지율_26

			, 생보_성립료_0307
			, 생보_유지료_0307
			, 생보_유지율_0307

			, 생보_성립료_0314
			, 생보_유지료_0314
			, 생보_유지율_0314

			, 생보_성립료_0319
			, 생보_유지료_0319
			, 생보_유지율_0319

			, 생보_성립료_0326
			, 생보_유지료_0326
			, 생보_유지율_0326

			-- 손보
			, 손보_성립료_03
			, 손보_유지료_03
			, 손보_유지율_03

			, 손보_성립료_05
			, 손보_유지료_05
			, 손보_유지율_05

			, 손보_성립료_08
			, 손보_유지료_08
			, 손보_유지율_08

			, 손보_성립료_14
			, 손보_유지료_14
			, 손보_유지율_14

			, 손보_성립료_0307
			, 손보_유지료_0307
			, 손보_유지율_0307

			, 손보_성립료_0314
			, 손보_유지료_0314
			, 손보_유지율_0314
	from	#계약마스터_일자별유지내역_당월_GRP_전체
	union all
	select	a.본부코드, a.지사코드, a.지점코드, a.본부명, a.지사명, a.지점명
			, '차' as 구분, a.순서3, '3' as 순서4

			-- 생보
			, 생보_성립료_02 - 생보_성립료_03 as 생보_성립료_02
			, 생보_유지료_02 - 생보_유지료_03 as 생보_유지료_02
			, 생보_유지율_02 - 생보_유지율_03 as 생보_유지율_02

			, 생보_성립료_04 - 생보_성립료_05 as 생보_성립료_04
			, 생보_유지료_04 - 생보_유지료_05 as 생보_유지료_04
			, 생보_유지율_04 - 생보_유지율_05 as 생보_유지율_04

			, 생보_성립료_07 - 생보_성립료_08 as 생보_성립료_07
			, 생보_유지료_07 - 생보_유지료_08 as 생보_유지료_07
			, 생보_유지율_07 - 생보_유지율_08 as 생보_유지율_07

			, 생보_성립료_13 - 생보_성립료_14 as 생보_성립료_13
			, 생보_유지료_13 - 생보_유지료_14 as 생보_유지료_13
			, 생보_유지율_13 - 생보_유지율_14 as 생보_유지율_13

			, 생보_성립료_18 - 생보_성립료_19 as 생보_성립료_18
			, 생보_유지료_18 - 생보_유지료_19 as 생보_유지료_18
			, 생보_유지율_18 - 생보_유지율_19 as 생보_유지율_18

			, 생보_성립료_25 - 생보_성립료_26 as 생보_성립료_25
			, 생보_유지료_25 - 생보_유지료_26 as 생보_유지료_25
			, 생보_유지율_25 - 생보_유지율_26 as 생보_유지율_25

			, 생보_성립료_0206 - 생보_성립료_0307 as 생보_성립료_0206
			, 생보_유지료_0206 - 생보_유지료_0307 as 생보_유지료_0206
			, 생보_유지율_0206 - 생보_유지율_0307 as 생보_유지율_0206

			, 생보_성립료_0213 - 생보_성립료_0314 as 생보_성립료_0213
			, 생보_유지료_0213 - 생보_유지료_0314 as 생보_유지료_0213
			, 생보_유지율_0213 - 생보_유지율_0314 as 생보_유지율_0213

			, 생보_성립료_0218 - 생보_성립료_0319 as 생보_성립료_0218
			, 생보_유지료_0218 - 생보_유지료_0319 as 생보_유지료_0218
			, 생보_유지율_0218 - 생보_유지율_0319 as 생보_유지율_0218

			, 생보_성립료_0225 - 생보_성립료_0326 as 생보_성립료_0225
			, 생보_유지료_0225 - 생보_유지료_0326 as 생보_유지료_0225
			, 생보_유지율_0225 - 생보_유지율_0326 as 생보_유지율_0225

			-- 손보
			, 손보_성립료_02 - 손보_성립료_03 as 손보_성립료_02
			, 손보_유지료_02 - 손보_유지료_03 as 손보_유지료_02
			, 손보_유지율_02 - 손보_유지율_03 as 손보_유지율_02

			, 손보_성립료_04 - 손보_성립료_05 as 손보_성립료_04
			, 손보_유지료_04 - 손보_유지료_05 as 손보_유지료_04
			, 손보_유지율_04 - 손보_유지율_05 as 손보_유지율_04

			, 손보_성립료_07 - 손보_성립료_08 as 손보_성립료_07
			, 손보_유지료_07 - 손보_유지료_08 as 손보_유지료_07
			, 손보_유지율_07 - 손보_유지율_08 as 손보_유지율_07

			, 손보_성립료_13 - 손보_성립료_14 as 손보_성립료_13
			, 손보_유지료_13 - 손보_유지료_14 as 손보_유지료_13
			, 손보_유지율_13 - 손보_유지율_14 as 손보_유지율_13

			, 손보_성립료_0206 - 손보_성립료_0307 as 손보_성립료_0206
			, 손보_유지료_0206 - 손보_유지료_0307 as 손보_유지료_0206
			, 손보_유지율_0206 - 손보_유지율_0307 as 손보_유지율_0206

			, 손보_성립료_0213 - 손보_성립료_0314 as 손보_성립료_0213
			, 손보_유지료_0213 - 손보_유지료_0314 as 손보_유지료_0213
			, 손보_유지율_0213 - 손보_유지율_0314 as 손보_유지율_0213
	from	#계약마스터_일자별유지내역_연체_GRP_전체 as a
			inner join #계약마스터_일자별유지내역_당월_GRP_전체 as b
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드
			and a.지점코드 = b.지점코드

	union all

	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
			, '연체' as 구분, 순서3, '1' as 순서4

			-- 생보
			, 생보_성립료_02
			, 생보_유지료_02
			, 생보_유지율_02

			, 생보_성립료_04
			, 생보_유지료_04
			, 생보_유지율_04

			, 생보_성립료_07
			, 생보_유지료_07
			, 생보_유지율_07

			, 생보_성립료_13
			, 생보_유지료_13
			, 생보_유지율_13

			, 생보_성립료_18
			, 생보_유지료_18
			, 생보_유지율_18

			, 생보_성립료_25
			, 생보_유지료_25
			, 생보_유지율_25

			, 생보_성립료_0206
			, 생보_유지료_0206
			, 생보_유지율_0206

			, 생보_성립료_0213
			, 생보_유지료_0213
			, 생보_유지율_0213

			, 생보_성립료_0218
			, 생보_유지료_0218
			, 생보_유지율_0218

			, 생보_성립료_0225
			, 생보_유지료_0225
			, 생보_유지율_0225

			-- 손보
			, 손보_성립료_02
			, 손보_유지료_02
			, 손보_유지율_02

			, 손보_성립료_04
			, 손보_유지료_04
			, 손보_유지율_04

			, 손보_성립료_07
			, 손보_유지료_07
			, 손보_유지율_07

			, 손보_성립료_13
			, 손보_유지료_13
			, 손보_유지율_13

			, 손보_성립료_0206
			, 손보_유지료_0206
			, 손보_유지율_0206

			, 손보_성립료_0213
			, 손보_유지료_0213
			, 손보_유지율_0213
	from	#계약마스터_일자별유지내역_연체_GRP
	union all
	select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명
			, '당월' as 구분, 순서3, '2' as 순서4

			-- 생보
			, 생보_성립료_03
			, 생보_유지료_03
			, 생보_유지율_03

			, 생보_성립료_05
			, 생보_유지료_05
			, 생보_유지율_05

			, 생보_성립료_08
			, 생보_유지료_08
			, 생보_유지율_08

			, 생보_성립료_14
			, 생보_유지료_14
			, 생보_유지율_14

			, 생보_성립료_19
			, 생보_유지료_19
			, 생보_유지율_19

			, 생보_성립료_26
			, 생보_유지료_26
			, 생보_유지율_26

			, 생보_성립료_0307
			, 생보_유지료_0307
			, 생보_유지율_0307

			, 생보_성립료_0314
			, 생보_유지료_0314
			, 생보_유지율_0314

			, 생보_성립료_0319
			, 생보_유지료_0319
			, 생보_유지율_0319

			, 생보_성립료_0326
			, 생보_유지료_0326
			, 생보_유지율_0326

			-- 손보
			, 손보_성립료_03
			, 손보_유지료_03
			, 손보_유지율_03

			, 손보_성립료_05
			, 손보_유지료_05
			, 손보_유지율_05

			, 손보_성립료_08
			, 손보_유지료_08
			, 손보_유지율_08

			, 손보_성립료_14
			, 손보_유지료_14
			, 손보_유지율_14

			, 손보_성립료_0307
			, 손보_유지료_0307
			, 손보_유지율_0307

			, 손보_성립료_0314
			, 손보_유지료_0314
			, 손보_유지율_0314
	from	#계약마스터_일자별유지내역_당월_GRP
	union all
	select	a.본부코드, a.지사코드, a.지점코드, a.본부명, a.지사명, a.지점명
			, '차' as 구분, a.순서3, '3' as 순서4

			-- 생보
			, 생보_성립료_02 - 생보_성립료_03 as 생보_성립료_02
			, 생보_유지료_02 - 생보_유지료_03 as 생보_유지료_02
			, 생보_유지율_02 - 생보_유지율_03 as 생보_유지율_02

			, 생보_성립료_04 - 생보_성립료_05 as 생보_성립료_04
			, 생보_유지료_04 - 생보_유지료_05 as 생보_유지료_04
			, 생보_유지율_04 - 생보_유지율_05 as 생보_유지율_04

			, 생보_성립료_07 - 생보_성립료_08 as 생보_성립료_07
			, 생보_유지료_07 - 생보_유지료_08 as 생보_유지료_07
			, 생보_유지율_07 - 생보_유지율_08 as 생보_유지율_07

			, 생보_성립료_13 - 생보_성립료_14 as 생보_성립료_13
			, 생보_유지료_13 - 생보_유지료_14 as 생보_유지료_13
			, 생보_유지율_13 - 생보_유지율_14 as 생보_유지율_13

			, 생보_성립료_18 - 생보_성립료_19 as 생보_성립료_18
			, 생보_유지료_18 - 생보_유지료_19 as 생보_유지료_18
			, 생보_유지율_18 - 생보_유지율_19 as 생보_유지율_18

			, 생보_성립료_25 - 생보_성립료_26 as 생보_성립료_25
			, 생보_유지료_25 - 생보_유지료_26 as 생보_유지료_25
			, 생보_유지율_25 - 생보_유지율_26 as 생보_유지율_25

			, 생보_성립료_0206 - 생보_성립료_0307 as 생보_성립료_0206
			, 생보_유지료_0206 - 생보_유지료_0307 as 생보_유지료_0206
			, 생보_유지율_0206 - 생보_유지율_0307 as 생보_유지율_0206

			, 생보_성립료_0213 - 생보_성립료_0314 as 생보_성립료_0213
			, 생보_유지료_0213 - 생보_유지료_0314 as 생보_유지료_0213
			, 생보_유지율_0213 - 생보_유지율_0314 as 생보_유지율_0213

			, 생보_성립료_0218 - 생보_성립료_0319 as 생보_성립료_0218
			, 생보_유지료_0218 - 생보_유지료_0319 as 생보_유지료_0218
			, 생보_유지율_0218 - 생보_유지율_0319 as 생보_유지율_0218

			, 생보_성립료_0225 - 생보_성립료_0326 as 생보_성립료_0225
			, 생보_유지료_0225 - 생보_유지료_0326 as 생보_유지료_0225
			, 생보_유지율_0225 - 생보_유지율_0326 as 생보_유지율_0225

			-- 손보
			, 손보_성립료_02 - 손보_성립료_03 as 손보_성립료_02
			, 손보_유지료_02 - 손보_유지료_03 as 손보_유지료_02
			, 손보_유지율_02 - 손보_유지율_03 as 손보_유지율_02

			, 손보_성립료_04 - 손보_성립료_05 as 손보_성립료_04
			, 손보_유지료_04 - 손보_유지료_05 as 손보_유지료_04
			, 손보_유지율_04 - 손보_유지율_05 as 손보_유지율_04

			, 손보_성립료_07 - 손보_성립료_08 as 손보_성립료_07
			, 손보_유지료_07 - 손보_유지료_08 as 손보_유지료_07
			, 손보_유지율_07 - 손보_유지율_08 as 손보_유지율_07

			, 손보_성립료_13 - 손보_성립료_14 as 손보_성립료_13
			, 손보_유지료_13 - 손보_유지료_14 as 손보_유지료_13
			, 손보_유지율_13 - 손보_유지율_14 as 손보_유지율_13

			, 손보_성립료_0206 - 손보_성립료_0307 as 손보_성립료_0206
			, 손보_유지료_0206 - 손보_유지료_0307 as 손보_유지료_0206
			, 손보_유지율_0206 - 손보_유지율_0307 as 손보_유지율_0206

			, 손보_성립료_0213 - 손보_성립료_0314 as 손보_성립료_0213
			, 손보_유지료_0213 - 손보_유지료_0314 as 손보_유지료_0213
			, 손보_유지율_0213 - 손보_유지율_0314 as 손보_유지율_0213
	from	#계약마스터_일자별유지내역_연체_GRP as a
			inner join #계약마스터_일자별유지내역_당월_GRP as b
			on a.본부코드 = b.본부코드
			and a.지사코드 = b.지사코드
			and a.지점코드 = b.지점코드
	order by 순서3, 순서4
END

