-- =============================================
-- Author:		오종민
-- Create date: 2017.07.26
-- Description:	지사별 수수료 마감관리
-- 2017.10.24 지사별 송금마감사항 추가
/*
	exec P_수수료지급_정산마감 N'본사마감',N'201710',N'0000000205',N'ADMIN'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_정산마감](
	@구분			varchar(20)	= ''
	,@업적년월		varchar(8)	= ''
	,@점포코드		varchar(10)	= ''
	,@등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n업적년월 varchar(6)
		,@n점포레벨 varchar(2) = ''

	select @n업적년월 = left(@업적년월, 6)

	select @n점포레벨 = 점포레벨 from 점포마스터 where 점포코드 = @점포코드

	declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''

	select @n본부 = 본부
	 	, @n지사 = isnull(지사,'')
	 	from 점포마스터V (nolock)
	 	where 점포코드 = @점포코드


	if @구분 NOT IN ( '마감리스트','마감리스트환산' )
	begin
		if @점포코드 in ('', '0000000001')
		begin
			raiserror('지사를 선택해주세요.',16, 1, '', '', '')
			return;
		end -- End of if

		if @n점포레벨 <> '4'
		begin
			raiserror('지사를 선택해주세요.',16, 1, '', '', '')
			return;
		end
    end -- End of if

    if @구분 = '마감리스트'
	begin
		select	'0' as CHK -- 그리드 체크박스
				,@n업적년월 as 마감월
				,x.점포코드,x.본부코드,x.본부명,x.지사코드,x.지사명
				,isnull(y.지사마감, 'N') as 지사마감
				,isnull(y.본사마감, 'N') as 본사마감
		from	(
					select	distinct a.본부 as 본부코드,a.본부명,a.지사 as 지사코드,a.지사명,a.점포코드
					from	점포마스터v as a (nolock)
					where	a.본부 <> ''
					and		a.지사 <> ''
					and		isnull(a.지점, '') = ''
					and		isnull(a.팀, '') = ''
					and		a.본부 NOT IN ('0000000004','0000000008')		-- ,'0000000009' SH 제외, '0000000003' 골드라이프파트 ,'0000000007' 전략파트
				) as x
				left outer join 수수료마감 as y (nolock)
				on x.점포코드 = y.점포코드
				and y.업적월 = @n업적년월
		order by  y.지사마감 desc, y.본사마감 desc,y.지사마감수정일자 desc, y.본사마감수정일자 desc,  x.지사명 asc
	end -- end of if

	if @구분 = '마감리스트환산'
	begin
		select	'0' as CHK -- 그리드 체크박스
				,@n업적년월 as 마감월
				,x.점포코드,x.본부코드,x.본부명,x.지사코드,x.지사명
				,isnull(y.지사마감, 'N') as 지사마감
				,isnull(y.본사마감, 'N') as 본사마감
		from	(
					select	distinct a.본부 as 본부코드,a.본부명,a.지사 as 지사코드,a.지사명,a.점포코드
					from	점포마스터v as a (nolock)
					where	a.본부 <> ''
					and		a.지사 <> ''
					and		isnull(a.지점, '') = ''
					and		isnull(a.팀, '') = ''
					and		(a.본부 = '0000000006' and a.지사 = '0000000017' or a.본부 = '0000000008')
				) as x
				left outer join 수수료마감 as y (nolock)
				on x.점포코드 = y.점포코드
				and y.업적월 = @n업적년월
		order by  y.지사마감 desc, y.본사마감 desc,y.지사마감수정일자 desc, y.본사마감수정일자 desc,  x.지사명 asc
	end -- end of if


    -- 1. 마감체크 - 본사마감 여부
	if @구분 = '지사마감취소'
    begin
		-- 송금마감 체크
        if exists (
			select  'X'
			from	수수료마감 (nolock)
			where	업적월		= @n업적년월
			and		점포코드	= @점포코드
			and		ISNULL(송금마감,'N')	= 'Y'
        )
		begin
			Raiserror('송금마감이 완료되어 저장할 수 없습니다.',16, 1, '', '', '')
			return
		end
		-- 본사마감 체크
        if exists (
			select  'X'
			from	수수료마감 (nolock)
			where	업적월		= @n업적년월
			and		점포코드	= @점포코드
			and		ISNULL(본사마감,'N')	= 'Y'
        )
		begin
			Raiserror('본사마감이 완료되어 저장할 수 없습니다.',16, 1, '', '', '')
			return
		end

	end

	if @구분 = '본사마감취소'
    begin
		-- 송금마감 체크
        if exists (
			select  'X'
			from	수수료마감 (nolock)
			where	업적월		= @n업적년월
			and		점포코드	= @점포코드
			and		ISNULL(송금마감,'N')	= 'Y'
        )
		begin
			Raiserror('송금마감이 완료되어 저장할 수 없습니다.',16, 1, '', '', '')
			return
		end
	end

    if @구분 in ('본사마감', '지사마감')
    begin
		-- 송금마감 체크
        if exists (
			select  'X'
			from	수수료마감 (nolock)
			where	업적월		= @n업적년월
			and		점포코드	= @점포코드
			and		ISNULL(송금마감,'N')	= 'Y'
        )
		begin
			Raiserror('송금마감이 완료되어 저장할 수 없습니다.',16, 1, '', '', '')
			return
		end

        
    end
    
    -- 2. 마감체크 - 지사마감 여부
    if @구분 = '본사마감'
    begin
        if exists (
				select	@n업적년월 as 마감월
						,x.본부코드,x.지사코드
						,isnull(y.지사마감, 'N') as 지사마감
						,isnull(y.본사마감, 'N') as 본사마감
				from	(
							select	distinct a.본부 as 본부코드,a.본부명,a.지사 as 지사코드,a.지사명,a.점포코드
							from	점포마스터v as a (nolock)
							where	a.본부 <> ''
							and		a.지사 <> ''
							and		isnull(a.지점, '') = ''
							and		isnull(a.팀, '') = ''
						) as x
						left outer join 수수료마감 as y (nolock)
						on x.점포코드 = y.점포코드
				where	y.업적월	= @n업적년월
				and		y.점포코드	= @점포코드
				and		isnull(y.지사마감,'N')	= 'N'
        )
		begin
			Raiserror('지사마감 후 본사마감을 진행할 수 있습니다.',16, 1, '', '', '')
			return
		end
    end


	if @구분 = '지사마감' -- 지사마감
	begin
		-- 마감등록
		update	a
		set		지사마감			= 'Y'
				, 지사마감수정자	= @등록사원코드
				, 지사마감수정일자	= getDate()
		from	수수료마감 as a
		where	업적월				= @n업적년월
		and		점포코드			= @점포코드

		if @@ROWCOUNT = 0
        begin
			insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,지사마감,지사마감수정자,지사마감수정일자,등록자,시스템일자)
			values (@n업적년월,'','','','',@점포코드,'Y',@등록사원코드,getdate(),@등록사원코드,getdate())
	    end
	end --end of if

    if @구분 = '지사마감취소' -- 지사마감취소
	begin
		update	a
		set		지사마감			= 'N'
				, 지사마감수정자	= @등록사원코드
				, 지사마감수정일자	= GETDATE()
		from	수수료마감 as a
		where	업적월				= @n업적년월
		and		점포코드			= @점포코드

		if @@ROWCOUNT = 0
        begin
			insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,지사마감,지사마감수정자,지사마감수정일자,등록자,시스템일자)
			values (@n업적년월,'','','','',@점포코드,'N',@등록사원코드,getdate(),@등록사원코드,getdate())
        end
	end -- end of if


	if @구분 = '본사마감' -- 본사마감저장
	begin
	    -- 이미 본사마감됨
		if exists (
			select	'X'
			from	수수료마감
			where	업적월		= @n업적년월
			and		점포코드	= @점포코드
			and		isnull(본사마감,'N')	= 'Y')
		begin
			return;
		end;

		update	a
		set		본사마감 = 'Y'
				, 본사마감수정자	= @등록사원코드
				, 본사마감수정일자	= getDate()
		from	수수료마감 as a
		where	업적월				= @n업적년월
		and		점포코드			= @점포코드

		if @@ROWCOUNT = 0
        begin
			insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,지사마감,본사마감,지사마감수정자,지사마감수정일자,본사마감수정자,본사마감수정일자,등록자,시스템일자)
			values (@n업적년월,'','','','',@점포코드,'Y','Y',@등록사원코드,getdate(),@등록사원코드,getdate(),@등록사원코드,getdate())
        end

		--전체 본사 마감시
		-- 2017.12.18 점포별 마감
		if not exists (
			select	'X'
			from	수수료마감
			where	업적월		= @n업적년월
			and		isnull(본사마감,'N')	= 'N'
			and		점포코드	= @점포코드)
		begin
		    exec P_수수료지급_지사집계_집계 @업적년월, @점포코드, @등록사원코드  --해당 지사장만

			exec P_수수료지급_지사상세_마감 @업적년월, @점포코드, @등록사원코드	 --해당 지사만
		end;
	end -- end of if :

	if @구분 = '본사마감취소' -- 본사마감취소
	begin
		update	a
		set		본사마감			= 'N'
				, 본사마감수정자	= @등록사원코드
				, 본사마감수정일자	= GETDATE()
		from	수수료마감 as a
		where	업적월				= @n업적년월
		and		점포코드			= @점포코드

		if @@ROWCOUNT = 0
        begin
			insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,본사마감,등록자)
			values (@n업적년월,'','','','',@점포코드,'N',@등록사원코드)
        end
	end -- end of if

	

	-- 지사(환산)은 본사마감만, 수수료마감 테이블에는 지사,본사 같이 업데이트
	if @구분 = '지점본사마감' -- 본사마감저장
	begin
		
		--	09061007	150410002
	    -- 임머시기 XXX
	    if @등록사원코드 <> 'ADMIN'
	    begin			 

		 	select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		 	from 사원마스터_시점별V (nolock)
		 	where @업적년월 between 시작년월 and 종료년월
		 	and 사원코드 = @등록사원코드
	    
		 	if @n본부 <> @n본부_등록사원
		 	begin
		 		Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
		 		return
		 	end
	    end

		-- 송금마감 체크
        if exists (
			select  'X'
			from	수수료마감 (nolock) A
				inner join F_ORG_TopDown(@점포코드) B ON A.점포코드 = B.점포코드
			where	A.업적월		= @n업적년월
			and		ISNULL(송금마감,'N')	= 'Y'
        )
		begin
			Raiserror('송금마감이 완료되어 저장할 수 없습니다.',16, 1, '', '', '')
			return
		end

	    -- 이미 본사마감됨
		-- 직영파트 지점채널
		-- CS라이프 (업무정의?)
		/*
		select *
		from 점포마스터V
		where 점포명 = '지점채널'
		*/

		update	a
			set		본사마감 = 'Y'
					, 지사마감 = 'Y'
					, 지사마감수정자	= @등록사원코드
					, 지사마감수정일자	= getDate()
					, 본사마감수정자	= @등록사원코드
					, 본사마감수정일자	= getDate()
			from	수수료마감 as a
			where	a.업적월			= @n업적년월
			and		a.점포코드			= @점포코드

			if @@ROWCOUNT = 0
			begin
				insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,지사마감,본사마감,지사마감수정자,지사마감수정일자,본사마감수정자,본사마감수정일자,등록자,시스템일자)
				values (@n업적년월,'','','','',@점포코드,'Y','Y',@등록사원코드,getdate(),@등록사원코드,getdate(),@등록사원코드,getdate())
			end

			exec P_수수료지급_지점상세_마감 @업적년월, @점포코드, @등록사원코드
		

	end -- end of if :

	if @구분 = '지점본사마감취소' -- 본사마감취소
	begin
		update	a
			set		본사마감			= 'N'
					, 지사마감			= 'N'
					, 지사마감수정자	= @등록사원코드
					, 지사마감수정일자	= GETDATE()
					, 본사마감수정자	= @등록사원코드
					, 본사마감수정일자	= GETDATE()
			from	수수료마감 as a
			where	업적월				= @n업적년월
			and		점포코드			= @점포코드

			if @@ROWCOUNT = 0
			begin
				insert into 수수료마감(업적월,본부코드,지사코드,지점코드,팀코드,점포코드,본사마감,지사마감,등록자)
				values (@n업적년월,'','','','',@점포코드,'N','N',@등록사원코드)
			end
		
	end -- end of if
END
