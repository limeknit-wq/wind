-- =============================================
-- Author:		오종민
-- Create date: 2017.08.09
-- Description:	수수료지급_지사상세 예외처리항목 조회, 저장 및 수정, 삭제

-- select * from Pay_예외처리_지급 where 업적년월 = '201705' order by 등록일자 desc
-- exec P_수수료지급_지사상세_수당항목 's', '201709','161234'
-- exec P_수수료지급_지사상세_수당항목 's2', '201705'
-- exec P_수수료지급_지사상세_수당항목  'i','201708','130819',42,50000,'수기',NULL,'ADMIN'
-- exec P_수수료지급_지사상세_수당항목 'i',N'201710',N'151021',91,-10000,N'수기',NULL,N'ADMIN',NULL
-- exec P_수수료지급_지사상세_수당항목 'i',N'201710',N'130449',88,-43544,N'수기',NULL,N'ADMIN',NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사상세_수당항목](
	@구분			varchar(2)		= ''
	, @업적년월		varchar(8)		= ''
	, @사원코드		varchar(10)		= ''
	, @항목코드		int				= 0
	, @금액			numeric(18, 0)	= 0
	, @등록구분		varchar(10)		= ''
	, @비고			varchar(500)	= ''
	, @등록사원코드	varchar(10)		= ''
	, @일련번호     bigint			= 0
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

		,@지사장사원코드   varchar(20)
		,@지사장경비		numeric(18,0)
		,@지사경비합계		numeric(18,0)
		,@수당항목명		varchar(100)
		,@수당항목코드		varchar(2)


	if @구분 = 's2'
	begin
		select	항목코드
				,항목구분
				, case 항목구분		when 'A' then '유사수당'
									when 'B' then '세전'
									else '세후' end
				  + ' / ' + 수당항목명 as 수당항목명
				, 수당항목명 as 수당항목명1
		from	Pay_예외처리_지급_마스터
		where	업적년월 = @업적년월
		and		수당항목명 IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
		--order by 항목구분, 항목코드
		union all
		select	항목코드
				,항목구분
				, case 항목구분		when 'A' then '유사수당'
									when 'B' then '세전'
									else '세후' end
				  + ' / ' + 수당항목명 as 수당항목명
				, 수당항목명 as 수당항목명1
		from	Pay_예외처리_지급_마스터
		where	업적년월 = @업적년월
		and		수당항목명 NOT IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
		--order by 항목구분, 항목코드
	end

	if @구분 = 's3'
	begin
		select	항목코드
				,항목구분
				, case 항목구분		when 'A' then '유사수당'
									when 'B' then '세전'
									else '세후' end
				  + ' / ' + 수당항목명 as 수당항목명
				, 수당항목명 as 수당항목명1
		from	Pay_예외처리_지급_마스터
		where	업적년월 = @업적년월
		and		항목구분 IN ('B','C')
		and		수당항목명 IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
		order by 항목구분, 항목코드
	end

	if @구분 = 's'
	begin
		select	a.일련번호,a.업적년월, a.사원코드, c.사원명, a.항목코드, b.항목구분, b.수당항목명, a.금액, a.등록구분, a.비고
		from	Pay_예외처리_지급 as a (nolock)
				inner join Pay_예외처리_지급_마스터 as b (nolock) on a.항목코드 = b.항목코드
				left outer join 사원마스터V as c (nolock) on a.사원코드 = c.사원코드
		where	a.업적년월 = @업적년월
		and		a.사원코드 = @사원코드
		and		수당항목명  IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
		order by a.등록일자 desc
	end

	if @구분 = 'sj'
	begin
		select	a.일련번호,a.업적년월, a.사원코드, c.사원명, a.항목코드, b.항목구분, b.수당항목명, a.금액, a.등록구분, a.비고
		from	Pay_예외처리_지급 as a (nolock)
				inner join Pay_예외처리_지급_마스터 as b (nolock) on a.항목코드 = b.항목코드
				left outer join 사원마스터V as c (nolock) on a.사원코드 = c.사원코드
		where	a.업적년월 = @업적년월
		and		a.사원코드 = @사원코드
		and		수당항목명 NOT IN ('지급수수료','기타세전수수료','기타세후수수료','세후경비(경리)')
		order by a.등록일자 desc
	end

	-- 1. 사원정보 설정 ---------------------------------------------------
	select  @n본부코드 = b.본부
			,@n본부명 = b.본부명
			,@n지사코드 = b.지사
			,@n지사명 = b.지사명
	from    사원마스터v a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
	where   a.사원코드 = @사원코드

	if @구분 = 'i'
	begin

		-- 2. 마감여부 체크 ---------------------------------------------------------
		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     지사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 지사마감이 완료되어 저장할 수 없습니다. 본사에 마감취소를 요청하세요 (771-5050)'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     본사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 본사마감이 완료되어 저장할 수 없습니다.'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
		select	'X'
		from	수수료마감 a (nolock)
		where	업적월 = left(@업적년월,6)
		and		(점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
		and		송금마감	= 'Y'
		)
		begin
			select @nMsg = '송금마감이 완료되어 저장할 수 없습니다.'
			raiserror(@nMsg, 16, 1, '', '', '')
			return
		end

		--#############################################
		-- 지사장 경비 보다 지사 사원 세후기타지급공제(경비) 금액이 더 큰경우 저장안함

		select @수당항목명 = 수당항목명		--@수당항목명 = 수당항목명
		from Pay_예외처리_지급_마스터V
		where 항목코드 = @항목코드
		and 항목구분 = 'C'

		IF ( @수당항목명 <> '기타세후수수료')
		BEGIN
			select	@지사장사원코드 = a.사원코드
			from	사원마스터V a (nolock)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			where	a.직책코드 = 'C00'
			and		isnull(a.수수료지사장여부,'F') = 'T'
			and		b.본부	= @n본부코드
			and		b.지사	= @n지사코드


			select @지사장경비 = SUM(ISNULL(금액,0))
			from Pay_예외처리_지급V
			where 업적년월 = @업적년월
			and 사원코드 = @지사장사원코드
			and 항목구분 = 'C'			--수당항목명 = '세후경비(경리)'
			and 수당항목명 <> '기타세후수수료'

			select @지사경비합계 =  SUM(ISNULL(세후경비_경리,0)) + @금액
			from	수수료지급_지사상세 as a (nolock)
				inner join 사원마스터_시점별V as d (nolock) 
				on a.사원코드 = d.사원코드 and @업적년월 between d.시작년월 and d.종료년월

				inner join 사원마스터v as b (nolock)
				on a.사원코드 = b.사원코드
				and (b.직책코드 <> 'C00' or (b.직책코드='C00' and isnull(b.수수료지사장여부,'F') IN ('F','') ) )

				inner join F_ORG_TopDown(@n지사코드) as org
				on b.직상점포코드 = org.점포코드
			where   a.업적년월 = @업적년월
			and		a.사원코드 <> @사원코드 

			--print @지사장경비
			--print @지사경비합계

			if ( @지사장경비 > 0 )
			begin
				if(	@지사장경비 < @지사경비합계 )
				begin
					raiserror('세후기타지급/공제(경리)의 합이 지사 세후경비(경리) 금액을 초과하였습니다.', 16, 1, '', '', '')
					return
				end
			end

			if ( @지사장경비 < 0 )
			begin
				if(	@지사장경비 > @지사경비합계 )
				begin
					raiserror('세후기타지급/공제(경리)의 합이 지사 세후경비(경리) 금액을 초과하였습니다.', 16, 1, '', '', '')
					return
				end
			end
			
		END
    
		-- 3. update ----------------------------------------------------------------
		update	a
		set		금액			= @금액
		,		등록구분		= @등록구분		--수기
		,		비고			= @비고
		,		항목코드		= @항목코드
		,		수정사원코드	= @등록사원코드
		,		수정일자		= getdate()
		from	Pay_예외처리_지급 as a
		where	일련번호		= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into Pay_예외처리_지급(업적년월, 사원코드, 항목코드, 금액, 등록구분, 비고, 등록사원코드, 수정사원코드)
			values (@업적년월, @사원코드, @항목코드, @금액, @등록구분, @비고, @등록사원코드, @등록사원코드)
		end		
	end

	if @구분 = 'd'
	begin
		-- 2. 마감여부 체크 ---------------------------------------------------------
		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     지사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 지사마감이 완료되어 저장할 수 없습니다. 본사에 마감취소를 요청하세요 (771-5050)'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     본사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 본사마감이 완료되어 삭제할 수 없습니다.'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
		select	'X'
		from	수수료마감 a (nolock)
		where	업적월 = left(@업적년월,6)
		and		(점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
		and		송금마감	= 'Y'
		)
		begin
			select @nMsg = '송금마감이 완료되어 삭제할 수 없습니다.'
			raiserror(@nMsg, 16, 1, '', '', '')
			return
		end

	if @구분 = 'dall'
	begin
		-- 2. 마감여부 체크 ---------------------------------------------------------
		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     지사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 지사마감이 완료되어 저장할 수 없습니다. 본사에 마감취소를 요청하세요 (771-5050)'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
			select  'X'
			from    수수료마감
			where   업적월 = left(@업적년월,6)
			and     (점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
			and     본사마감 = 'Y'
		)
		begin
			set @nMsg = '"'+@n본부명+'"의 본사마감이 완료되어 삭제할 수 없습니다.'
			raiserror(@nMsg,16, 1, '', '', '')
			return
		end

		if exists(
		select	'X'
		from	수수료마감 a (nolock)
		where	업적월 = left(@업적년월,6)
		and		(점포코드	= @n본부코드 or		점포코드	= @n지사코드 )
		and		송금마감	= 'Y'
		)
		begin
			select @nMsg = '송금마감이 완료되어 삭제할 수 없습니다.'
			raiserror(@nMsg, 16, 1, '', '', '')
			return
		end

		delete	a
		from	Pay_예외처리_지급 as a
		where	일련번호		= @일련번호
		--and		ISNULL(등록구분,'')		= @등록구분
	end

		delete	a
		from	Pay_예외처리_지급 as a
		where	업적년월		= @업적년월
		and		사원코드		= @사원코드
		--and		ISNULL(등록구분,'')		= @등록구분
	end
END
