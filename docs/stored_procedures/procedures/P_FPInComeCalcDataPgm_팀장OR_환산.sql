
/***************************************************************
-- 작성일	:	2018.03.04
-- 작성자	:	BSPARK
-- 설명		:	P_FPInComeCalcDataPgm_건별생성_환산_통합

	exec P_FPInComeCalcDataPgm_팀장OR_환산 '201801', '0000000017', 'ADMIN'

	select *
	from Pay_팀장OR_환산
	where 구분 = '팀장'

***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_팀장OR_환산]
  @업적년월        VARCHAR(6),
  @점포코드	       VARCHAR(10),  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
  @작업자	       VARCHAR(10)	
AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  


BEGIN
	DECLARE @본부코드 VARCHAR(10) = ''
	,		@지사코드 VARCHAR(10) = ''
	,		@대상점포 VARCHAR(10) = '';

	SELECT  @본부코드 = 본부 
	,		@지사코드 = 지사
	FROM 점포마스터V (nolock)
	WHERE 점포코드 = @점포코드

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

	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_OV_PAYRATE(nolock)
				WHERE	점포코드 = @지사코드
				)
		SET @대상점포 = @지사코드;
	ELSE
		IF EXISTS	(
				SELECT	1
				FROM	FAV5_OV_PAYRATE(nolock)
				WHERE	점포코드 = @본부코드
				)
			SET @대상점포 = @본부코드;
		ELSE
			SET @대상점포 = '0000000001';
	/*-------------------------------------------------------------------------*/

	SELECT A.*
	INTO #팀장OR기초데이터
	FROM PAY_증권번호별_환산기초 A (NOLOCK)
		 --※선택한 조직으로
		  inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		  inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	WHERE A.업적년월 = @업적년월
	AND A.정산대상여부 = 'Y'
	AND ISNULL(A.정산성적,0) <> 0

	update a
	set a.팀장코드 = d.팀장코드
	from #팀장OR기초데이터 a
	inner join ( select 사원코드, 팀장코드 from FAV5_팀장OR where @업적년월 between 시작년월 and 종료년월 ) d on A.사원코드 = d.사원코드


	IF ( @본부코드 <> '0000000008' )
	BEGIN
			select 팀장코드, sum(정산성적) 정산성적
			into #팀장OR합계
			from #팀장OR기초데이터 A
			group by 팀장코드
			
			select 팀장코드, 정산성적, ISNULL(B.지급율, 0) 팀장OR율, 정산성적 * ISNULL(B.지급율, 0)/100 팀장OR수수료
			into #팀장OR수수료
			from #팀장OR합계 A
			 inner join FAV5_OV_PAYRATE B (NOLOCK) ON B.점포코드 = @대상점포 
												 AND A.정산성적 BETWEEN B.업적구간시작 AND B.업적구간종료
												 AND @업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료
			
			update a
			set a.팀장OR율 = b.팀장OR율
			,	a.팀장수수료 = a.정산성적 * b.팀장OR율 / 100 
			from #팀장OR기초데이터 a
				inner join #팀장OR수수료 b on a.팀장코드 = b.팀장코드

			
			update a
			set	 a.팀장코드 = b.팀장코드
			,	 a.팀장OR율 = b.팀장OR율
			,	 a.팀장수수료 = b.팀장수수료
			from PAY_증권번호별_환산기초 a
				inner join #팀장OR기초데이터 b on a.SEQ = b.SEQ


			
	END

END



