-- =============================================
-- Author:		오종민
-- Create date: 2016.04.11
-- Description:	사원_생손보협회등록말소이력 업로드 처리

-- select * from 사원_생손보협회등록말소이력 where 사원코드 in ('999999', '888888')
-- delete from 사원_생손보협회등록말소이력 where 사원코드 in ('999999', '888888')
-- exec P_SawonFPUpload_생손보협회등록말소_처리 'i', '999999', '20160412', '99991231', '20160413', '99991231', '120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_생손보협회등록말소_처리](
	@구분				varchar(2)	= 'i'
	, @사원코드			varchar(10)	= ''
	, @생보등록일자		varchar(10)	= ''
	, @생보말소일자		varchar(10)	= ''
	, @손보등록일자		varchar(10)	= ''
	, @손보말소일자		varchar(10)	= ''
	, @등록사원코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n등록당시점포코드	varchar(10)
		, @n생보등록일자	varchar(8)
		, @n생보말소일자	varchar(8)
		, @n손보등록일자	varchar(8)
		, @n손보말소일자	varchar(8)

	select @n등록당시점포코드 = 점포코드 from 사원마스터V where 사원코드 = @사원코드

	select @n생보등록일자 = replace(replace(@생보등록일자, '-', ''), '.', '')
	select @n생보말소일자 = replace(replace(@생보말소일자, '-', ''), '.', '')
	select @n손보등록일자 = replace(replace(@손보등록일자, '-', ''), '.', '')
	select @n손보말소일자 = replace(replace(@손보말소일자, '-', ''), '.', '')

	select @n생보등록일자 = case when isnull(@n생보등록일자, '') = '' then (select 협회등록일자 from 사원_생손보협회등록말소이력 where 사원코드 = @사원코드 and 협회구분 = 'H01') else @n생보등록일자 end
	select @n손보등록일자 = case when isnull(@n손보등록일자, '') = '' then (select 협회등록일자 from 사원_생손보협회등록말소이력 where 사원코드 = @사원코드 and 협회구분 = 'H02') else @n손보등록일자 end

	create table #생보협회업로드_데이터(
		사원코드		varchar(10)
		, 협회구분		varchar(10)
		, 협회등록일자	varchar(8)
		, 협회말소일자	varchar(8)
	)

	create table #손보협회업로드_데이터(
		사원코드		varchar(10)
		, 협회구분		varchar(10)
		, 협회등록일자	varchar(8)
		, 협회말소일자	varchar(8)
	)

	if @n생보등록일자 <> ''
	begin
		insert	into #생보협회업로드_데이터(사원코드, 협회구분, 협회등록일자, 협회말소일자)
		select	@사원코드, 'H01', @n생보등록일자, @n생보말소일자
	end

	if @n손보등록일자 <> ''
	begin
		insert	into #손보협회업로드_데이터(사원코드, 협회구분, 협회등록일자, 협회말소일자)
		select	@사원코드, 'H02', @n손보등록일자, @n손보말소일자
	end

	if @구분 = 'i'
	begin
		/* 데이터 Update 및 Insert */
		-- 생보
		update	a
		set		등록당시점포코드	= @n등록당시점포코드
				, 작업일자			= convert(varchar(8), getdate(), 112)
				, 작업사원코드		= @등록사원코드	
				, 협회말소일자		= b.협회말소일자
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	사원_생손보협회등록말소이력 a
				inner join #생보협회업로드_데이터 b
				on a.사원코드		= b.사원코드
				and a.협회구분		= b.협회구분
				and a.협회등록일자	= b.협회등록일자

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_생손보협회등록말소이력(사원코드, 협회구분, 작업일자, 작업사원코드, 협회등록일자, 등록당시점포코드, 협회말소일자, 등록사원코드, 수정사원코드)
			select	사원코드, 협회구분, convert(varchar(8), getdate(), 112), @등록사원코드, 협회등록일자, @n등록당시점포코드, 협회말소일자, @등록사원코드, @등록사원코드
			from	#생보협회업로드_데이터

			-- 보수교육 이력 추가..
			INSERT INTO	사원_보수교육이력
								( 사원코드
								, 생손보구분
								, 보수교육시작일자
								, 보수교육종료일자
								, 보수교육이수여부
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
								)
			select			사원코드
			,					'ED0101'
			,					SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, 협회등록일자), 112), 1, 8 )
			,					SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, 협회등록일자), 112), 1, 8 )
			,					'F'
			,					@등록사원코드
			,					GETDATE()
			,					@등록사원코드
			,					GETDATE()
			from				#생보협회업로드_데이터
		end

		-- 말소일자가 존재할 경우 사용인코드(생보)의 해촉일자로 Update
		update	a
		set		해촉일자		= b.협회말소일자
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	사원_사용인코드 as a
				inner join #생보협회업로드_데이터 as b
				on a.사원코드 = b.사원코드
		where	a.보험사코드 like 'ISR1%'

		-- 손보
		update	a
		set		등록당시점포코드	= @n등록당시점포코드
				, 작업일자			= convert(varchar(8), getdate(), 112)
				, 작업사원코드		= @등록사원코드	
				, 협회말소일자		= b.협회말소일자
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	사원_생손보협회등록말소이력 a
				inner join #손보협회업로드_데이터 b
				on a.사원코드		= b.사원코드
				and a.협회구분		= b.협회구분
				and a.협회등록일자	= b.협회등록일자

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_생손보협회등록말소이력(사원코드, 협회구분, 작업일자, 작업사원코드, 협회등록일자, 등록당시점포코드, 협회말소일자, 등록사원코드, 수정사원코드)
			select	사원코드, 협회구분, convert(varchar(8), getdate(), 112), @등록사원코드, 협회등록일자, @n등록당시점포코드, 협회말소일자, @등록사원코드, @등록사원코드
			from	#손보협회업로드_데이터

			-- 보수교육 이력 추가..
			INSERT INTO	사원_보수교육이력
								( 사원코드
								, 생손보구분
								, 보수교육시작일자
								, 보수교육종료일자
								, 보수교육이수여부
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
								)
			select			사원코드
			,					'ED0102'
			,					SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, 협회등록일자), 112), 1, 8 )
			,					SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, 협회등록일자), 112), 1, 8 )
			,					'F'
			,					@등록사원코드
			,					GETDATE()
			,					@등록사원코드
			,					GETDATE()
			from				#손보협회업로드_데이터
		end

		-- 말소일자가 존재할 경우 사용인코드(손보)의 해촉일자로 Update
		update	a
		set		해촉일자		= b.협회말소일자
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	사원_사용인코드 as a
				inner join #손보협회업로드_데이터 as b
				on a.사원코드 = b.사원코드
		where	a.보험사코드 like 'ISR2%'
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		-- 생보
		delete	a
		from	사원_생손보협회등록말소이력 a
				inner join #생보협회업로드_데이터 b
				on a.사원코드		= b.사원코드
				and a.협회구분		= b.협회구분
				and a.협회등록일자	= b.협회등록일자

		-- 손보
		delete	a
		from	사원_생손보협회등록말소이력 a
				inner join #손보협회업로드_데이터 b
				on a.사원코드		= b.사원코드
				and a.협회구분		= b.협회구분
				and a.협회등록일자	= b.협회등록일자
	end -- end of if @구분 = 'd'
END

