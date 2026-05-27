
/***************************************************************
-- 작성일	:	2018.03.04
-- 작성자	:	BSPARK
-- 설명		:	P_FPInComeCalcDataPgm_건별생성_환산_통합

	exec P_FPInComeCalcDataPgm_고능률_환산 '201801', '0000000017', 'ADMIN'

	select *
	from Pay_팀장OR_환산
	where 구분 = '팀장'

***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_고능률_환산]
  @업적년월        VARCHAR(6),
  @점포코드	       VARCHAR(10),  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)/직영-지점2채널(0000001465)... (※본부(0000000001)전체 집계 없음)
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

   /*-------------------------------------------------------------------------*/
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

	/*-------------------------------------------------------------------------*/
	--소속지점규정
	IF EXISTS	(
				SELECT	1
				FROM	FAV5_STANDARD_PAYRATEV(nolock)
				WHERE	점포코드 = @지사코드
				AND		@업적년월 BETWEEN 시작년월 AND 종료년월
				)
		SET @대상점포 = @지사코드;
	ELSE
		IF EXISTS	(
				SELECT	1
				FROM	FAV5_STANDARD_PAYRATEV(nolock)
				WHERE	점포코드 = @본부코드
				AND		@업적년월 BETWEEN 시작년월 AND 종료년월
				)
			SET @대상점포 = @본부코드;
		ELSE
			SET @대상점포 = '0000000001';
	/*-------------------------------------------------------------------------*/
	--엑셀 업로드에 정산성적 계산이 안된경우
	IF EXISTS ( SELECT '1'
				FROM PAY_증권번호별_환산기초 A (NOLOCK)
					 --※선택한 조직으로
					  inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					  inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
				WHERE A.업적년월 = @업적년월
				AND A.정산대상여부 = 'Y'
				AND LEFT(A.보험사코드,4) = 'ISR1'
				AND A.자료구분 = '엑셀'
				AND A.정산성적 IS NULL)
	BEGIN
		UPDATE	PD
			SET		PD.K율			= PT.K_RATE
			,		PD.정산성적		= PT.K_RATE * PD.환산보험료
			,		PD.수정자		= @작업자
			,		PD.수정일자		= GETDATE()

			FROM	Pay_증권번호별_환산기초			PD	
					--FP정산용 지급타입에서 연결
					INNER JOIN ( SELECT MAX(K_RATE) K_RATE, ISRCORPCD, CD_DEPT FROM FAV5_PAYRATE_TABLE_F01 WITH(NOLOCK) GROUP BY ISRCORPCD, CD_DEPT )		PT		
							ON	PD.보험사코드 = PT.ISRCORPCD
							AND PT.CD_DEPT = @본부코드			
					inner join 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
					inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드

			WHERE	PD.업적년월 = @업적년월
			AND		PD.정산대상여부 = 'Y'

	END


	SELECT @업적년월 업적년월
			, A.사원코드
			, sum(isnull(A.정산성적,0)) 정산성적
			, convert(numeric(18,0), 0) as 고능률수수료
	INTO #고능률기초데이터
	FROM PAY_증권번호별_환산기초 A (NOLOCK)
		 --※선택한 조직으로
		  inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		  inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
	WHERE A.업적년월 = @업적년월
	AND A.정산대상여부 = 'Y'
	AND ISNULL(A.정산성적,0) <> 0
	AND LEFT(A.보험사코드,4) = 'ISR1'
	AND A.계약상태 <> 'C02'
	GROUP BY A.사원코드, A.직상점포코드



	IF ( @본부코드 = '0000000008' )
	BEGIN
			
			update A
			set A.고능률수수료 = B.계산값1
			from #고능률기초데이터 A
			 inner join FAV5_STANDARD_PAYRATEV B (NOLOCK) ON B.점포코드 = @대상점포 
												 AND A.정산성적 BETWEEN B.구간시작 AND B.구간끝
												 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
			

			
			--1.기존자료 삭제
			DELETE A
			  FROM Pay_고능률_환산 A
				   --※선택한 조직으로
				   inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				   inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			  WHERE A.업적년월 = @업적년월 

			--2.결과 insert
		    insert into Pay_고능률_환산(업적년월, 사원코드, 정산성적, 고능률수수료, 등록사원코드)
			select 업적년월, 사원코드, 정산성적, 고능률수수료, @작업자
			from #고능률기초데이터

			
	END


END



