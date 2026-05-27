-- =============================================
-- Author:		오종민
-- Create date: 2016.08.01
-- Description:	신계약 접수 실적 - 기간별 통계
 
-- select * from 점포마스터 where 점포명 like '%강남%'
-- exec P_ReceiveContractPeriodPerMonth_신계약실적기간별_조회 '0000000001', '20170701', '20170728', '', '접수'
-- exec P_ReceiveContractPeriodPerMonth_신계약실적기간별_조회 '0000000210','20151201','20151231','','접수'
-- =============================================
CREATE PROCEDURE [dbo].[P_ReceiveContractPeriodPerMonth_신계약실적기간별_조회](
	@점포코드		varchar(10)	= ''
	, @조회시작일자	varchar(8)	= ''
	, @조회종료일자	varchar(8)	= ''
	, @보험사코드	varchar(10)	= ''
	, @접수상태		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n레벨				varchar(100)
		, @n보험사코드		varchar(10)
		, @n보험사명		varchar(50)

		, @CREATEBEGINSQL	varchar(max)	= ''
		, @SUBCREATESQL01	varchar(max)	= ''
		, @SUBCREATESQL02	varchar(max)	= ''
		, @CREATEENDSQL		varchar(max)	= ''

		, @INSERTBEGINSQL	varchar(max)	= ''
		, @SUBINSERTSQL01	varchar(max)	= ''
		, @SUBINSERTSQL02	varchar(max)	= ''
		, @INSERTENDSQL		varchar(max)	= ''

		, @SELECTBEGINSQL	varchar(max)	= ''
		, @SUBSELECTSQL01	varchar(max)	= ''
		, @SUBSELECTSQL02	varchar(max)	= ''
		, @SUBSELECTSQL03	varchar(max)	= ''
		, @SELECTENDSQL		varchar(max)	= ''
		, @GROUPBYSQL		varchar(max)	= ''

		, @UPDATEBEGINSQL	varchar(max)	= ''
		, @UPDATESQL01		varchar(max)	= ''
		, @UPDATESQL02		varchar(max)	= ''
		, @UPDATESQL03		varchar(max)	= ''
		, @UPDATEENDSQL		varchar(max)	= ''

	select @보험사코드	= isnull(@보험사코드, '')
	select @접수상태	= isnull(@접수상태, '')

	-- 레벨 -> 본부 : 2, 지사 : 4, 지점 : 5, 팀 : 6
	select	@n레벨 = 점포레벨		--'0' -- 
	from	점포마스터
	where	점포코드 = @점포코드


	create table #계약_장기신계약업로드(
		업적년월		varchar(6)
		, 본부코드		varchar(10)
		, 지사코드		varchar(10)
		, 지점코드		varchar(10)
		, 팀코드		varchar(10)

		, 본부명		varchar(50)
		, 지사명		varchar(50)
		, 지점명		varchar(50)
		, 팀명			varchar(50)

		, 보험사코드	varchar(10)
		, 보험사명		varchar(50)
		, 월납P			numeric(18, 0)
		, 월납환산P		numeric(18, 0)
	)


	-- 계약업로드 기본 자료 집계
	insert into #계약_장기신계약업로드(업적년월, 본부코드, 지사코드, 지점코드, 팀코드
				, 본부명, 지사명, 지점명, 팀명
				, 보험사코드, 보험사명, 월납P, 월납환산P)
	select	left(a.계약일자, 6) as 업적년월, a.본부 as 본부코드, a.지사 as 지사코드, a.지점 as 지점코드, a.팀 as 팀코드
			, a.본부명, a.지사명, a.지점명, a.팀명
			, 보험사코드, 보험사명

			, CASE	WHEN 납입방법 = '월납'
					THEN
						CASE	WHEN @접수상태 = '정산'
								THEN	
									isnull(정산_월납P, 0)
								ELSE
									isnull(월납P, 0)
								END
					ELSE
						0
					END											as 월납P
			
			, CASE	WHEN 납입방법 = '월납'
					THEN
						CASE	WHEN @접수상태 = '정산'
								THEN
									isnull(정산_월납P, 0)
								ELSE
									isnull(월납P, 0)
								END
					ELSE
						CASE	WHEN @접수상태 = '정산'
								THEN
									isnull(정산_월납환산P, 0)
								ELSE
									isnull(월납환산P, 0)
								END
					END											as 월납환산P

	from	계약_장기신계약업로드_시점별조직V as a

			inner join F_ORG_TopDown(@점포코드) as b
			on a.직상점포코드 = b.점포코드
	where	계약일자 between @조회시작일자 and @조회종료일자
	and		접수상태 like @접수상태 + '%'
	and		CASE @보험사코드 WHEN '' THEN LEFT(a.보험사코드, 3)
							 WHEN 'ISR000' THEN LEFT(a.보험사코드, 3)
							 WHEN 'ISR100' THEN LEFT(a.보험사코드, 4)
							 WHEN 'ISR200' THEN LEFT(a.보험사코드, 4)
							 ELSE a.보험사코드
							 END
			=
			CASE @보험사코드 WHEN '' THEN 'ISR'
							 WHEN 'ISR000' THEN LEFT(@보험사코드, 3)
							 WHEN 'ISR100' THEN LEFT(@보험사코드, 4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드, 4)
							 ELSE @보험사코드
							 END
	/*
	select	left(a.계약일자, 6) as 업적년월, b.본부 as 본부코드, b.지사 as 지사코드, b.지점 as 지점코드, b.팀 as 팀코드
			, b.본부명, b.지사명, b.지점명, b.팀명
			, 보험사코드, isnull(s1.NM_CODE, '') as 보험사명

			, CASE	WHEN 납입방법 = '월납'
					THEN
						CASE	WHEN @접수상태 = '정산'
								THEN	
									isnull(정산_월납P, 0)
								ELSE
									isnull(월납P, 0)
								END
					ELSE
						0
					END											as 월납P
			
			, CASE	WHEN 납입방법 = '월납'
					THEN
						CASE	WHEN @접수상태 = '정산'
								THEN
									isnull(정산_월납P, 0)
								ELSE
									isnull(월납P, 0)
								END
					ELSE
						CASE	WHEN @접수상태 = '정산'
								THEN
									isnull(정산_월납환산P, 0)
								ELSE
									isnull(월납환산P, 0)
								END
					END											as 월납환산P

	from	계약_장기신계약업로드 as a

			inner join 사원마스터v as b
			on a.모집인사원코드 = b.사원코드

			inner join F_ORG_TopDown(@점포코드) as c
			on b.직상점포코드 = c.점포코드

			left outer join SY_HRCODE as s1
			on s1.CL_CODE = 'IS01'
			and s1.CD_CODE = a.보험사코드
	where	계약일자 between @조회시작일자 and @조회종료일자
	and		접수상태 like @접수상태 + '%'
	and		CASE @보험사코드 WHEN '' THEN LEFT(a.보험사코드, 3)
							 WHEN 'ISR000' THEN LEFT(a.보험사코드, 3)
							 WHEN 'ISR100' THEN LEFT(a.보험사코드, 4)
							 WHEN 'ISR200' THEN LEFT(a.보험사코드, 4)
							 ELSE a.보험사코드
							 END
			=
			CASE @보험사코드 WHEN '' THEN 'ISR'
							 WHEN 'ISR000' THEN LEFT(@보험사코드, 3)
							 WHEN 'ISR100' THEN LEFT(@보험사코드, 4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드, 4)
							 ELSE @보험사코드
							 END
	*/
	/*
	and		CASE @접수상태 WHEN '접수' THEN a.원보험료
						   WHEN '정산' THEN a.정산_보험료
						   ELSE a.원보험료
						   END
			<>
			CASE @접수상태 WHEN '접수' THEN 0
						   WHEN '정산' THEN 0
						   ELSE 0
						   END
	*/


	-- 현재 사용되는 보험사코드 Cursor 생성
	declare 보험사코드 CURSOR FOR

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE not in ('*','ISR000','CAR')
		--and YN_USE = 'T'
		and STR_RELATION3 = 'T'
		order by NO_SORT 

		/*union all

		select CD_CODE as 보험사코드, NM_CODE as 보험사명
		from SY_HRCODE
		where CL_CODE = 'IS01'
		and CD_CODE in ('ISR100', 'ISR200') 
		*/

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @n보험사코드, @n보험사명

	-- Cursor로 집계된 보험사 만큼 Loop 하여 보험사별 집계용 쿼리를 변수에 할당
	while @@fetch_status <> -1
	begin
		-- 계약업로드 자료 집계용 Table 생성에 사용될 쿼리 문장
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_건수		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_월납P		numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_월납환산P	numeric(18, 0)	default 0.0'
		select @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @n보험사명 + '_점유율		numeric(18, 1)	default 0.0'

		-- 계약 업로드 자료 집계 Insert에 사용될 쿼리 문장
		select @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @n보험사명 + '_건수, ' + @n보험사명 + '_월납P, ' + @n보험사명 + '_월납환산P'


		-- 계약 업로드 자료 집계 Insert -> Select에 사용될 쿼리 문장
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
			select @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', sum(case when left(보험사코드, 4) = ''' + left(@n보험사코드, 4) + ''' then 월납환산P else 0 end) as ' + @n보험사명 + '_월납환산P'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
				select @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납환산P else 0 end) as ' + @n보험사명 + '_월납환산P'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 1 else 0 end) as ' + @n보험사명 + '_건수'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납P else 0 end) as ' + @n보험사명 + '_월납P'
				select @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', sum(case when 보험사코드 = ''' + @n보험사코드 + ''' then 월납환산P else 0 end) as ' + @n보험사명 + '_월납환산P'
			end -- end of else
		end -- end of else

		-- update 문장에 사용되어질 쿼리
		if @n보험사코드 in ('ISR100', 'ISR200') -- 생보전체, 손보전체
		begin
			select @UPDATESQL03 = @UPDATESQL03 + ', ' + @n보험사명 + '_점유율 = round(case when isnull(' + @n보험사명 + '_월납P, 0) = 0 then 0 else isnull(' + @n보험사명 + '_월납P, 0) / isnull(전체_월납P, 0) * 100 end, 1)'
		end -- end of if @n보험사코드 in ('ISR100', 'ISR200')
		else -- 생보 및 손보
		begin
			if left(@n보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			begin
				select @UPDATESQL01 = @UPDATESQL01 + ', ' + @n보험사명 + '_점유율 = round(case when isnull(' + @n보험사명 + '_월납P, 0) = 0 then 0 else isnull(' + @n보험사명 + '_월납P, 0) / isnull(전체_월납P, 0) * 100 end, 1)'
			end -- end of if left(@n보험사코드, 4) = 'ISR1'
			else -- 보험사가 손보인 경우
			begin
				select @UPDATESQL02 = @UPDATESQL02 + ', ' + @n보험사명 + '_점유율 = round(case when isnull(' + @n보험사명 + '_월납P, 0) = 0 then 0 else isnull(' + @n보험사명 + '_월납P, 0) / isnull(전체_월납P, 0) * 100 end, 1)'
			end -- end of else
		end -- end of else

		FETCH 보험사코드 INTO @n보험사코드, @n보험사명
	end -- end of while @@fetch_status <> -1

	CLOSE 보험사코드;
	deallocate 보험사코드;


	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 1)
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ 'create table #계약_장기신계약업로드_자료('
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ ' 업적년월			varchar(6)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 본부코드			varchar(10)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 지사코드			varchar(10)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 지점코드			varchar(10)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 팀코드			varchar(10)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 본부명			varchar(50)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 지사명			varchar(50)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 지점명			varchar(50)'
	select @CREATEBEGINSQL	= @CREATEBEGINSQL	+ '	, 팀명				varchar(50)'

	-- 계약업로드 자료 집계용 Table 생성 쿼리 문장(Part 2)
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_건수			int'
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_월납P		numeric(18, 0)'
	select @CREATEENDSQL	= @CREATEENDSQL		+ '	, 전체_월납환산P	numeric(18, 0)'
	select @CREATEENDSQL	= @CREATEENDSQL		+ ')'


	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 1)
	select @INSERTBEGINSQL	= @INSERTBEGINSQL	+ 'insert into #계약_장기신계약업로드_자료(업적년월, 본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명'

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 2)
	select @INSERTENDSQL	= @INSERTENDSQL		+ ', 전체_건수, 전체_월납P, 전체_월납환산P'
	select @INSERTENDSQL	= @INSERTENDSQL		+ ')'


 
	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 3)
	if @n레벨 = '0'	-- 전체로 조회했을 때..
	begin
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ ' select	업적년월, '''' as 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ '			, ''회사전체'' as 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '

		select @GROUPBYSQL		= @GROUPBYSQL		+ ' group by 업적년월'
	end

	if @n레벨 = '2' -- 본부 레벨로 검색 시
	begin
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ ' select	업적년월, 본부코드, '''' as 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ '			, 본부명, '''' as 지사명, '''' as 지점명, '''' as 팀명 '

		select @GROUPBYSQL		= @GROUPBYSQL		+ ' group by 업적년월, 본부코드, 본부명'
	end

	if @n레벨 = '4' -- 지사 레벨로 검색 시
	begin
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ ' select	업적년월, 본부코드, 지사코드, '''' as 지점코드, '''' as 팀코드 '
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ '			, 본부명, 지사명, '''' as 지점명, '''' as 팀명 '

		select @GROUPBYSQL		= @GROUPBYSQL		+ ' group by 업적년월, 본부코드, 본부명, 지사코드, 지사명'
	end

	if @n레벨 = '5' -- 지점 레벨로 검색 시
	begin
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ ' select	업적년월, 본부코드, 지사코드, 지점코드, '''' as 팀코드 '
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ '			, 본부명, 지사명, 지점명, '''' as 팀명 '

		select @GROUPBYSQL		= @GROUPBYSQL		+ ' group by 업적년월, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명'
	end

	if @n레벨 = '6' -- 팀 레벨로 검색 시
	begin
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ ' select	업적년월, 본부코드, 지사코드, 지점코드, 팀코드 '
		select @SELECTBEGINSQL	= @SELECTBEGINSQL	+ '			, 본부명, 지사명, 지점명, 팀명 '

		select @GROUPBYSQL		= @GROUPBYSQL		+ ' group by 업적년월, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명'
	end
 

	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장(Part 4)
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, count(보험사코드) as 전체_건수 '
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, isnull(sum(월납P), 0) as 전체_월납P '
	select @SELECTENDSQL	= @SELECTENDSQL		+ '			, isnull(sum(월납환산P), 0) as 전체_월납환산P '
	select @SELECTENDSQL	= @SELECTENDSQL		+ ' from	#계약_장기신계약업로드 '

	-- 계약 업로드 자료 점유율 Update
	select @UPDATEBEGINSQL	= @UPDATEBEGINSQL	+ ' update	a '
	select @UPDATEBEGINSQL	= @UPDATEBEGINSQL	+ ' set		본부코드 = 본부코드 '

	select @UPDATEENDSQL	= @UPDATEENDSQL		+ ' from	#계약_장기신계약업로드_자료 a'

	--print @CREATEBEGINSQL;
	--print @SUBCREATESQL01;
	--print @CREATEENDSQL;
	--print @INSERTBEGINSQL;
	--print @SUBINSERTSQL01
	--print @INSERTENDSQL;
	--print @SELECTBEGINSQL;
	--print @SUBSELECTSQL03;
	--print @SUBSELECTSQL01;
	--print @SUBSELECTSQL02;
	--
	--print @SELECTENDSQL;
	--print @GROUPBYSQL;
	--print @UPDATEBEGINSQL;
	--print @UPDATESQL01;
	--print @UPDATESQL02;
	--print @UPDATESQL03;
	--print @UPDATEENDSQL;

	exec(
		@CREATEBEGINSQL + @SUBCREATESQL01 + @CREATEENDSQL										-- 계약 업로드 자료 집계용 Table 생성 쿼리 문장

		+ ' ' + @INSERTBEGINSQL + @SUBINSERTSQL01 + @INSERTENDSQL
		+ @SELECTBEGINSQL + @SUBSELECTSQL03 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SELECTENDSQL	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
		+ @GROUPBYSQL

		+ ' ' + @UPDATEBEGINSQL + @UPDATESQL01 + @UPDATESQL02 + @UPDATESQL03 + @UPDATEENDSQL	-- 계약 업로드 자료 집계 Update 쿼리 문장

		+ ' ' + 'select * from #계약_장기신계약업로드_자료 order by 업적년월'
	)
END
