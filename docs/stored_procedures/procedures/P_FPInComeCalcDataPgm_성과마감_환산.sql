
/***************************************************************
-- 작성일	:	2017.08.21
-- 작성자	:	BSPARK
-- 설명		:	P_FPInComeCalcDataPgm_건별생성_환산_통합

	exec P_FPInComeCalcDataPgm_성과마감_환산 '201711', '0000000008', 'ADMIN'

***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_성과마감_환산]
  @업적년월        VARCHAR(6),
  @점포코드	       VARCHAR(10),  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
  @작업자	       VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  


BEGIN

	-------------------------------------- ERROR CHECK (START) ---------------------------------
   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

   	IF EXISTS( SELECT '1' 
			   FROM PAY_증권번호별_환산기초 A
					inner join F_ORG_TopDown(@점포코드) B on A.직상점포코드 = B.점포코드
			   WHERE A.업적년월 = @업적년월 
			   AND A.마감여부 = 'Y')
	begin
		Raiserror('해당 점포는 이미 마감되었습니다.',16, 1, '', '', '')
		return
	end

   --	09061007	150410002
   -- 임머시기 XXX
   if @작업자 <> 'ADMIN'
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
		and 사원코드 = @작업자

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end
   -------------------------------------- ERROR CHECK (END) ---------------------------------

	SELECT @업적년월 업적년월, A.사원코드, A.직상점포코드, sum(isnull(A.정산성적,0)) 성적합계, convert(numeric(10,4), 0) as 성과지급율
	INTO #성과
	FROM PAY_증권번호별_환산기초 A (NOLOCK)
		INNER JOIN 사원마스터_시점별V B ON A.사원코드 = B.사원코드 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
		INNER JOIN F_ORG_TopDown(@점포코드) C ON B.직상점포코드 = C.점포코드
	WHERE A.업적년월 = @업적년월
	AND LEFT(A.보험사코드,4) = 'ISR1'
	AND A.정산대상여부 = 'Y'
	AND ( A.납입회차 = 1 OR A.계약상태 IN ('C08','C09','C10','C11') )
	AND A.계약상태 <> 'C15'
	GROUP BY A.사원코드, A.직상점포코드


	IF ( @점포코드 = '0000000008' )
	BEGIN
			-- 고능률 수수료 계산
			exec P_FPInComeCalcDataPgm_고능률_환산 @업적년월, @점포코드, @작업자
	END
	ELSE
	BEGIN
			select 사원코드, 성적합계, ISNULL(B.계산값1, 0) 성과율
			into #사원별성과율
			from #성과 A
			 inner join FAV5_STANDARD_PAYRATEV B (NOLOCK) ON B.점포코드 = @점포코드 
														 AND A.성적합계 BETWEEN B.구간시작 AND B.구간끝
														 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월


			UPDATE A
			   SET A.성과율		= B.성과율
			   ,   A.성과수수료 = ROUND(B.성과율 * ISNULL(A.정산성적,0),-1,1)
			   ,   A.수정자		= @작업자
			   ,   A.수정일자	= getdate()
			FROM PAY_증권번호별_환산기초 A
				INNER JOIN #사원별성과율 B ON A.사원코드 = B.사원코드
			WHERE A.업적년월 = @업적년월
			AND	  LEFT(A.보험사코드,4) = 'ISR1' 
			AND   A.납입회차 = 1
			AND A.계약상태 <> 'C15'

			--팀장OR 계산
			exec P_FPInComeCalcDataPgm_팀장OR_환산 @업적년월, @점포코드, @작업자
	END
	



END



