-- =============================================
-- Author:		오종민
-- Create date: 2016.11.18
-- Description:	점포별 유지율 낙폭차(본사용) 지점별 조회

/*
	-- 연체기준, 월납P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_지점별_조회 '0000000001', '', '201608', 'B', 'A'

	-- 연체기준, 환산/수정P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_지점별_조회 '0000000001', '', '201608', 'B', 'B'

	-- 당월기준, 월납P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_지점별_조회 '0000000001', '', '201608', 'A', 'A'

	-- 당월기준, 환산/수정P
	exec P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_지점별_조회 '0000000001', '', '201608', 'A', 'B'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePerBranchDifference_점포별유지율낙폭차_지점별_조회](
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

		, @n본부코드		varchar(10)		= ''
		, @n지사코드		varchar(10)		= ''
		, @n지점코드		varchar(10)		= ''

	select @n유지시작회차	= case when @당월연체구분 = 'B' then 2	else 3	end
	select @n유지종료회차	= case when @당월연체구분 = 'B' then 25	else 26	end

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
			, 보험사코드, 성립료전체, 유지료전체, 유지회차
	into	#계약마스터_일자별유지내역
	from	계약마스터_일자별유지내역
	where	기준년월		= @기준년월
	and		당월연체구분	= @당월연체구분
	and		보험료금액구분	= @보험료금액구분
	and		유지회차 between @n유지시작회차 and @n유지종료회차
	and		사원코드 like @사원코드 + '%'


	if @당월연체구분 = 'B'
	begin
		-- 연체 내역 재집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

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
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

		-- 집계 결과
		select	'' as 본부코드, '' as 지사코드, '' as 지점코드, '회사전체' as 본부명, '' as 지사명, '' as 지점명, 0 as 순서3

				/* 생보 */
				-- 2회차
				, sum(생보_성립료_02) as 생보_성립료_02
				, sum(생보_유지료_02) as 생보_유지료_02
				, case	when sum(생보_유지료_02) > sum(생보_성립료_02)
						then
							100
						else
							case	when isnull(sum(생보_성립료_02), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_02) / sum(생보_성립료_02)) * 100, 1)
									end
						end as 생보_유지율_02

				-- 4회차
				, sum(생보_성립료_04) as 생보_성립료_04
				, sum(생보_유지료_04) as 생보_유지료_04
				, case	when sum(생보_유지료_04) > sum(생보_성립료_04)
						then
							100
						else
							case	when isnull(sum(생보_성립료_04), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_04) / sum(생보_성립료_04)) * 100, 1)
									end
						end as 생보_유지율_04

				-- 7회차
				, sum(생보_성립료_07) as 생보_성립료_07
				, sum(생보_유지료_07) as 생보_유지료_07
				, case	when sum(생보_유지료_07) > sum(생보_성립료_07)
						then
							100
						else
							case	when isnull(sum(생보_성립료_07), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_07) / sum(생보_성립료_07)) * 100, 1)
									end
						end as 생보_유지율_07

				-- 13회차
				, sum(생보_성립료_13) as 생보_성립료_13
				, sum(생보_유지료_13) as 생보_유지료_13
				, case	when sum(생보_유지료_13) > sum(생보_성립료_13)
						then
							100
						else
							case	when isnull(sum(생보_성립료_13), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_13) / sum(생보_성립료_13)) * 100, 1)
									end
						end as 생보_유지율_13

				-- 18회차
				, sum(생보_성립료_18) as 생보_성립료_18
				, sum(생보_유지료_18) as 생보_유지료_18
				, case	when sum(생보_유지료_18) > sum(생보_성립료_18)
						then
							100
						else
							case	when isnull(sum(생보_성립료_18), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_18) / sum(생보_성립료_18)) * 100, 1)
									end
						end as 생보_유지율_18

				-- 25회차
				, sum(생보_성립료_25) as 생보_성립료_25
				, sum(생보_유지료_25) as 생보_유지료_25
				, case	when sum(생보_유지료_25) > sum(생보_성립료_25)
						then
							100
						else
							case	when isnull(sum(생보_성립료_25), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_25) / sum(생보_성립료_25)) * 100, 1)
									end
						end as 생보_유지율_25

				-- 2~6회차
				, sum(생보_성립료_0206) as 생보_성립료_0206
				, sum(생보_유지료_0206) as 생보_유지료_0206
				, case	when sum(생보_유지료_0206) > sum(생보_성립료_0206)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0206), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0206) / sum(생보_성립료_0206)) * 100, 1)
									end
						end as 생보_유지율_0206

				-- 2~13회차
				, sum(생보_성립료_0213) as 생보_성립료_0213
				, sum(생보_유지료_0213) as 생보_유지료_0213
				, case	when sum(생보_유지료_0213) > sum(생보_성립료_0213)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0213), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0213) / sum(생보_성립료_0213)) * 100, 1)
									end
						end as 생보_유지율_0213

				-- 2~18회차
				, sum(생보_성립료_0218) as 생보_성립료_0218
				, sum(생보_유지료_0218) as 생보_유지료_0218
				, case	when sum(생보_유지료_0218) > sum(생보_성립료_0218)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0218), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0218) / sum(생보_성립료_0218)) * 100, 1)
									end
						end as 생보_유지율_0218

				-- 2~25회차
				, sum(생보_성립료_0225) as 생보_성립료_0225
				, sum(생보_유지료_0225) as 생보_유지료_0225
				, case	when sum(생보_유지료_0225) > sum(생보_성립료_0225)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0225), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0225) / sum(생보_성립료_0225)) * 100, 1)
									end
						end as 생보_유지율_0225

				/* 손보 */
				-- 2회차
				, sum(손보_성립료_02) as 손보_성립료_02
				, sum(손보_유지료_02) as 손보_유지료_02
				, case	when sum(손보_유지료_02) > sum(손보_성립료_02)
						then
							100
						else
							case	when isnull(sum(손보_성립료_02), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_02) / sum(손보_성립료_02)) * 100, 1)
									end
						end as 손보_유지율_02

				-- 4회차
				, sum(손보_성립료_04) as 손보_성립료_04
				, sum(손보_유지료_04) as 손보_유지료_04
				, case	when sum(손보_유지료_04) > sum(손보_성립료_04)
						then
							100
						else
							case	when isnull(sum(손보_성립료_04), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_04) / sum(손보_성립료_04)) * 100, 1)
									end
						end as 손보_유지율_04

				-- 7회차
				, sum(손보_성립료_07) as 손보_성립료_07
				, sum(손보_유지료_07) as 손보_유지료_07
				, case	when sum(손보_유지료_07) > sum(손보_성립료_07)
						then
							100
						else
							case	when isnull(sum(손보_성립료_07), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_07) / sum(손보_성립료_07)) * 100, 1)
									end
						end as 손보_유지율_07

				-- 13회차
				, sum(손보_성립료_13) as 손보_성립료_13
				, sum(손보_유지료_13) as 손보_유지료_13
				, case	when sum(손보_유지료_13) > sum(손보_성립료_13)
						then
							100
						else
							case	when isnull(sum(손보_성립료_13), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_13) / sum(손보_성립료_13)) * 100, 1)
									end
						end as 손보_유지율_13

				-- 2~6회차
				, sum(손보_성립료_0206) as 손보_성립료_0206
				, sum(손보_유지료_0206) as 손보_유지료_0206
				, case	when sum(손보_유지료_0206) > sum(손보_성립료_0206)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0206), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0206) / sum(손보_성립료_0206)) * 100, 1)
									end
						end as 손보_유지율_0206

				-- 2~13회차
				, sum(손보_성립료_0213) as 손보_성립료_0213
				, sum(손보_유지료_0213) as 손보_유지료_0213
				, case	when sum(손보_유지료_0213) > sum(손보_성립료_0213)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0213), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0213) / sum(손보_성립료_0213)) * 100, 1)
									end
						end as 손보_유지율_0213
		from	#계약마스터_일자별유지내역_연체_GRP

		union all

		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 순서3

				/* 생보 */
				-- 2회차
				, sum(생보_성립료_02) as 생보_성립료_02
				, sum(생보_유지료_02) as 생보_유지료_02
				, case	when sum(생보_유지료_02) > sum(생보_성립료_02)
						then
							100
						else
							case	when isnull(sum(생보_성립료_02), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_02) / sum(생보_성립료_02)) * 100, 1)
									end
						end as 생보_유지율_02

				-- 4회차
				, sum(생보_성립료_04) as 생보_성립료_04
				, sum(생보_유지료_04) as 생보_유지료_04
				, case	when sum(생보_유지료_04) > sum(생보_성립료_04)
						then
							100
						else
							case	when isnull(sum(생보_성립료_04), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_04) / sum(생보_성립료_04)) * 100, 1)
									end
						end as 생보_유지율_04

				-- 7회차
				, sum(생보_성립료_07) as 생보_성립료_07
				, sum(생보_유지료_07) as 생보_유지료_07
				, case	when sum(생보_유지료_07) > sum(생보_성립료_07)
						then
							100
						else
							case	when isnull(sum(생보_성립료_07), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_07) / sum(생보_성립료_07)) * 100, 1)
									end
						end as 생보_유지율_07

				-- 13회차
				, sum(생보_성립료_13) as 생보_성립료_13
				, sum(생보_유지료_13) as 생보_유지료_13
				, case	when sum(생보_유지료_13) > sum(생보_성립료_13)
						then
							100
						else
							case	when isnull(sum(생보_성립료_13), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_13) / sum(생보_성립료_13)) * 100, 1)
									end
						end as 생보_유지율_13

				-- 18회차
				, sum(생보_성립료_18) as 생보_성립료_18
				, sum(생보_유지료_18) as 생보_유지료_18
				, case	when sum(생보_유지료_18) > sum(생보_성립료_18)
						then
							100
						else
							case	when isnull(sum(생보_성립료_18), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_18) / sum(생보_성립료_18)) * 100, 1)
									end
						end as 생보_유지율_18

				-- 25회차
				, sum(생보_성립료_25) as 생보_성립료_25
				, sum(생보_유지료_25) as 생보_유지료_25
				, case	when sum(생보_유지료_25) > sum(생보_성립료_25)
						then
							100
						else
							case	when isnull(sum(생보_성립료_25), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_25) / sum(생보_성립료_25)) * 100, 1)
									end
						end as 생보_유지율_25

				-- 2~6회차
				, sum(생보_성립료_0206) as 생보_성립료_0206
				, sum(생보_유지료_0206) as 생보_유지료_0206
				, case	when sum(생보_유지료_0206) > sum(생보_성립료_0206)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0206), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0206) / sum(생보_성립료_0206)) * 100, 1)
									end
						end as 생보_유지율_0206

				-- 2~13회차
				, sum(생보_성립료_0213) as 생보_성립료_0213
				, sum(생보_유지료_0213) as 생보_유지료_0213
				, case	when sum(생보_유지료_0213) > sum(생보_성립료_0213)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0213), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0213) / sum(생보_성립료_0213)) * 100, 1)
									end
						end as 생보_유지율_0213

				-- 2~18회차
				, sum(생보_성립료_0218) as 생보_성립료_0218
				, sum(생보_유지료_0218) as 생보_유지료_0218
				, case	when sum(생보_유지료_0218) > sum(생보_성립료_0218)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0218), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0218) / sum(생보_성립료_0218)) * 100, 1)
									end
						end as 생보_유지율_0218

				-- 2~25회차
				, sum(생보_성립료_0225) as 생보_성립료_0225
				, sum(생보_유지료_0225) as 생보_유지료_0225
				, case	when sum(생보_유지료_0225) > sum(생보_성립료_0225)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0225), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0225) / sum(생보_성립료_0225)) * 100, 1)
									end
						end as 생보_유지율_0225

				/* 손보 */
				-- 2회차
				, sum(손보_성립료_02) as 손보_성립료_02
				, sum(손보_유지료_02) as 손보_유지료_02
				, case	when sum(손보_유지료_02) > sum(손보_성립료_02)
						then
							100
						else
							case	when isnull(sum(손보_성립료_02), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_02) / sum(손보_성립료_02)) * 100, 1)
									end
						end as 손보_유지율_02

				-- 4회차
				, sum(손보_성립료_04) as 손보_성립료_04
				, sum(손보_유지료_04) as 손보_유지료_04
				, case	when sum(손보_유지료_04) > sum(손보_성립료_04)
						then
							100
						else
							case	when isnull(sum(손보_성립료_04), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_04) / sum(손보_성립료_04)) * 100, 1)
									end
						end as 손보_유지율_04

				-- 7회차
				, sum(손보_성립료_07) as 손보_성립료_07
				, sum(손보_유지료_07) as 손보_유지료_07
				, case	when sum(손보_유지료_07) > sum(손보_성립료_07)
						then
							100
						else
							case	when isnull(sum(손보_성립료_07), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_07) / sum(손보_성립료_07)) * 100, 1)
									end
						end as 손보_유지율_07

				-- 13회차
				, sum(손보_성립료_13) as 손보_성립료_13
				, sum(손보_유지료_13) as 손보_유지료_13
				, case	when sum(손보_유지료_13) > sum(손보_성립료_13)
						then
							100
						else
							case	when isnull(sum(손보_성립료_13), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_13) / sum(손보_성립료_13)) * 100, 1)
									end
						end as 손보_유지율_13

				-- 2~6회차
				, sum(손보_성립료_0206) as 손보_성립료_0206
				, sum(손보_유지료_0206) as 손보_유지료_0206
				, case	when sum(손보_유지료_0206) > sum(손보_성립료_0206)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0206), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0206) / sum(손보_성립료_0206)) * 100, 1)
									end
						end as 손보_유지율_0206

				-- 2~13회차
				, sum(손보_성립료_0213) as 손보_성립료_0213
				, sum(손보_유지료_0213) as 손보_유지료_0213
				, case	when sum(손보_유지료_0213) > sum(손보_성립료_0213)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0213), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0213) / sum(손보_성립료_0213)) * 100, 1)
									end
						end as 손보_유지율_0213
		from	#계약마스터_일자별유지내역_연체_GRP as a
				inner join 점포마스터 as b (nolock)
				on a.지점코드 = b.점포코드
		where	본부코드 like @n본부코드 + '%'
		and		지사코드 like @n지사코드 + '%'
		and		지점코드 like @n지점코드 + '%'
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 순서3
		order by 순서3
	end -- end of if @당월연체구분 : 'B'
	else
	begin
		-- 당월 내역 재집계
		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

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
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명

		-- 집계 결과
		select	'' as 본부코드, '' as 지사코드, '' as 지점코드, '회사전체' as 본부명, '' as 지사명, '' as 지점명, 0 as 순서3

				/* 생보 */
				-- 3회차
				, sum(생보_성립료_03) as 생보_성립료_03
				, sum(생보_유지료_03) as 생보_유지료_03
				, case	when sum(생보_유지료_03) > sum(생보_성립료_03)
						then
							100
						else
							case	when isnull(sum(생보_성립료_03), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_03) / sum(생보_성립료_03)) * 100, 1)
									end
						end as 생보_유지율_03

				-- 5회차
				, sum(생보_성립료_05) as 생보_성립료_05
				, sum(생보_유지료_05) as 생보_유지료_05
				, case	when sum(생보_유지료_05) > sum(생보_성립료_05)
						then
							100
						else
							case	when isnull(sum(생보_성립료_05), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_05) / sum(생보_성립료_05)) * 100, 1)
									end
						end as 생보_유지율_05

				-- 8회차
				, sum(생보_성립료_08) as 생보_성립료_08
				, sum(생보_유지료_08) as 생보_유지료_08
				, case	when sum(생보_유지료_08) > sum(생보_성립료_08)
						then
							100
						else
							case	when isnull(sum(생보_성립료_08), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_08) / sum(생보_성립료_08)) * 100, 1)
									end
						end as 생보_유지율_08

				-- 14회차
				, sum(생보_성립료_14) as 생보_성립료_14
				, sum(생보_유지료_14) as 생보_유지료_14
				, case	when sum(생보_유지료_14) > sum(생보_성립료_14)
						then
							100
						else
							case	when isnull(sum(생보_성립료_14), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_14) / sum(생보_성립료_14)) * 100, 1)
									end
						end as 생보_유지율_14

				-- 19회차
				, sum(생보_성립료_19) as 생보_성립료_19
				, sum(생보_유지료_19) as 생보_유지료_19
				, case	when sum(생보_유지료_19) > sum(생보_성립료_19)
						then
							100
						else
							case	when isnull(sum(생보_성립료_19), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_19) / sum(생보_성립료_19)) * 100, 1)
									end
						end as 생보_유지율_19

				-- 26회차
				, sum(생보_성립료_26) as 생보_성립료_26
				, sum(생보_유지료_26) as 생보_유지료_26
				, case	when sum(생보_유지료_26) > sum(생보_성립료_26)
						then
							100
						else
							case	when isnull(sum(생보_성립료_26), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_26) / sum(생보_성립료_26)) * 100, 1)
									end
						end as 생보_유지율_26

				-- 3~7회차
				, sum(생보_성립료_0307) as 생보_성립료_0307
				, sum(생보_유지료_0307) as 생보_유지료_0307
				, case	when sum(생보_유지료_0307) > sum(생보_성립료_0307)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0307), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0307) / sum(생보_성립료_0307)) * 100, 1)
									end
						end as 생보_유지율_0307

				-- 3~14회차
				, sum(생보_성립료_0314) as 생보_성립료_0314
				, sum(생보_유지료_0314) as 생보_유지료_0314
				, case	when sum(생보_유지료_0314) > sum(생보_성립료_0314)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0314), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0314) / sum(생보_성립료_0314)) * 100, 1)
									end
						end as 생보_유지율_0314

				-- 3~19회차
				, sum(생보_성립료_0319) as 생보_성립료_0319
				, sum(생보_유지료_0319) as 생보_유지료_0319
				, case	when sum(생보_유지료_0319) > sum(생보_성립료_0319)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0319), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0319) / sum(생보_성립료_0319)) * 100, 1)
									end
						end as 생보_유지율_0319

				-- 3~26회차
				, sum(생보_성립료_0326) as 생보_성립료_0326
				, sum(생보_유지료_0326) as 생보_유지료_0326
				, case	when sum(생보_유지료_0326) > sum(생보_성립료_0326)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0326), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0326) / sum(생보_성립료_0326)) * 100, 1)
									end
						end as 생보_유지율_0326

				/* 손보 */
				-- 3회차
				, sum(손보_성립료_03) as 손보_성립료_03
				, sum(손보_유지료_03) as 손보_유지료_03
				, case	when sum(손보_유지료_03) > sum(손보_성립료_03)
						then
							100
						else
							case	when isnull(sum(손보_성립료_03), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_03) / sum(손보_성립료_03)) * 100, 1)
									end
						end as 손보_유지율_03

				-- 5회차
				, sum(손보_성립료_05) as 손보_성립료_05
				, sum(손보_유지료_05) as 손보_유지료_05
				, case	when sum(손보_유지료_05) > sum(손보_성립료_05)
						then
							100
						else
							case	when isnull(sum(손보_성립료_05), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_05) / sum(손보_성립료_05)) * 100, 1)
									end
						end as 손보_유지율_05

				-- 8회차
				, sum(손보_성립료_08) as 손보_성립료_08
				, sum(손보_유지료_08) as 손보_유지료_08
				, case	when sum(손보_유지료_08) > sum(손보_성립료_08)
						then
							100
						else
							case	when isnull(sum(손보_성립료_08), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_08) / sum(손보_성립료_08)) * 100, 1)
									end
						end as 손보_유지율_08

				-- 14회차
				, sum(손보_성립료_14) as 손보_성립료_14
				, sum(손보_유지료_14) as 손보_유지료_14
				, case	when sum(손보_유지료_14) > sum(손보_성립료_14)
						then
							100
						else
							case	when isnull(sum(손보_성립료_14), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_14) / sum(손보_성립료_14)) * 100, 1)
									end
						end as 손보_유지율_14

				-- 3~7회차
				, sum(손보_성립료_0307) as 손보_성립료_0307
				, sum(손보_유지료_0307) as 손보_유지료_0307
				, case	when sum(손보_유지료_0307) > sum(손보_성립료_0307)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0307), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0307) / sum(손보_성립료_0307)) * 100, 1)
									end
						end as 손보_유지율_0307

				-- 3~14회차
				, sum(손보_성립료_0314) as 손보_성립료_0314
				, sum(손보_유지료_0314) as 손보_유지료_0314
				, case	when sum(손보_유지료_0314) > sum(손보_성립료_0314)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0314), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0314) / sum(손보_성립료_0314)) * 100, 1)
									end
						end as 손보_유지율_0314
		from	#계약마스터_일자별유지내역_당월_GRP

		union all

		select	본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 순서3

				/* 생보 */
				-- 3회차
				, sum(생보_성립료_03) as 생보_성립료_03
				, sum(생보_유지료_03) as 생보_유지료_03
				, case	when sum(생보_유지료_03) > sum(생보_성립료_03)
						then
							100
						else
							case	when isnull(sum(생보_성립료_03), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_03) / sum(생보_성립료_03)) * 100, 1)
									end
						end as 생보_유지율_03

				-- 5회차
				, sum(생보_성립료_05) as 생보_성립료_05
				, sum(생보_유지료_05) as 생보_유지료_05
				, case	when sum(생보_유지료_05) > sum(생보_성립료_05)
						then
							100
						else
							case	when isnull(sum(생보_성립료_05), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_05) / sum(생보_성립료_05)) * 100, 1)
									end
						end as 생보_유지율_05

				-- 8회차
				, sum(생보_성립료_08) as 생보_성립료_08
				, sum(생보_유지료_08) as 생보_유지료_08
				, case	when sum(생보_유지료_08) > sum(생보_성립료_08)
						then
							100
						else
							case	when isnull(sum(생보_성립료_08), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_08) / sum(생보_성립료_08)) * 100, 1)
									end
						end as 생보_유지율_08

				-- 14회차
				, sum(생보_성립료_14) as 생보_성립료_14
				, sum(생보_유지료_14) as 생보_유지료_14
				, case	when sum(생보_유지료_14) > sum(생보_성립료_14)
						then
							100
						else
							case	when isnull(sum(생보_성립료_14), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_14) / sum(생보_성립료_14)) * 100, 1)
									end
						end as 생보_유지율_14

				-- 19회차
				, sum(생보_성립료_19) as 생보_성립료_19
				, sum(생보_유지료_19) as 생보_유지료_19
				, case	when sum(생보_유지료_19) > sum(생보_성립료_19)
						then
							100
						else
							case	when isnull(sum(생보_성립료_19), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_19) / sum(생보_성립료_19)) * 100, 1)
									end
						end as 생보_유지율_19

				-- 26회차
				, sum(생보_성립료_26) as 생보_성립료_26
				, sum(생보_유지료_26) as 생보_유지료_26
				, case	when sum(생보_유지료_26) > sum(생보_성립료_26)
						then
							100
						else
							case	when isnull(sum(생보_성립료_26), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_26) / sum(생보_성립료_26)) * 100, 1)
									end
						end as 생보_유지율_26

				-- 3~7회차
				, sum(생보_성립료_0307) as 생보_성립료_0307
				, sum(생보_유지료_0307) as 생보_유지료_0307
				, case	when sum(생보_유지료_0307) > sum(생보_성립료_0307)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0307), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0307) / sum(생보_성립료_0307)) * 100, 1)
									end
						end as 생보_유지율_0307

				-- 3~14회차
				, sum(생보_성립료_0314) as 생보_성립료_0314
				, sum(생보_유지료_0314) as 생보_유지료_0314
				, case	when sum(생보_유지료_0314) > sum(생보_성립료_0314)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0314), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0314) / sum(생보_성립료_0314)) * 100, 1)
									end
						end as 생보_유지율_0314

				-- 3~19회차
				, sum(생보_성립료_0319) as 생보_성립료_0319
				, sum(생보_유지료_0319) as 생보_유지료_0319
				, case	when sum(생보_유지료_0319) > sum(생보_성립료_0319)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0319), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0319) / sum(생보_성립료_0319)) * 100, 1)
									end
						end as 생보_유지율_0319

				-- 3~26회차
				, sum(생보_성립료_0326) as 생보_성립료_0326
				, sum(생보_유지료_0326) as 생보_유지료_0326
				, case	when sum(생보_유지료_0326) > sum(생보_성립료_0326)
						then
							100
						else
							case	when isnull(sum(생보_성립료_0326), 0) = 0
									then
										0
									else
										round((sum(생보_유지료_0326) / sum(생보_성립료_0326)) * 100, 1)
									end
						end as 생보_유지율_0326

				/* 손보 */
				-- 3회차
				, sum(손보_성립료_03) as 손보_성립료_03
				, sum(손보_유지료_03) as 손보_유지료_03
				, case	when sum(손보_유지료_03) > sum(손보_성립료_03)
						then
							100
						else
							case	when isnull(sum(손보_성립료_03), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_03) / sum(손보_성립료_03)) * 100, 1)
									end
						end as 손보_유지율_03

				-- 5회차
				, sum(손보_성립료_05) as 손보_성립료_05
				, sum(손보_유지료_05) as 손보_유지료_05
				, case	when sum(손보_유지료_05) > sum(손보_성립료_05)
						then
							100
						else
							case	when isnull(sum(손보_성립료_05), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_05) / sum(손보_성립료_05)) * 100, 1)
									end
						end as 손보_유지율_05

				-- 8회차
				, sum(손보_성립료_08) as 손보_성립료_08
				, sum(손보_유지료_08) as 손보_유지료_08
				, case	when sum(손보_유지료_08) > sum(손보_성립료_08)
						then
							100
						else
							case	when isnull(sum(손보_성립료_08), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_08) / sum(손보_성립료_08)) * 100, 1)
									end
						end as 손보_유지율_08

				-- 14회차
				, sum(손보_성립료_14) as 손보_성립료_14
				, sum(손보_유지료_14) as 손보_유지료_14
				, case	when sum(손보_유지료_14) > sum(손보_성립료_14)
						then
							100
						else
							case	when isnull(sum(손보_성립료_14), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_14) / sum(손보_성립료_14)) * 100, 1)
									end
						end as 손보_유지율_14

				-- 3~7회차
				, sum(손보_성립료_0307) as 손보_성립료_0307
				, sum(손보_유지료_0307) as 손보_유지료_0307
				, case	when sum(손보_유지료_0307) > sum(손보_성립료_0307)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0307), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0307) / sum(손보_성립료_0307)) * 100, 1)
									end
						end as 손보_유지율_0307

				-- 3~14회차
				, sum(손보_성립료_0314) as 손보_성립료_0314
				, sum(손보_유지료_0314) as 손보_유지료_0314
				, case	when sum(손보_유지료_0314) > sum(손보_성립료_0314)
						then
							100
						else
							case	when isnull(sum(손보_성립료_0314), 0) = 0
									then
										0
									else
										round((sum(손보_유지료_0314) / sum(손보_성립료_0314)) * 100, 1)
									end
						end as 손보_유지율_0314
		from	#계약마스터_일자별유지내역_당월_GRP as a
				inner join 점포마스터 as b (nolock)
				on a.지점코드 = b.점포코드
		where	본부코드 like @n본부코드 + '%'
		and		지사코드 like @n지사코드 + '%'
		and		지점코드 like @n지점코드 + '%'
		group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 순서3
		order by 순서3
	end -- end of if @당월연체구분 : 'A'
END

