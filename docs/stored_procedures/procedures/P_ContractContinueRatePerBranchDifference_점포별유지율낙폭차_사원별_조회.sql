-- =============================================
-- Author:		오종민
-- Create date: 2016.11.18
-- Description:	점포별 유지율 낙폭차(본사용) 사원별 조회

/*
	-- 연체기준, 월납P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_사원별_조회 '0000000001', '', '201608', 'B', 'A'

	-- 연체기준, 환산/수정P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_사원별_조회 '0000000001', '', '201608', 'B', 'B'

	-- 당월기준, 월납P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_사원별_조회 '0000000001', '201349', '201608', 'A', 'A'

	-- 당월기준, 환산/수정P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_사원별_조회 '0000000001', '', '201608', 'A', 'B'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_사원별_조회](
	@점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''
	, @기준년월			varchar(6)	= ''
	, @당월연체구분		varchar(1)	= ''
	, @보험료금액구분	varchar(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n유지시작회차		int
		, @n유지종료회차	int

	select @n유지시작회차	= case when @당월연체구분 = 'B' then 2	else 3	end
	select @n유지종료회차	= case when @당월연체구분 = 'B' then 25	else 26	end

	select @사원코드		= isnull(@사원코드, '')


	-- 유지 데이터 기본 데이터 집계
	select	a.기준년월, a.당월연체구분, a.보험료금액구분
			, a.본부코드, a.지사코드, a.지점코드, a.팀코드
			, a.본부명, a.지사명, a.지점명, a.팀명
			, a.사원코드, a.사원명
			, a.보험사코드, a.성립료전체, a.유지료전체, a.유지회차
			, b.순서3
	into	#계약마스터_일자별유지내역
	from	계약마스터_일자별유지내역 as a
			inner join F_ORG_TopDown_과거시점조직연동(@점포코드, @기준년월) as b
			on a.팀코드 = b.점포코드
	where	a.기준년월			= @기준년월
	and		a.당월연체구분		= @당월연체구분
	and		a.보험료금액구분	= @보험료금액구분
	and		a.유지회차 between @n유지시작회차 and @n유지종료회차
	and		a.사원코드 like @사원코드 + '%'


	if @당월연체구분 = 'B'
	begin
		-- 연체 내역 재집계
		select	본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 사원명, 순서3

				-- 생보
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 성립료전체 else 0 end) as 생보_성립료_02
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 2				then 유지료전체 else 0 end) as 생보_유지료_02
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 성립료전체 else 0 end) as 생보_성립료_04
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 4				then 유지료전체 else 0 end) as 생보_유지료_04
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 성립료전체 else 0 end) as 생보_성립료_07
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 7				then 유지료전체 else 0 end) as 생보_유지료_07
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 성립료전체 else 0 end) as 생보_성립료_13
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 13				then 유지료전체 else 0 end) as 생보_유지료_13
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 성립료전체 else 0 end) as 생보_성립료_18
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 18				then 유지료전체 else 0 end) as 생보_유지료_18
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 성립료전체 else 0 end) as 생보_성립료_25
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 25				then 유지료전체 else 0 end) as 생보_유지료_25

				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 생보_성립료_0206
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 생보_유지료_0206
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 생보_성립료_0213
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 생보_유지료_0213
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 성립료전체 else 0 end) as 생보_성립료_0218
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 18	then 유지료전체 else 0 end) as 생보_유지료_0218
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 성립료전체 else 0 end) as 생보_성립료_0225
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 2 and 25	then 유지료전체 else 0 end) as 생보_유지료_0225

				-- 손보
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 성립료전체 else 0 end) as 손보_성립료_02
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 2				then 유지료전체 else 0 end) as 손보_유지료_02
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 성립료전체 else 0 end) as 손보_성립료_04
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 4				then 유지료전체 else 0 end) as 손보_유지료_04
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 성립료전체 else 0 end) as 손보_성립료_07
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 7				then 유지료전체 else 0 end) as 손보_유지료_07
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 성립료전체 else 0 end) as 손보_성립료_13
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 13				then 유지료전체 else 0 end) as 손보_유지료_13

				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 성립료전체 else 0 end) as 손보_성립료_0206
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 6	then 유지료전체 else 0 end) as 손보_유지료_0206
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 성립료전체 else 0 end) as 손보_성립료_0213
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 2 and 13	then 유지료전체 else 0 end) as 손보_유지료_0213
		into	#계약마스터_일자별유지내역_연체_GRP
		from	#계약마스터_일자별유지내역
		group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드, 사원명, 순서3

		-- 집계 결과
		select	본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 사원명, 순서3

				/* 생보 */
				-- 2회차
				, 생보_성립료_02
				, 생보_유지료_02
				, case	when 생보_유지료_02 > 생보_성립료_02
						then
							100
						else
							case	when isnull(생보_성립료_02, 0) = 0
									then
										0
									else
										round(생보_유지료_02 / 생보_성립료_02 * 100, 1)
									end
						end as 생보_유지율_02

				-- 4회차
				, 생보_성립료_04
				, 생보_유지료_04
				, case	when 생보_유지료_04 > 생보_성립료_04
						then
							100
						else
							case	when isnull(생보_성립료_04, 0) = 0
									then
										0
									else
										round(생보_유지료_04 / 생보_성립료_04 * 100, 1)
									end
						end as 생보_유지율_04

				-- 7회차
				, 생보_성립료_07
				, 생보_유지료_07
				, case	when 생보_유지료_07 > 생보_성립료_07
						then
							100
						else
							case	when isnull(생보_성립료_07, 0) = 0
									then
										0
									else
										round(생보_유지료_07 / 생보_성립료_07 * 100, 1)
									end
						end as 생보_유지율_07

				-- 13회차
				, 생보_성립료_13
				, 생보_유지료_13
				, case	when 생보_유지료_13 > 생보_성립료_13
						then
							100
						else
							case	when isnull(생보_성립료_13, 0) = 0
									then
										0
									else
										round(생보_유지료_13 / 생보_성립료_13 * 100, 1)
									end
						end as 생보_유지율_13

				-- 18회차
				, 생보_성립료_18
				, 생보_유지료_18
				, case	when 생보_유지료_18 > 생보_성립료_18
						then
							100
						else
							case	when isnull(생보_성립료_18, 0) = 0
									then
										0
									else
										round(생보_유지료_18 / 생보_성립료_18 * 100, 1)
									end
						end as 생보_유지율_18

				-- 25회차
				, 생보_성립료_25
				, 생보_유지료_25
				, case	when 생보_유지료_25 > 생보_성립료_25
						then
							100
						else
							case	when isnull(생보_성립료_25, 0) = 0
									then
										0
									else
										round(생보_유지료_25 / 생보_성립료_25 * 100, 1)
									end
						end as 생보_유지율_25

				-- 2~6회차
				, 생보_성립료_0206
				, 생보_유지료_0206
				, case	when 생보_유지료_0206 > 생보_성립료_0206
						then
							100
						else
							case	when isnull(생보_성립료_0206, 0) = 0
									then
										0
									else
										round(생보_유지료_0206 / 생보_성립료_0206 * 100, 1)
									end
						end as 생보_유지율_0206

				-- 2~13회차
				, 생보_성립료_0213
				, 생보_유지료_0213
				, case	when 생보_유지료_0213 > 생보_성립료_0213
						then
							100
						else
							case	when isnull(생보_성립료_0213, 0) = 0
									then
										0
									else
										round(생보_유지료_0213 / 생보_성립료_0213 * 100, 1)
									end
						end as 생보_유지율_0213

				-- 2~18회차
				, 생보_성립료_0218
				, 생보_유지료_0218
				, case	when 생보_유지료_0218 > 생보_성립료_0218
						then
							100
						else
							case	when isnull(생보_성립료_0218, 0) = 0
									then
										0
									else
										round(생보_유지료_0218 / 생보_성립료_0218 * 100, 1)
									end
						end as 생보_유지율_0218

				-- 2~25회차
				, 생보_성립료_0225
				, 생보_유지료_0225
				, case	when 생보_유지료_0225 > 생보_성립료_0225
						then
							100
						else
							case	when isnull(생보_성립료_0225, 0) = 0
									then
										0
									else
										round(생보_유지료_0225 / 생보_성립료_0225 * 100, 1)
									end
						end as 생보_유지율_0225

				/* 손보 */
				-- 2회차
				, 손보_성립료_02
				, 손보_유지료_02
				, case	when 손보_유지료_02 > 손보_성립료_02
						then
							100
						else
							case	when isnull(손보_성립료_02, 0) = 0
									then
										0
									else
										round(손보_유지료_02 / 손보_성립료_02 * 100, 1)
									end
						end as 손보_유지율_02

				-- 4회차
				, 손보_성립료_04
				, 손보_유지료_04
				, case	when 손보_유지료_04 > 손보_성립료_04
						then
							100
						else
							case	when isnull(손보_성립료_04, 0) = 0
									then
										0
									else
										round(손보_유지료_04 / 손보_성립료_04 * 100, 1)
									end
						end as 손보_유지율_04

				-- 7회차
				, 손보_성립료_07
				, 손보_유지료_07
				, case	when 손보_유지료_07 > 손보_성립료_07
						then
							100
						else
							case	when isnull(손보_성립료_07, 0) = 0
									then
										0
									else
										round(손보_유지료_07 / 손보_성립료_07 * 100, 1)
									end
						end as 손보_유지율_07

				-- 13회차
				, 손보_성립료_13
				, 손보_유지료_13
				, case	when 손보_유지료_13 > 손보_성립료_13
						then
							100
						else
							case	when isnull(손보_성립료_13, 0) = 0
									then
										0
									else
										round(손보_유지료_13 / 손보_성립료_13 * 100, 1)
									end
						end as 손보_유지율_13

				-- 2~6회차
				, 손보_성립료_0206
				, 손보_유지료_0206
				, case	when 손보_유지료_0206 > 손보_성립료_0206
						then
							100
						else
							case	when isnull(손보_성립료_0206, 0) = 0
									then
										0
									else
										round(손보_유지료_0206 / 손보_성립료_0206 * 100, 1)
									end
						end as 손보_유지율_0206

				-- 2~13회차
				, 손보_성립료_0213
				, 손보_유지료_0213
				, case	when 손보_유지료_0213 > 손보_성립료_0213
						then
							100
						else
							case	when isnull(손보_성립료_0213, 0) = 0
									then
										0
									else
										round(손보_유지료_0213 / 손보_성립료_0213 * 100, 1)
									end
						end as 손보_유지율_0213
		from	#계약마스터_일자별유지내역_연체_GRP
		order by 순서3, 사원명
	end -- end of if @당월연체구분 : 'B'
	else
	begin
		-- 당월 내역 재집계
		select	본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 사원명, 순서3

				-- 생보
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 성립료전체 else 0 end) as 생보_성립료_03
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 3				then 유지료전체 else 0 end) as 생보_유지료_03
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 성립료전체 else 0 end) as 생보_성립료_05
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 5				then 유지료전체 else 0 end) as 생보_유지료_05
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 성립료전체 else 0 end) as 생보_성립료_08
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 8				then 유지료전체 else 0 end) as 생보_유지료_08
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 성립료전체 else 0 end) as 생보_성립료_14
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 14				then 유지료전체 else 0 end) as 생보_유지료_14
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 성립료전체 else 0 end) as 생보_성립료_19
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 19				then 유지료전체 else 0 end) as 생보_유지료_19
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 성립료전체 else 0 end) as 생보_성립료_26
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 = 26				then 유지료전체 else 0 end) as 생보_유지료_26

				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 생보_성립료_0307
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 생보_유지료_0307
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 생보_성립료_0314
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 생보_유지료_0314
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 성립료전체 else 0 end) as 생보_성립료_0319
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 19	then 유지료전체 else 0 end) as 생보_유지료_0319
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 성립료전체 else 0 end) as 생보_성립료_0326
				, sum(case when left(보험사코드, 4) = 'ISR1' and 유지회차 between 3 and 26	then 유지료전체 else 0 end) as 생보_유지료_0326

				-- 손보
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 성립료전체 else 0 end) as 손보_성립료_03
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 3				then 유지료전체 else 0 end) as 손보_유지료_03
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 성립료전체 else 0 end) as 손보_성립료_05
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 5				then 유지료전체 else 0 end) as 손보_유지료_05
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 성립료전체 else 0 end) as 손보_성립료_08
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 8				then 유지료전체 else 0 end) as 손보_유지료_08
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 성립료전체 else 0 end) as 손보_성립료_14
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 = 14				then 유지료전체 else 0 end) as 손보_유지료_14

				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 성립료전체 else 0 end) as 손보_성립료_0307
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 7	then 유지료전체 else 0 end) as 손보_유지료_0307
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 성립료전체 else 0 end) as 손보_성립료_0314
				, sum(case when left(보험사코드, 4) = 'ISR2' and 유지회차 between 3 and 14	then 유지료전체 else 0 end) as 손보_유지료_0314
		into	#계약마스터_일자별유지내역_당월_GRP
		from	#계약마스터_일자별유지내역
		group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드, 사원명, 순서3

		-- 집계 결과
		select	본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 사원코드, 사원명, 순서3

				/* 생보 */
				-- 3회차
				, 생보_성립료_03
				, 생보_유지료_03
				, case	when 생보_유지료_03 > 생보_성립료_03
						then
							100
						else
							case	when isnull(생보_성립료_03, 0) = 0
									then
										0
									else
										round(생보_유지료_03 / 생보_성립료_03 * 100, 1)
									end
						end as 생보_유지율_03

				-- 5회차
				, 생보_성립료_05
				, 생보_유지료_05
				, case	when 생보_유지료_05 > 생보_성립료_05
						then
							100
						else
							case	when isnull(생보_성립료_05, 0) = 0
									then
										0
									else
										round(생보_유지료_05 / 생보_성립료_05 * 100, 1)
									end
						end as 생보_유지율_05

				-- 8회차
				, 생보_성립료_08
				, 생보_유지료_08
				, case	when 생보_유지료_08 > 생보_성립료_08
						then
							100
						else
							case	when isnull(생보_성립료_08, 0) = 0
									then
										0
									else
										round(생보_유지료_08 / 생보_성립료_08 * 100, 1)
									end
						end as 생보_유지율_08

				-- 14회차
				, 생보_성립료_14
				, 생보_유지료_14
				, case	when 생보_유지료_14 > 생보_성립료_14
						then
							100
						else
							case	when isnull(생보_성립료_14, 0) = 0
									then
										0
									else
										round(생보_유지료_14 / 생보_성립료_14 * 100, 1)
									end
						end as 생보_유지율_14

				-- 19회차
				, 생보_성립료_19
				, 생보_유지료_19
				, case	when 생보_유지료_19 > 생보_성립료_19
						then
							100
						else
							case	when isnull(생보_성립료_19, 0) = 0
									then
										0
									else
										round(생보_유지료_19 / 생보_성립료_19 * 100, 1)
									end
						end as 생보_유지율_19

				-- 26회차
				, 생보_성립료_26
				, 생보_유지료_26
				, case	when 생보_유지료_26 > 생보_성립료_26
						then
							100
						else
							case	when isnull(생보_성립료_26, 0) = 0
									then
										0
									else
										round(생보_유지료_26 / 생보_성립료_26 * 100, 1)
									end
						end as 생보_유지율_26

				-- 3~7회차
				, 생보_성립료_0307
				, 생보_유지료_0307
				, case	when 생보_유지료_0307 > 생보_성립료_0307
						then
							100
						else
							case	when isnull(생보_성립료_0307, 0) = 0
									then
										0
									else
										round(생보_유지료_0307 / 생보_성립료_0307 * 100, 1)
									end
						end as 생보_유지율_0307

				-- 3~14회차
				, 생보_성립료_0314
				, 생보_유지료_0314
				, case	when 생보_유지료_0314 > 생보_성립료_0314
						then
							100
						else
							case	when isnull(생보_성립료_0314, 0) = 0
									then
										0
									else
										round(생보_유지료_0314 / 생보_성립료_0314 * 100, 1)
									end
						end as 생보_유지율_0314

				-- 3~19회차
				, 생보_성립료_0319
				, 생보_유지료_0319
				, case	when 생보_유지료_0319 > 생보_성립료_0319
						then
							100
						else
							case	when isnull(생보_성립료_0319, 0) = 0
									then
										0
									else
										round(생보_유지료_0319 / 생보_성립료_0319 * 100, 1)
									end
						end as 생보_유지율_0319

				-- 3~26회차
				, 생보_성립료_0326
				, 생보_유지료_0326
				, case	when 생보_유지료_0326 > 생보_성립료_0326
						then
							100
						else
							case	when isnull(생보_성립료_0326, 0) = 0
									then
										0
									else
										round(생보_유지료_0326 / 생보_성립료_0326 * 100, 1)
									end
						end as 생보_유지율_0326

				/* 손보 */
				-- 3회차
				, 손보_성립료_03
				, 손보_유지료_03
				, case	when 손보_유지료_03 > 손보_성립료_03
						then
							100
						else
							case	when isnull(손보_성립료_03, 0) = 0
									then
										0
									else
										round(손보_유지료_03 / 손보_성립료_03 * 100, 1)
									end
						end as 손보_유지율_03

				-- 5회차
				, 손보_성립료_05
				, 손보_유지료_05
				, case	when 손보_유지료_05 > 손보_성립료_05
						then
							100
						else
							case	when isnull(손보_성립료_05, 0) = 0
									then
										0
									else
										round(손보_유지료_05 / 손보_성립료_05 * 100, 1)
									end
						end as 손보_유지율_05

				-- 8회차
				, 손보_성립료_08
				, 손보_유지료_08
				, case	when 손보_유지료_08 > 손보_성립료_08
						then
							100
						else
							case	when isnull(손보_성립료_08, 0) = 0
									then
										0
									else
										round(손보_유지료_08 / 손보_성립료_08 * 100, 1)
									end
						end as 손보_유지율_08

				-- 14회차
				, 손보_성립료_14
				, 손보_유지료_14
				, case	when 손보_유지료_14 > 손보_성립료_14
						then
							100
						else
							case	when isnull(손보_성립료_14, 0) = 0
									then
										0
									else
										round(손보_유지료_14 / 손보_성립료_14 * 100, 1)
									end
						end as 손보_유지율_14

				-- 3~7회차
				, 손보_성립료_0307
				, 손보_유지료_0307
				, case	when 손보_유지료_0307 > 손보_성립료_0307
						then
							100
						else
							case	when isnull(손보_성립료_0307, 0) = 0
									then
										0
									else
										round(손보_유지료_0307 / 손보_성립료_0307 * 100, 1)
									end
						end as 손보_유지율_0307

				-- 3~14회차
				, 손보_성립료_0314
				, 손보_유지료_0314
				, case	when 손보_유지료_0314 > 손보_성립료_0314
						then
							100
						else
							case	when isnull(손보_성립료_0314, 0) = 0
									then
										0
									else
										round(손보_유지료_0314 / 손보_성립료_0314 * 100, 1)
									end
						end as 손보_유지율_0314
		from	#계약마스터_일자별유지내역_당월_GRP
		order by 순서3, 사원명
	end -- end of if @당월연체구분 : 'A'
END

