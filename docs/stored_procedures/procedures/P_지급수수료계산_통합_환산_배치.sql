

-- exec P_지급수수료계산_통합_환산_배치 '201710', '0000000017', 'ADMIN'

-- exec P_지급수수료계산_통합 '201704'
CREATE procedure [dbo].[P_지급수수료계산_통합_환산_배치]
	@업적년월		varchar(10) = ''
	,@점포코드		varchar(10) = ''
	,@사원코드		varchar(20) = ''
as
begin

   set nocount on

   -------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   --	09061007	150410002
   -- 임머시기 XXX
   if @사원코드 <> 'ADMIN'
   begin
		declare @n본부			varchar(10) = ''
		,		@n지사			varchar(10) = ''
		,		@n본부_등록사원 varchar(10) = ''
		,		@n지사_등록사원 varchar(10) = ''
		
		select @n본부 = 본부
		, @n지사 = isnull(지사,'')
		from 점포마스터V (nolock)
		where 점포코드 = @점포코드
		

		select @n본부_등록사원 = 본부, @n지사_등록사원 = isnull(지사,'')
		from 사원마스터_시점별V (nolock)
		where @업적년월 between 시작년월 and 종료년월
		and 사원코드 = @사원코드

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------
    
	-- 1. 자료생성
	EXEC P_FPInComeCalcDataPgm_건별생성_환산_통합 @업적년월, @점포코드, 'ISR000', '자료생성', 0, 36, @사원코드
	
	-- 2. 보종연결
	EXEC P_FPInComeCalcDataPgm_보종매칭_환산 @업적년월, @점포코드, 'ISR000', @사원코드

	-- 3. 타입연결
	EXEC P_FPInComeCalcDataPgm_지급타입연결 @업적년월, @점포코드, 'ISR000', @사원코드

	-- 4. 정산
	EXEC P_FPInComeCalcDataPgm_정산 @업적년월, @점포코드, 'ISR000', 'F', @사원코드


end
