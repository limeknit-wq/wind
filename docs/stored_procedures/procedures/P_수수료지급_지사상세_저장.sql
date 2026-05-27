-- =============================================
-- Author:		오종민
-- Create date: 2017.07.26
-- Description:	지사별 수수료 상세 저장
-- EXEC P_수수료지급_지사상세_저장 '201708','140610',0,206579,6190,610,199779,0,1500000,0,1699779,0,1699779,N'',N'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료지급_지사상세_저장](
	@지급일자			varchar(8)		= ''
    ,@사원코드			varchar(15)		= ''
	,@업적수수료_수동	varchar(18)		= ''
    ,@세전기타_수동		varchar(18)		= ''
    ,@수수료계			varchar(18)		= ''
    ,@소득세			varchar(18)		= ''
    ,@주민세			varchar(18)		= ''
    ,@차인지급액		varchar(18)		= ''
    ,@세후기타_수동		varchar(18)		= ''
	,@세후경비_경리		varchar(18)		= ''	
	,@적립금			varchar(18)		= ''
	,@수수료총액		varchar(18)		= ''
    ,@기지급액			varchar(18)		= ''
    ,@실지급액			varchar(18)		= ''
    ,@비고				varchar(1000)	= ''
    ,@등록사원코드		varchar(15)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--Raiserror('현재 작업중입니다. 완료되면 이 메시지가 뜨지 않고 정상조회 됩니다.',16, 1, '', '', '')
	--return;

	declare
		@nMsg				varchar(100)
		,@n본부코드			varchar(10)
		,@n본부명			varchar(100)
		,@n지사코드			varchar(10)
		,@n지사명			varchar(100)
		,@n사원명			varchar(50)
		,@n지급일말일		varchar(8)
		
		,@n업적수수료_수동	numeric(18, 0)
		,@n세전기타_수동	numeric(18, 0)
		,@n수수료계			numeric(18, 0)
		,@n소득세			numeric(18, 0)
		,@n주민세			numeric(18, 0)
		,@n차인지급액		numeric(18, 0)
		,@n세후기타_수동	numeric(18, 0)
		,@n세후경비_경리	numeric(18, 0)
		,@n수수료총액		numeric(18, 0)
		,@n적립금			numeric(18, 0)
		,@n기지급액			numeric(18, 0)
		,@n실지급액			numeric(18, 0)

		,@지사장사원코드   varchar(20)
		,@지사장경비		numeric(18,0)
		,@지사경비합계		numeric(18,0)

    -- 형변환    
    select @n업적수수료_수동	= case when @업적수수료_수동	= '' then 0 else convert(numeric(18, 0), @업적수수료_수동)	end
	select @n세전기타_수동		= case when @세전기타_수동		= '' then 0 else convert(numeric(18, 0), @세전기타_수동)	end
    select @n수수료계			= case when @수수료계			= '' then 0 else convert(numeric(18, 0), @수수료계)			end
    select @n소득세				= case when @소득세				= '' then 0 else convert(numeric(18, 0), @소득세)			end
    select @n주민세				= case when @주민세				= '' then 0 else convert(numeric(18, 0), @주민세)			end
    select @n차인지급액			= case when @차인지급액			= '' then 0 else convert(numeric(18, 0), @차인지급액)		end
    select @n세후기타_수동		= case when @세후기타_수동		= '' then 0 else convert(numeric(18, 0), @세후기타_수동)	end
	select @n세후경비_경리		= case when @세후경비_경리		= '' then 0 else convert(numeric(18, 0), @세후경비_경리)	end
	select @n적립금				= case when @적립금				= '' then 0 else convert(numeric(18, 0), @적립금)			end
	select @n수수료총액			= case when @수수료총액			= '' then 0 else convert(numeric(18, 0), @수수료총액)			end
    select @n기지급액			= case when @기지급액			= '' then 0 else convert(numeric(18, 0), @기지급액)			end
    select @n실지급액			= case when @실지급액			= '' then 0 else convert(numeric(18, 0), @실지급액)			end


	SET @n지급일말일 = CONVERT(NVARCHAR, DATEADD(MM,   1, CONVERT(DATETIME, @지급일자 + '01')), 112);
	SET @n지급일말일 = CONVERT(NVARCHAR, DATEADD(DD,   -1, @n지급일말일), 112);

	-- 1. 사원정보 설정 ---------------------------------------------------
	select	@n본부코드	= b.본부
			,@n본부명	= b.본부명
			,@n지사코드	= b.지사
			,@n지사명	= b.지사명
	from	사원마스터v a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @지급일자 between b.시작년월 and b.종료년월
	where	a.사원코드 = @사원코드

	-- 2. 마감여부 체크 ---------------------------------------------------------
	if exists(
		select	'X'
		from	수수료마감 (nolock)
		where	업적월		= left(@지급일자, 6)
		and		(점포코드	= @n본부코드 or 점포코드	= @n지사코드)		
		and		본사마감	= 'Y'
    )
    begin
		select @nMsg = '"' + @n본부명 + '"의 본사마감이 완료되어 저장할 수 없습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
    end
    
	
	if exists(
		select	'X'
		from	수수료마감 a (nolock)
		where	업적월 = @지급일자
		and		(점포코드	= @n본부코드 or 점포코드	= @n지사코드)	
		and		송금마감	= 'Y'
    )
    begin
		select @nMsg = '송금마감이 완료되어 저장할 수 없습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
    end
	

	-- 3. update ----------------------------------------------------------------
    update  a
    set     업적수수료_수동 = @n업적수수료_수동
			,세전기타_수동	= @n세전기타_수동
            ,수수료계		= @n수수료계
            ,소득세			= @n소득세
            ,주민세			= @n주민세
            ,차인지급액		= @n차인지급액
            ,세후기타_수동	= @n세후기타_수동
			,세후경비_경리	= @n세후경비_경리
			,적립금			= @n적립금
			,수수료총액		= @n수수료총액
            ,기지급액		= @n기지급액
            ,실지급액		= @n실지급액
            ,비고			= @비고
			,수정자			= @등록사원코드
			,수정일자		= getdate()
    from    수수료지급_지사상세 as a
    where   a.사원코드		= @사원코드
    and     a.업적년월		= @지급일자

	if exists ( select '1' from Pay_수수료적립 where 사원코드 = @사원코드 and 적립일자 = @n지급일말일)
	begin
		update a
		set 금액         = @n적립금
		   ,수정사원코드 = @등록사원코드
		   ,수정일자	 = getdate()
		from Pay_수수료적립 a
		where a.사원코드 = @사원코드
		and   a.적립일자 = @n지급일말일
	end

END
