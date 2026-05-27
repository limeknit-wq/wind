
-- exec P_지급수수료계산_통합 '20150731', '00001', '130001'   --코인스
-- exec P_지급수수료계산_통합 '20150731', '00278', '130001'   --인스모아
-- exec P_지급수수료계산_통합_환산 '최종마감취소','201803','0000000008','ADMIN'

-- exec P_지급수수료계산_통합 '201704'
CREATE procedure [dbo].[P_지급수수료계산_통합_환산]
	@구분			varchar(12) = ''
	,@업적년월		varchar(10) = ''
	,@점포코드		varchar(10) = ''
	,@사원코드		varchar(20) = ''
as
begin

   set nocount on

   -------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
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

	  if @구분 = '성과마감'
	  begin
			exec P_FPInComeCalcDataPgm_성과마감_환산 @업적년월, @점포코드, @사원코드
	  end

	  if @구분 = '최종마감'
	  begin
		 
		 IF EXISTS( SELECT '1' 
					 FROM PAY_증권번호별_환산기초 A
						 inner join F_ORG_TopDown(@점포코드) B on A.직상점포코드 = B.점포코드
					 WHERE A.업적년월 = @업적년월 
					 AND A.마감여부 = 'Y')
		 begin
				Raiserror('해당 점포는 이미 마감되었습니다.',16, 1, '', '', '')
				return
		 end

		 UPDATE A
		 SET A.마감여부 = 'Y'
		 FROM PAY_증권번호별_환산기초 A
			 inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			 inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
		 WHERE 업적년월 = @업적년월

		  -- 지점상세
	      exec P_수수료지급_지점상세_집계 @업적년월, @점포코드, @사원코드

		  -- 환산방식
		  exec P_수수료상세_사원_환산 @업적년월, @점포코드, @사원코드

		  exec P_수수료집계_사원2_환산 @업적년월, @점포코드, @사원코드
	  end
	  
	  if @구분 = '최종마감취소'
	  begin

		UPDATE A
		 SET A.마감여부 = 'N'
		 FROM PAY_증권번호별_환산기초 A
			 inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
			 inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
		 WHERE 업적년월 = @업적년월

	  end
	  

end
