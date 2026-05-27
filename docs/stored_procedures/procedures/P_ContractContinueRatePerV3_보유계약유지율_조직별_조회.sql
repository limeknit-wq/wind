-- =============================================
-- Author:		오종민
-- Create date: 2016.07.22
-- Description:	보유계약 유지율 조직별 조회

-- exec P_ContractContinueRatePerV3_보유계약유지율_조직별_조회 '0000000992', '201188', '201703', 'A', 'O', 'A'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractContinueRatePerV3_보유계약유지율_조직별_조회](
	@점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''

	, @기준년월			varchar(6)	= ''
	, @당월연체구분		varchar(1)	= ''
	, @회차구분			varchar(1)	= ''
	, @보험료금액구분	varchar(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n레벨				varchar(100)

		, @n조회시작회차	int
		, @n조회종료회차	int
		, @n통산명			varchar(10)
		, @n사원코드		varchar(20)

		, @보험사코드		varchar(10)		= ''
		, @보험사명			varchar(50)		= ''

		, @CREATEFIRSTSQL	varchar(max)	= ''
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''
		, @CREATEENDSQL		varchar(max)	= ''

		, @INSERTFIRSTSQL	varchar(max)	= ''
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''
		, @INSERTENDSQL		varchar(max)	= ''

		, @SELECTFIRSTSQL	varchar(max)	= ''
		, @SELECTSQL01		varchar(max)	= ''
		, @SELECTSQL02		varchar(max)	= ''
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''
		, @SELECTENDSQL		varchar(max)	= ''
		, @GROUPBYSQL01		varchar(max)	= ''
		, @GROUPBYSQL02		varchar(max)	= ''
		
		, @UPDATEFIRSTSQL	varchar(max)	= ''
		, @SUBUPDATESQL		varchar(max)	= ''
		, @UPDATEENDSQL		varchar(max)	= ''

	-- 레벨 -> 본부 : 2, 지사 : 4, 지점 : 5, 팀 : 6
	select	@n레벨 = 점포레벨
	from	점포마스터
	where	점포코드 = @점포코드

	/*
	select	@n조회시작회차	= case when @회차구분 in ('A', 'B', 'C', 'E') then '2'
	                               when @회차구분 = 'D' then '14'
								   when @회차구분 = 'F' then '3'
							  else '3' end
	select	@n조회종료회차	= case when @회차구분 = 'A' then '6'
	                               when @회차구분 = 'B' then '13'
								   when @회차구분 = 'C' then '18'
								   when @회차구분 in ('D', 'E') then '25'
								   when @회차구분 = 'F' then '14'
							  else '19' end

*/

    select	@n조회시작회차	= case when @회차구분 in ('A', 'B', 'C', 'E','O') then '2'
	                               when @회차구분 = 'D' then '14'
								   when @회차구분 in ('F','G','H','I','J','L','M','N') then '3'
								   when @회차구분 = 'K' then '15'
							  else '3' end
	select	@n조회종료회차	= case when @회차구분 = 'A' then '6'
	                               when @회차구분 = 'B' then '13'
								   when @회차구분 = 'C' then '18'
								   when @회차구분 in ('D', 'E','O') then '25'
								   when @회차구분 in ('F','I','L') then '14'
								   when @회차구분 in ('G','J','M') then '19'
								   when @회차구분 in ('K','N') then '26'
								   when @회차구분 = 'H' then '7'
							  else '19' end


	select	@n통산명		= convert(varchar(2), @n조회시작회차) + '~' + convert(varchar(2), @n조회종료회차) + '통산'
	select	@n사원코드		= case when isnull(@사원코드, '') <> '' then '%' + @사원코드 + '%' else '%%' end


	create table #계약마스터_일자별유지내역(
		본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(100)
		, 지사명		varchar(100)
		, 지점명		varchar(100)
		, 팀명			varchar(100)

		, 보험사코드	varchar(10)
		, 사원코드		varchar(10)
		, 사원명		varchar(50)

		, 유지회차		varchar(10)
		, 성립월		varchar(6)
		, 성립료전체	numeric(18, 0)
		, 유지료전체	numeric(18, 0)
	)

	
	IF @n레벨 IN ('0','2')
	BEGIN

		-- 계약 일자별 유지내역 기본 자료 집계(조직 및 사원을 시점별로)
		insert into #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드
					, 본부명, 지사명, 지점명, 팀명
					, 보험사코드, 사원코드, 사원명
					, 유지회차, 성립월, 성립료전체, 유지료전체
				)
		select	본부코드, 지사코드, 지점코드, 팀코드
				, a.본부명, a.지사명, a.지점명, a.팀명
				, 보험사코드, 사원코드, 사원명
				, 유지회차
				, case when 당월연체구분 = 'A' -- A:당월, B:연체
					   then substring(convert(varchar, dateadd(MM, -(유지회차 - 1), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  else substring(convert(varchar, dateadd(MM, -(유지회차), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  end as 성립월
				, isnull(성립료전체, 0) as 성립료전체, isnull(유지료전체, 0) as 유지료전체
		from	계약마스터_일자별유지내역 as a
				inner join F_ORG_TopDown(@점포코드) as b on a.본부코드 = b.점포코드
		where	기준년월 = @기준년월
		and		사원코드 like @n사원코드
		and		유지회차 between @n조회시작회차 and @n조회종료회차
		and		당월연체구분 = @당월연체구분
		and		보험료금액구분 = @보험료금액구분

		CREATE NONCLUSTERED INDEX BB_IDX1 on #계약마스터_일자별유지내역(본부코드,보험사코드,사원코드)

	END
	ELSE IF @n레벨 = '4'
	BEGIN
		-- 계약 일자별 유지내역 기본 자료 집계(조직 및 사원을 시점별로)
		insert into #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드
					, 본부명, 지사명, 지점명, 팀명
					, 보험사코드, 사원코드, 사원명
					, 유지회차, 성립월, 성립료전체, 유지료전체
				)
		select	본부코드, 지사코드, 지점코드, 팀코드
				, a.본부명, a.지사명, a.지점명, a.팀명
				, 보험사코드, 사원코드, 사원명
				, 유지회차
				, case when 당월연체구분 = 'A' -- A:당월, B:연체
					   then substring(convert(varchar, dateadd(MM, -(유지회차 - 1), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  else substring(convert(varchar, dateadd(MM, -(유지회차), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  end as 성립월
				, isnull(성립료전체, 0) as 성립료전체, isnull(유지료전체, 0) as 유지료전체
		from	계약마스터_일자별유지내역 as a
				inner join F_ORG_TopDown(@점포코드) as b on a.지사코드 = b.점포코드
		where	기준년월 = @기준년월
		and		사원코드 like @n사원코드
		and		유지회차 between @n조회시작회차 and @n조회종료회차
		and		당월연체구분 = @당월연체구분
		and		보험료금액구분 = @보험료금액구분

		CREATE NONCLUSTERED INDEX BB_IDX2 on #계약마스터_일자별유지내역(본부코드,지사코드,보험사코드,사원코드)
	END
	ELSE IF @n레벨 = '5'
	BEGIN
		-- 계약 일자별 유지내역 기본 자료 집계(조직 및 사원을 시점별로)
		insert into #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드
					, 본부명, 지사명, 지점명, 팀명
					, 보험사코드, 사원코드, 사원명
					, 유지회차, 성립월, 성립료전체, 유지료전체
				)
		select	본부코드, 지사코드, 지점코드, 팀코드
				, a.본부명, a.지사명, a.지점명, a.팀명
				, 보험사코드, 사원코드, 사원명
				, 유지회차
				, case when 당월연체구분 = 'A' -- A:당월, B:연체
					   then substring(convert(varchar, dateadd(MM, -(유지회차 - 1), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  else substring(convert(varchar, dateadd(MM, -(유지회차), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  end as 성립월
				, isnull(성립료전체, 0) as 성립료전체, isnull(유지료전체, 0) as 유지료전체
		from	계약마스터_일자별유지내역 as a
				inner join F_ORG_TopDown(@점포코드) as b on a.지점코드 = b.점포코드
		where	기준년월 = @기준년월
		and		사원코드 like @n사원코드
		and		유지회차 between @n조회시작회차 and @n조회종료회차
		and		당월연체구분 = @당월연체구분
		and		보험료금액구분 = @보험료금액구분

		CREATE NONCLUSTERED INDEX BB_IDX3 on #계약마스터_일자별유지내역(본부코드,지사코드,지점코드,보험사코드,사원코드)
	END
	ELSE IF @n레벨 = '6'
	BEGIN
		-- 계약 일자별 유지내역 기본 자료 집계(조직 및 사원을 시점별로)
		insert into #계약마스터_일자별유지내역(본부코드, 지사코드, 지점코드, 팀코드
					, 본부명, 지사명, 지점명, 팀명
					, 보험사코드, 사원코드, 사원명
					, 유지회차, 성립월, 성립료전체, 유지료전체
				)
		select	본부코드, 지사코드, 지점코드, 팀코드
				, a.본부명, a.지사명, a.지점명, a.팀명
				, 보험사코드, 사원코드, 사원명
				, 유지회차
				, case when 당월연체구분 = 'A' -- A:당월, B:연체
					   then substring(convert(varchar, dateadd(MM, -(유지회차 - 1), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  else substring(convert(varchar, dateadd(MM, -(유지회차), convert(datetime, 기준년월 + '01')), 112), 1, 6)
				  end as 성립월
				, isnull(성립료전체, 0) as 성립료전체, isnull(유지료전체, 0) as 유지료전체
		from	계약마스터_일자별유지내역 as a
				inner join F_ORG_TopDown(@점포코드) as b on a.팀코드 = b.점포코드
		where	기준년월 = @기준년월
		and		사원코드 like @n사원코드
		and		유지회차 between @n조회시작회차 and @n조회종료회차
		and		당월연체구분 = @당월연체구분
		and		보험료금액구분 = @보험료금액구분

		CREATE NONCLUSTERED INDEX BB_IDX4 on #계약마스터_일자별유지내역(본부코드,지사코드,지점코드,팀코드,보험사코드,사원코드)
	END


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE not in ('*')
		and YN_USE = 'T'

		union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약 일자별 유지내역 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_성립료전체	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지료전체	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지율		numeric(18, 4)	default 0.0'

		-- 계약 일자별 유지내역 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_성립료전체, ' + @보험사명 + '_유지료전체'


		-- 계약 일자별 유지내역 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 성립료전체 else 0 end) as ' + @보험사명 + '_성립료전체'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지료전체 else 0 end) as ' + @보험사명 + '_유지료전체'
			end -- end of else
		end -- end of else

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @보험사명 + '_유지율 = case when isnull(' + @보험사명 + '_유지료전체, 0) > isnull(' + @보험사명 + '_성립료전체, 0) then 100'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             else case when isnull(' + @보험사명 + '_성립료전체, 0) = 0 then 0'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                                  else round(isnull(' + @보험사명 + '_유지료전체, 0) / isnull(' + @보험사명 + '_성립료전체, 0) * 100, 4) end'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             end '

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ 'create table #계약마스터_일자별유지내역_자료('
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	본부코드			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 지사코드			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 지점코드			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 팀코드			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 본부명			varchar(100)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 지사명			varchar(100)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 지점명			varchar(100)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 팀명				varchar(100)'

	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 사원코드			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 사원명			varchar(50)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 유지회차			varchar(10)'
	select @CREATEFIRSTSQL	= @CREATEFIRSTSQL	+ '	, 성립월			varchar(8)'

	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_성립료전체	numeric(18, 0)'
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_유지료전체	numeric(18, 0)'
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_유지율		numeric(18, 4)'
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 순서				int'
	select @CREATEENDSQL	= @CREATEENDSQL		+ ')'


	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTFIRSTSQL	= @INSERTFIRSTSQL	+ 'insert into #계약마스터_일자별유지내역_자료(본부코드, 지사코드, 지점코드, 팀코드'
	select @INSERTFIRSTSQL	= @INSERTFIRSTSQL	+ ', 본부명, 지사명, 지점명, 팀명'
	select @INSERTFIRSTSQL	= @INSERTFIRSTSQL	+ ', 사원코드, 사원명'
	select @INSERTFIRSTSQL	= @INSERTFIRSTSQL	+ ', 유지회차, 성립월, 순서'

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL	= @INSERTENDSQL		+ ', 전체_성립료전체, 전체_유지료전체, 전체_유지율'
	select @INSERTENDSQL	= @INSERTENDSQL		+ ')'

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	if @n레벨 = '0' and @n사원코드 = '%%' -- 전체로 조회했을 때..
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	''' + @점포코드 + ''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, ''회사전체'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, '''' as 사원코드, '''' as 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ '  '
	end

	if @n레벨 = '2' and @n사원코드 = '%%'
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, '''' as 사원코드, '''' as 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 본부코드, 본부명, 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ ' group by 본부코드, 본부명 '
	end

	if @n레벨 = '4' and @n사원코드 = '%%'
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, '''' as 사원코드, '''' as 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 본부코드, 지사코드, 본부명, 지사명, 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ ' group by 본부코드, 지사코드, 본부명, 지사명 '
	end

	if @n레벨 = '5' and @n사원코드 = '%%'
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	본부코드, 지사코드, 지점코드, '''' as 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 본부명, 지사명, 지점명, '''' as 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, '''' as 사원코드, '''' as 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명, 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ ' group by 본부코드, 지사코드, 지점코드, 본부명, 지사명, 지점명 '
	end

	if @n레벨 = '6' and @n사원코드 = '%%'
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 본부명, 지사명, 지점명, 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, '''' as 사원코드, '''' as 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ ' group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명 '
	end

	if @n사원코드 <> '%%'
	begin
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ ' select	본부코드, 지사코드, 지점코드, 팀코드 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 본부명, 지사명, 지점명, 팀명 '
		select @SELECTFIRSTSQL	= @SELECTFIRSTSQL	+ '			, 사원코드, 사원명 '

		select @GROUPBYSQL01	= @GROUPBYSQL01		+ ' group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드, 사원명, 유지회차, 성립월 '
		select @GROUPBYSQL02	= @GROUPBYSQL02		+ ' group by 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명 , 사원코드, 사원명 '
	end

	select @SELECTSQL01		= @SELECTSQL01		+ '			, 유지회차, 성립월, 0 as 순서 '
	select @SELECTSQL02		= @SELECTSQL02		+ '			, ''' + @n통산명 + ''' as 유지회차, '''' as 성립월, 10 as 순서 '

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, isnull(sum(성립료전체), 0) as 전체_성립료전체 '
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, isnull(sum(유지료전체), 0) as 전체_유지료전체 '
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
	select @SELECTENDSQL	= @SELECTENDSQL		+ ' from	#계약마스터_일자별유지내역 '





	-- 계약 일자별 유지내역 자료에 전체_수금율 Update 쿼리 문장
	select @UPDATEFIRSTSQL	= @UPDATEFIRSTSQL	+ ' update	a '
	select @UPDATEFIRSTSQL	= @UPDATEFIRSTSQL	+ ' set		전체_유지율 = case when isnull(전체_유지료전체, 0) > isnull(전체_성립료전체, 0) then 100 '
	select @UPDATEFIRSTSQL	= @UPDATEFIRSTSQL	+ '                       else case when isnull(전체_성립료전체, 0) = 0 then 0 '
	select @UPDATEFIRSTSQL	= @UPDATEFIRSTSQL	+ '                            else round(isnull(전체_유지료전체, 0) / isnull(전체_성립료전체, 0) * 100, 4) end '
	select @UPDATEFIRSTSQL	= @UPDATEFIRSTSQL	+ '                       end '

	select @UPDATEENDSQL	= @UPDATEENDSQL		+ ' from	#계약마스터_일자별유지내역_자료 as a '

	declare @SQL_AB varchar(max),

	        @SQL_A  VARCHAR(1000),   
	        @SQL_B  VARCHAR(1000),
			@SQL_C  VARCHAR(1000),
			@SQL_D  VARCHAR(1000),
			@SQL_F  VARCHAR(1000),
			@SQL_G  VARCHAR(1000),
			@SQL_E  VARCHAR(1000),
			@SQL_EE  VARCHAR(1000),

			@SQL_H  VARCHAR(1000),
			@SQL_I  VARCHAR(1000),
			@SQL_J  VARCHAR(1000),
			@SQL_K  VARCHAR(1000),
			@SQL_N  VARCHAR(1000),
			@SQL_O  VARCHAR(1000)

	if @당월연체구분 = 'B' begin-- 연체	
	    set @SQL_A =
		    + ' ' + '  select * from (  select *,''12~6통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 <= 6 '
	    set @SQL_B =	+ ' ' + '    union '
		    + ' ' + '    select *,''22~13통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 <= 13  '
	    set @SQL_C =	+ ' ' + '    union '
		  	+ ' ' + '    select *,''32~18통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 <= 18 '
		set @SQL_F =	+ ' ' + '    union '
			+ ' ' + '    select *,''43~14통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차  >= 3 and 유지회차 <= 14 '
		set @SQL_D =	+ ' ' + '    union '
			+ ' ' + '    select *,''514~19통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 14 and 유지회차 <= 25 '
		set @SQL_G =	+ ' ' + '    union '
			+ ' ' + '    select *,''63~19통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 3 and 유지회차 <= 19 '
		set @SQL_E =	+ ' ' + '    union '
		    + ' ' + '    select *,''72~25통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 2 and 유지회차 <= 25 '
        set @SQL_EE =
		+ ' ' + '    ) dd '
		+ ' ' + 'order by dd.순서,dd.회차구분, dd.성립월 desc   '

		select @SQL_AB = @SQL_A + ( case @회차구분 when 'E' then @SQL_B + @SQL_C + @SQL_F + @SQL_D + @SQL_G + @SQL_E
		                                           when 'G' then @SQL_B + @SQL_C + @SQL_F + @SQL_D + @SQL_G
												   when 'F' then @SQL_B + @SQL_C + @SQL_F  
												   when 'D' then @SQL_B + @SQL_C + @SQL_F + @SQL_D +  @SQL_E
												   when 'C' then @SQL_B + @SQL_C 
												   when 'B' then @SQL_B 
												   else ''
                                     end ) + @SQL_EE
     end

     if @당월연체구분 = 'A'  begin
	 
	   
	   set @SQL_H =
		   + ' ' + '  select * from (  select *,''13~7통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 3 and 유지회차 <= 7 '
	   set @SQL_I =	+ ' ' + '    union '
		   + ' ' + '    select *,''23~14통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 <= 14  '
	   set @SQL_J =	+ ' ' + '    union '
		   + ' ' + '    select *,''33~19통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 <= 19 '
	   set @SQL_K =	+ ' ' + '    union '
		   + ' ' + '    select *,''415~25통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차  >= 15 and 유지회차 <= 26 '
	   set @SQL_O =+ ' ' + '     '
		   + ' ' + '    select *,''52~25통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 2 and 유지회차 <= 25 ' 
       set @SQL_N =+ ' ' + '    union '
		   + ' ' + '    select *,''63~26통산'' as 회차구분  from #계약마스터_일자별유지내역_자료 where 순서 = 0 and 유지회차 >= 3 and 유지회차 <= 26 ' 
   	   set @SQL_EE =+ ' ' + '    ) dd '
		   + ' ' + 'order by dd.순서,dd.회차구분, dd.성립월 desc   '
          
		  if @회차구분 ='O' -- 당월 2~25회차
		     select @SQL_AB = 'select * from ( ' + @SQL_O  + @SQL_EE
		 
		  else
		   select @SQL_AB = @SQL_H + ( case @회차구분 when 'N' then @SQL_I + @SQL_J + @SQL_K + @SQL_N
		                                              when 'K' then @SQL_I + @SQL_J + @SQL_K
												      when 'J' then @SQL_I + @SQL_J 
												      when 'I' then @SQL_I 
													 -- when 'O' then @SQL_O 
													  else ''
                                        end ) + @SQL_EE

      end

	
	--PRINT @CREATEFIRSTSQL
	--PRINT @SUBCREATESQL01
	--PRINT @CREATEENDSQL
	--
	--PRINT @INSERTFIRSTSQL
	--PRINT @SUBINSERTSQL01
	--PRINT @INSERTENDSQL
	--
	--PRINT @SELECTFIRSTSQL
	--PRINT @SELECTSQL01
	--PRINT @SUBSELECTSQL01
	--PRINT @SUBSELECTSQL02
	--PRINT @SUBSELECTSQL03
	--PRINT @SELECTENDSQL
	--PRINT @GROUPBYSQL01
	--
	--PRINT '14 ' + @INSERTFIRSTSQL
	--PRINT '13 ' + @SUBINSERTSQL01
	--PRINT '12 ' + @INSERTENDSQL
	--
	--PRINT '11 ' + @SELECTFIRSTSQL
	--PRINT '10 ' + @SELECTSQL02
	--PRINT '9 ' + @SUBSELECTSQL01
	--PRINT '8 ' + @SUBSELECTSQL02
	--PRINT '7 ' + @SUBSELECTSQL03
	--PRINT '6 ' + @SELECTENDSQL
	--PRINT '5 ' + @GROUPBYSQL02
	--
	--PRINT '4 ' + @UPDATEFIRSTSQL
	--PRINT '3 ' + @SUBUPDATESQL
	--PRINT '2 ' + @UPDATEENDSQL
	--PRINT '1 ' + @SQL_AB



	-- 변수에 담은 전체 쿼리 한 번에 실행
	exec(
		-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장
		@CREATEFIRSTSQL + @SUBCREATESQL01 + @CREATEENDSQL

		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(성립월, 유지회차, 조직별 집계)
		+ ' ' + @INSERTFIRSTSQL + @SUBINSERTSQL01 + @INSERTENDSQL
		+ @SELECTFIRSTSQL + @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL
		+ @GROUPBYSQL01

		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(조직별 집계)
		+ ' ' + @INSERTFIRSTSQL + @SUBINSERTSQL01 + @INSERTENDSQL
		+ @SELECTFIRSTSQL + @SELECTSQL02 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTENDSQL
		+ @GROUPBYSQL02
		
		-- 계약 일자별 유지내역 자료에 조직코드 및 조직명 Update 쿼리 문장
		+ ' ' + @UPDATEFIRSTSQL + @SUBUPDATESQL + @UPDATEENDSQL
		+ ' ' + @SQL_AB
		-- 전체 결과 쿼리 문장
		--+ ' ' + 'select * from ( select *, ( case when isnumeric(유지회차)=1 then '
		--+ ' ' + '                  case when 유지회차 <= 6  then ''12~6통산'' '
		--+ ' ' + '                   when 유지회차 <= 13 then ''22~13통산'' '
		--+ ' ' + '                   when 유지회차 <= 18 then ''32~18통산'' '
		--+ ' ' + '                   when 유지회차 >= 14 and 유지회차 <= 25 then ''414~25통산'' '
		--+ ' ' + '                   when 유지회차 >= 3 and 유지회차 <= 14  then ''53~14통산'' '
		--+ ' ' + '                   when 유지회차 >= 3 and 유지회차 <= 19  then ''63~19통산'' '
		--+ ' ' + '                   when 유지회차 >= 2 and 유지회차 <= 25  then ''72~25통산'' '
		--+ ' ' + '                    end end) as 회차구분 from #계약마스터_일자별유지내역_자료 where 순서 = 0'
		 
	)
END
 
