-- =============================================
-- Author:		오종민
-- Create date: 2016.07.15
-- Description:	보험사별 정산 유지율 조회

-- exec P_ContractKeepCnt_보험사정산유지율_조회 '0000000011', '201511', 'FIX', 'A', 'A'
-- exec P_ContractKeepCnt_보험사정산유지율_조회 '0000000011', '201511', 'NOFIX', 'A', 'A', 2, 99
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractKeepCnt_보험사정산유지율_조회](
	@점포코드			varchar(10) = ''
	, @기준년월			varchar(6)	= ''
	, @회차구분			varchar(10)	= ''
	, @당월연체구분		varchar(1)	= ''
	, @보험료금액구분	varchar(1)	= ''
	, @조회시작회차		int			= 0
	, @조회종료회차		int			= 0
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n점포코드			varchar(10)
		, @n점포명			varchar(50)

		, @보험사코드		varchar(10)		= ''
		, @보험사명			varchar(50)		= ''

		-- 자료 집계용 TABLE CREATE 쿼리용 변수
		, @CREATESQL01		varchar(max)	= ''
		, @CREATESQL02		varchar(max)	= ''
		
		-- 공통 사용 INSERT 쿼리용 변수
		, @INSERTSQL01		varchar(max)	= ''
		, @INSERTSQL02		varchar(max)	= ''

		-- 공통 사용 SELECT 쿼리용 변수
		, @COMMSELECTSQL01	varchar(max)	= ''
		, @COMMSELECTSQL02	varchar(max)	= ''
		, @COMMFROMSQL		varchar(max)	= ''
		, @COMMWHERESQL		varchar(max)	= ''
		, @COMMGROUPBYSQL	varchar(max)	= ''

		-- UPDATE 쿼리용 변수
		, @UPDATESQL01		varchar(max)	= ''
		, @UPDATESQL02		varchar(max)	= ''

		-- SELECT(회차, 순서), WHERE, GROUP BY 쿼리용 변수
		, @SELSQL01			varchar(max)	= ''
		, @WHERESQL01		varchar(max)	= ''
		, @GROUPBYSQL01		varchar(max)	= ''

		, @SELSQL02			varchar(max)	= ''
		, @WHERESQL02		varchar(max)	= ''
		, @GROUPBYSQL02		varchar(max)	= ''

		, @SELSQL03			varchar(max)	= ''
		, @WHERESQL03		varchar(max)	= ''
		, @GROUPBYSQL03		varchar(max)	= ''

		, @SELSQL04			varchar(max)	= ''
		, @WHERESQL04		varchar(max)	= ''
		, @GROUPBYSQL04		varchar(max)	= ''

		, @SELSQL05			varchar(max)	= ''
		, @WHERESQL05		varchar(max)	= ''
		, @GROUPBYSQL05		varchar(max)	= ''

		, @SELSQL06			varchar(max)	= ''
		, @WHERESQL06		varchar(max)	= ''
		, @GROUPBYSQL06		varchar(max)	= ''

		, @SELSQL07			varchar(max)	= ''
		, @WHERESQL07		varchar(max)	= ''
		, @GROUPBYSQL07		varchar(max)	= ''

		, @SELSQL08			varchar(max)	= ''
		, @WHERESQL08		varchar(max)	= ''
		, @GROUPBYSQL08		varchar(max)	= ''

		, @SELSQL09			varchar(max)	= ''
		, @WHERESQL09		varchar(max)	= ''
		, @GROUPBYSQL09		varchar(max)	= ''

		-- 보험사 Loop TABLE CREATE 쿼리용 변수
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''

		-- 보험사 Loop INSERT 쿼리용 변수
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''

		-- 보험사 Loop SELECT 쿼리용 변수
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''

		-- 보험사 Loop UPDATE 쿼리용 변수
		, @SUBUPDATESQL		varchar(max)	= ''


	-- 검색한 점포코드 및 점포명 셋팅
	select	@n점포코드 = 점포코드
			, @n점포명 = 점포명
	from	점포마스터
	where	점포코드 = @점포코드

	if @n점포코드 = '0000000001' select @n점포명 = '회사전체'


	create table #계약마스터_건별유지내역(
		점포코드		varchar(10)
		, 점포명		varchar(50)
		, 보험사코드	varchar(10)

		, 회차			varchar(10)
		, 모집고		numeric(18, 0)
		, 유지고		numeric(18, 0)
	)


	if @회차구분 = 'FIX'
	begin
		-- 계약 일자별 유지내역 기본 자료 "2~6회차" 집계(조직 시점별로)
		insert into #계약마스터_건별유지내역(점포코드, 점포명, 보험사코드, 회차, 모집고, 유지고)
		select	@n점포코드, @n점포명, a.보험사코드
				, case when @당월연체구분 = 'A' -- A:당월, B:연체
				       then a.회차
				  else case when a.보험사코드 = 'ISR202'
							then convert(int, a.회차) + 1
					   else convert(int, a.회차) - 1 end
				  end as 회차
				, case when @보험료금액구분 = 'A' then isnull(보험료, 0) else isnull(모집환산료, 0) end as 모집고
				, case when @보험료금액구분 = 'A' then isnull(유지보험료, 0) else isnull(유지환산료, 0) end as 유지고
		from	계약마스터_건별유지내역 as A
				
				left outer join 사원_사용인코드 as J
				on A.사용인코드 = J.사용인코드
				and A.보험사코드 = J.보험사코드

				inner join (
					select	점포코드, 점포명, 레벨
					from	F_ORG_TopDown_과거시점조직연동(@점포코드, @기준년월)
				) as ORG
				on A.점포코드 = ORG.점포코드
		where	A.기준년월 = @기준년월
	end

	if @회차구분 = 'NOFIX'
	begin
		-- 계약 일자별 유지내역 기본 자료 집계(조직 시점별로)
		insert into #계약마스터_건별유지내역(점포코드, 점포명, 보험사코드, 회차, 모집고, 유지고)
		select	@n점포코드, @n점포명, a.보험사코드
				, case when @당월연체구분 = 'A' -- A:당월, B:연체
				       then a.회차
				  else case when a.보험사코드 = 'ISR202'
							then convert(int, a.회차) + 1
					   else convert(int, a.회차) - 1 end
				  end as 회차
				, case when @보험료금액구분 = 'A' then isnull(보험료, 0) else isnull(모집환산료, 0) end as 모집고
				, case when @보험료금액구분 = 'A' then isnull(유지보험료, 0) else isnull(유지환산료, 0) end as 유지고
		from	계약마스터_건별유지내역 as A
				
				left outer join 사원_사용인코드 as J
				on A.사용인코드 = J.사용인코드
				and A.보험사코드 = J.보험사코드

				inner join (
					select	점포코드, 점포명, 레벨
					from	F_ORG_TopDown_과거시점조직연동(@점포코드, @기준년월)
				) as ORG
				on A.점포코드 = ORG.점포코드
		where	A.기준년월 = @기준년월
		and		A.회차 between @조회시작회차 and @조회종료회차
	end


	-- 조직별 재적 집계
	select	b.본부, b.지사, b.지점, b.팀, a.단축본부명 as 본부명, a.지사명, a.지점명, a.팀명, count(a.사원코드) as 재적수
	into	#조직별재적
	from	사원마스터v as a
			inner join F_ORG_TopDown(@점포코드) as b
			on a.팀 = b.팀
	where	a.퇴직여부 <> 'T'
	group by b.본부, b.지사, b.지점, b.팀, a.단축본부명, a.지사명, a.지점명, a.팀명


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE <> '*'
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
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_모집고	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지고	numeric(18, 0)	default 0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_유지율	numeric(18, 4)	default 0.0'

		-- 계약 일자별 유지내역 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_모집고, ' + @보험사명 + '_유지고'


		-- 계약 일자별 유지내역 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 모집고 else 0 end) as ' + @보험사명 + '_모집고'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@보험사코드, 4) + ''' then 유지고 else 0 end) as ' + @보험사명 + '_유지고'
		end -- end of if @보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 모집고 else 0 end) as ' + @보험사명 + '_모집고'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지고 else 0 end) as ' + @보험사명 + '_유지고'
			end -- end of if left(@보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 모집고 else 0 end) as ' + @보험사명 + '_모집고'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @보험사코드 + ''' then 유지고 else 0 end) as ' + @보험사명 + '_유지고'
			end -- end of else
		end -- end of else

		select @SUBUPDATESQL = @SUBUPDATESQL + ', ' + @보험사명 + '_유지율 = case when isnull(' + @보험사명 + '_모집고, 0) = 0 then 0'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             else floor(' + @보험사명 + '_유지고 / ' + @보험사명 + '_모집고 * 1000) / 10'
		select @SUBUPDATESQL = @SUBUPDATESQL + '                             end '

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATESQL01 = @CREATESQL01 + 'create table #계약마스터_건별유지내역_자료('
	select @CREATESQL01 = @CREATESQL01 + '	점포코드		varchar(10)'
	select @CREATESQL01 = @CREATESQL01 + '	, 점포명		varchar(50)'
	select @CREATESQL01 = @CREATESQL01 + '	, 회차			varchar(10)'

	-- 계약 일자별 유지내역 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_모집고	numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_유지고	numeric(18, 0)'
	select @CREATESQL02 = @CREATESQL02 + '	, 전체_유지율	numeric(18, 4)'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서			int'
	select @CREATESQL02 = @CREATESQL02 + '	, 순서2			int'
	select @CREATESQL02 = @CREATESQL02 + ')'


	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTSQL01 = @INSERTSQL01 + 'insert into #계약마스터_건별유지내역_자료(점포코드, 점포명'

	-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTSQL02 = @INSERTSQL02 + ', 전체_모집고, 전체_유지고, 전체_유지율'
	select @INSERTSQL02 = @INSERTSQL02 + ', 회차, 순서, 순서2'
	select @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 업데이트용 쿼리 문장
	select @UPDATESQL01		= @UPDATESQL01		+ ' update	a '
	select @UPDATESQL01		= @UPDATESQL01		+ '	set		전체_유지율 = case when isnull(전체_모집고, 0) = 0 then 0 '
	select @UPDATESQL01		= @UPDATESQL01		+ '			              else floor(전체_유지고 / 전체_모집고 * 1000) / 10 '
	select @UPDATESQL01		= @UPDATESQL01		+ '			              end '

	select @UPDATESQL02		= @UPDATESQL02		+ ' from	#계약마스터_건별유지내역_자료 a '


	if @회차구분 = 'NOFIX'
	begin
		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 3)
		select @COMMSELECTSQL01 = @COMMSELECTSQL01	+ ' select	점포코드, 점포명 '

		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 4)
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, isnull(sum(모집고), 0) as 전체_모집고 '
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, isnull(sum(유지고), 0) as 전체_유지고 '
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
		select @COMMFROMSQL		= @COMMFROMSQL		+ ' from	#계약마스터_건별유지내역 '
		select @COMMGROUPBYSQL	= @COMMGROUPBYSQL	+ ' group by 점포코드, 점포명'

		-- 회차별 집계용 쿼리 문장
		select @SELSQL01		= @SELSQL01			+ '			, 회차, 1 as 순서, convert(int, 회차) as 순서2 '
		select @GROUPBYSQL01	= @COMMGROUPBYSQL	+ ', 회차'

		-- 전체 집계용 쿼리 문장
		select @SELSQL02		= @SELSQL02			+ '			, ''통산'' as 회차, 2 as 순서, 99 as 순서2 '
		select @GROUPBYSQL02	= @COMMGROUPBYSQL


		exec(
			-- 계약 건별 유지내역 자료 집계용 Table 생성 쿼리 문장
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02

			-- 회차별 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL01
			+ @COMMFROMSQL
			+ @GROUPBYSQL01

			-- 전체 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL02
			+ @COMMFROMSQL
			+ @GROUPBYSQL02

			-- 계약 건별 유지내역 자료 유지율 UPDATE 실행 쿼리
			+ ' ' + @UPDATESQL01 + @SUBUPDATESQL + @UPDATESQL02

			+ ' ' + 'select	* '
			+ ' ' + 'from	#계약마스터_건별유지내역_자료 '
			+ ' ' + 'order by 순서, 순서2 '
		)
	end

	if @회차구분 = 'FIX'
	begin
		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 3)
		select @COMMSELECTSQL01 = @COMMSELECTSQL01	+ ' select	점포코드, 점포명 '

		-- 계약 일자별 유지내역 자료 집계 Insert -> Select 쿼리 문장(Part 4)
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, isnull(sum(모집고), 0) as 전체_모집고 '
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, isnull(sum(유지고), 0) as 전체_유지고 '
		select @COMMSELECTSQL02 = @COMMSELECTSQL02	+ '			, convert(numeric(18, 4), 0.0) as 전체_유지율 '
		select @COMMFROMSQL		= @COMMFROMSQL		+ ' from	#계약마스터_건별유지내역 '
		select @COMMWHERESQL	= @COMMWHERESQL		+ ' where	회차 between '
		select @COMMGROUPBYSQL	= @COMMGROUPBYSQL	+ ' group by 점포코드, 점포명'

		-- 2~6회차 집계용 쿼리 문장
		select @SELSQL01		= @SELSQL01			+ '			, 회차, 1 as 순서, convert(int, 회차) as 순서2 '
		select @WHERESQL01		= @COMMWHERESQL		+ ' 2 and 6 '
		select @GROUPBYSQL01	= @COMMGROUPBYSQL	+ ', 회차'

		-- 2~6통산 집계용 쿼리 문장
		select @SELSQL02		= @SELSQL02			+ '			, ''2~6통산'' as 회차, 2 as 순서, 99 as 순서2 '
		select @WHERESQL02		= @COMMWHERESQL		+ ' 2 and 6 '
		select @GROUPBYSQL02	= @COMMGROUPBYSQL

		-- 7~13회차 집계용 쿼리 문장
		select @SELSQL03		= @SELSQL03			+ '			, 회차, 3 as 순서, convert(int, 회차) as 순서2 '
		select @WHERESQL03		= @COMMWHERESQL		+ ' 7 and 13 '
		select @GROUPBYSQL03	= @COMMGROUPBYSQL	+ ', 회차'

		-- 2~13통산 집계용 쿼리 문장
		select @SELSQL04		= @SELSQL04			+ '			, ''2~13통산'' as 회차, 4 as 순서, 99 as 순서2 '
		select @WHERESQL04		= @COMMWHERESQL		+ ' 2 and 13 '
		select @GROUPBYSQL04	= @COMMGROUPBYSQL

		-- 14~18회차 집계용 쿼리 문장
		select @SELSQL05		= @SELSQL05			+ '			, 회차, 5 as 순서, convert(int, 회차) as 순서2 '
		select @WHERESQL05		= @COMMWHERESQL		+ ' 14 and 18 '
		select @GROUPBYSQL05	= @COMMGROUPBYSQL	+ ', 회차'

		-- 2~18통산 집계용 쿼리 문장
		select @SELSQL06		= @SELSQL06			+ '			, ''2~18통산'' as 회차, 6 as 순서, 99 as 순서2 '
		select @WHERESQL06		= @COMMWHERESQL		+ ' 2 and 18 '
		select @GROUPBYSQL06	= @COMMGROUPBYSQL

		-- 19~25회차 집계용 쿼리 문장
		select @SELSQL07		= @SELSQL07			+ '			, 회차, 7 as 순서, convert(int, 회차) as 순서2 '
		select @WHERESQL07		= @COMMWHERESQL		+ ' 19 and 25 '
		select @GROUPBYSQL07	= @COMMGROUPBYSQL	+ ', 회차'

		-- 14~25통산 집계용 쿼리 문장
		select @SELSQL08		= @SELSQL08			+ '			, ''14~25통산'' as 회차, 8 as 순서, 99 as 순서2 '
		select @WHERESQL08		= @COMMWHERESQL		+ ' 14 and 25 '
		select @GROUPBYSQL08	= @COMMGROUPBYSQL

		-- 2~25통산 집계용 쿼리 문장
		select @SELSQL09		= @SELSQL09			+ '			, ''2~25통산'' as 회차, 9 as 순서, 99 as 순서2 '
		select @WHERESQL09		= @COMMWHERESQL		+ ' 2 and 25 '
		select @GROUPBYSQL09	= @COMMGROUPBYSQL


		exec(
			-- 계약 건별 유지내역 자료 집계용 Table 생성 쿼리 문장
			@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02

			-- 2~6회차 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL01
			+ @COMMFROMSQL
			+ @WHERESQL01
			+ @GROUPBYSQL01

			-- 2~6통산 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL02
			+ @COMMFROMSQL
			+ @WHERESQL02
			+ @GROUPBYSQL02

			-- 7~13회차 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL03
			+ @COMMFROMSQL
			+ @WHERESQL03
			+ @GROUPBYSQL03

			-- 2~13통산 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL04
			+ @COMMFROMSQL
			+ @WHERESQL04
			+ @GROUPBYSQL04

			-- 14~18회차 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL05
			+ @COMMFROMSQL
			+ @WHERESQL05
			+ @GROUPBYSQL05

			-- 2~18통산 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL06
			+ @COMMFROMSQL
			+ @WHERESQL06
			+ @GROUPBYSQL06

			-- 19~25회차 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL07
			+ @COMMFROMSQL
			+ @WHERESQL07
			+ @GROUPBYSQL07

			-- 14~25통산 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL08
			+ @COMMFROMSQL
			+ @WHERESQL08
			+ @GROUPBYSQL08

			-- 2~25통산 집계용 실행 쿼리
			+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
			+ @COMMSELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @COMMSELECTSQL02
			+ @SELSQL09
			+ @COMMFROMSQL
			+ @WHERESQL09
			+ @GROUPBYSQL09

			-- 계약 건별 유지내역 자료 유지율 UPDATE 실행 쿼리
			+ ' ' + @UPDATESQL01 + @SUBUPDATESQL + @UPDATESQL02

			+ ' ' + 'select	* '
			+ ' ' + 'from	#계약마스터_건별유지내역_자료 '
			+ ' ' + 'order by 순서, 순서2 '
		)
	end
END

