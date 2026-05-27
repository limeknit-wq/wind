-- =============================================
-- Author:		오종민
-- Create date: 2017.08.09
-- Description:	수수료지급_지사상세 예외처리항목 조회, 저장 및 수정, 삭제

-- select * from Pay_예외처리_지급 where 업적년월 = '201705' order by 등록일자 desc
-- exec P_수수료지급_지사상세_수당항목 's', '201708', ''
-- exec P_수수료지급_지사상세_수당항목 's2', '201705'
-- exec P_수수료지급_지사상세_수당항목  'i','201708','130819',42,50000,'수기',NULL,'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사상세_수당항목_엑셀](
	@구분					varchar(2)		= ''
	, @업적년월				varchar(8)		= ''
	, @사원코드				varchar(10)		= ''
	, @지급수수료			numeric(18, 0)	= 0
	, @세전기타지급공제		numeric(18, 0)	= 0
	, @세후기타지급공제		numeric(18, 0)	= 0
	, @비고					varchar(2000)   = ''
	, @등록사원코드			varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--Raiserror('현재 작업중입니다. 완료되면 이 메시지가 뜨지 않고 정상조회 됩니다.',16, 1, '', '', '')
	--return;

	declare
        @nMsg        varchar(100)
        ,@n본부코드  varchar(10)
        ,@n본부명    varchar(100)
        ,@n지사코드  varchar(10)
        ,@n지사명    varchar(100)
        ,@n사원명    varchar(50)
		,@지급항목코드   varchar(10)
		,@세전항목코드   varchar(10)
		,@세후항목코드   varchar(10)

		,@지사장사원코드   varchar(20)
		,@지사장경비		numeric(18,0)
		,@지사경비합계		numeric(18,0)
		,@수당항목명		varchar(100)

	IF isnull(@지급수수료,0)	   = 0 SET @지급수수료			= 0	ELSE  SET @지급수수료	= CONVERT(float,@지급수수료)
	IF isnull(@세전기타지급공제,0) = 0 SET @세전기타지급공제	= 0	ELSE  SET @세전기타지급공제	= CONVERT(float,@세전기타지급공제)
	IF isnull(@세후기타지급공제,0) = 0 SET @세후기타지급공제	= 0	ELSE  SET @세후기타지급공제	= CONVERT(float,@세후기타지급공제)


	if @구분 = 'i'
	begin
		-- 1. 사원정보 설정 ---------------------------------------------------
		select  @n본부코드 = b.본부
				,@n본부명 = b.본부명
				,@n지사코드 = b.지사
				,@n지사명 = b.지사명
		from    사원마스터v a (nolock)
			inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		where   a.사원코드 = @사원코드

		-- 2. 마감여부 체크 ---------------------------------------------------------
		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     ( 점포코드 = @n본부코드 or 점포코드 = @n지사코드 )
			and     본사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 본사마감이 완료되어 저장할 수 없습니다.'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		select 업적년월, 항목코드, 항목구분, 수당항목명
		into #예외지급마스터
		from Pay_예외처리_지급_마스터
		where 업적년월 = @업적년월

		select  @지급항목코드 = 항목코드
		from	#예외지급마스터
		where	수당항목명 = '지급수수료'

		select  @세전항목코드 = 항목코드
		from	#예외지급마스터
		where	수당항목명 = '기타세전수수료'

		select  @세후항목코드 = 항목코드
		from	#예외지급마스터
		where	수당항목명 = '기타세후수수료'
    
		-- 3. update ----------------------------------------------------------------
		IF ( ISNULL(@지급수수료,0) <> 0 )
		BEGIN
			update	a
			set		금액			= @지급수수료
			,		등록구분		= '수기'		--수기
			,		비고			= @비고 
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	Pay_예외처리_지급 as a
				inner join #예외지급마스터 as b on a.항목코드 = b.항목코드 and b.수당항목명 = '지급수수료'
			where	a.업적년월		= @업적년월
			and		a.사원코드		= @사원코드
			--and	    a.비고			= @비고

			if @@ROWCOUNT = 0
			begin
				insert into Pay_예외처리_지급(업적년월, 사원코드, 항목코드, 금액, 등록구분, 비고, 등록사원코드, 수정사원코드)
				values (@업적년월, @사원코드, @지급항목코드, @지급수수료, '수기', @비고, @등록사원코드, @등록사원코드)
			end		
		END

		IF ( ISNULL(@지급수수료,0) = 0 )
		BEGIN
			delete a
			from Pay_예외처리_지급 as a
			where 업적년월		= @업적년월
			and	  사원코드		= @사원코드
			and   항목코드		= @지급항목코드
			--and	  비고			= @비고
		END

		IF ( ISNULL(@세전기타지급공제,0) <> 0 )
		BEGIN
			update	a
			set		금액			= @세전기타지급공제
			,		등록구분		= '수기'		--수기
			,		비고			= @비고 
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	Pay_예외처리_지급 as a
				inner join #예외지급마스터 as b on a.항목코드 = b.항목코드 and b.수당항목명 = '기타세전수수료'
			where	a.업적년월		= @업적년월
			and		a.사원코드		= @사원코드
			--and	    a.비고			= @비고

			if @@ROWCOUNT = 0
			begin
				insert into Pay_예외처리_지급(업적년월, 사원코드, 항목코드, 금액, 등록구분, 비고, 등록사원코드, 수정사원코드)
				values (@업적년월, @사원코드, @세전항목코드, @세전기타지급공제, '수기', @비고, @등록사원코드, @등록사원코드)
			end		
		END

		IF ( ISNULL(@세전기타지급공제,0) = 0 )
		BEGIN
			delete a
			from Pay_예외처리_지급 as a
			where 업적년월		= @업적년월
			and	  사원코드		= @사원코드
			and   항목코드		= @세전항목코드
			--and	  비고			= @비고
		END

		IF ( ISNULL(@세후기타지급공제,0) <> 0 )
		BEGIN
			update	a
			set		금액			= @세후기타지급공제
			,		등록구분		= '수기'		--수기
			,		비고			= @비고 
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	Pay_예외처리_지급 as a
				inner join #예외지급마스터 as b on a.항목코드 = b.항목코드 and b.수당항목명 = '기타세후수수료'
			where	a.업적년월		= @업적년월
			and		a.사원코드		= @사원코드
			--and	    a.비고			= @비고

			if @@ROWCOUNT = 0
			begin
				insert into Pay_예외처리_지급(업적년월, 사원코드, 항목코드, 금액, 등록구분, 비고, 등록사원코드, 수정사원코드)
				values (@업적년월, @사원코드, @세후항목코드, @세후기타지급공제, '수기', @비고, @등록사원코드, @등록사원코드)
			end		
		END

		IF ( ISNULL(@세후기타지급공제,0) = 0 )
		BEGIN
			delete a
			from Pay_예외처리_지급 as a
			where 업적년월		= @업적년월
			and	  사원코드		= @사원코드
			and   항목코드		= @세후항목코드
			--and	  비고			= @비고
		END
		
	end

END
