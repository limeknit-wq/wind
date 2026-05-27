


CREATE PROC [dbo].[P_FPInComeCalcDataPgm_지급타입연결]
/*========================================================*/
-- 작성일	:	2016.09.30
-- 작성자	:	BSPARK
-- 설명		:	FP 정산자료 불러오기 - 정산대상 자료 지급타입 연결
-- 변경이력	:	
-- EXEC USP_FAPremiumLongShortInsDataV5_Batch02 '201502', '','','','ISR202'	,'ADMIN'
-- EXEC P_FPInComeCalcDataPgm_지급타입연결 '201605','0000000230','ISR101','120006'
-- EXEC P_FPInComeCalcDataPgm_지급타입연결 '201710','0000000017','ISR103','ADMIN'
-- EXEC P_FPInComeCalcDataPgm_지급타입연결 '201711','0000000017','ISR200','ADMIN'

-- 참고사항	: 
      --1.사용화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
	  --2.본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)

	  --3.지급타입 및 K성적 설정
	     --CSLIFE(0000000008) : 환산보험료 * K율 = K성적
	     --코인스직영         : 초년도환산보험료 * K율 = K성적
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)
,@점포코드			AS	NVARCHAR(10)  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
,@보험사코드		AS	NVARCHAR(10)
,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE @MESSAGE		AS  NVARCHAR(200)
,		@FA_DEPTCD		AS	NVARCHAR(10)
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

   if @점포코드 NOT IN ('0000000008','0000000017','0000000023','0000001465')
   begin
		Raiserror('해당 점포는 사용할 수 없습니다...',16, 1, '', '', '')
		return
   end

	--	09061007	150410002
   -- 임머시기 XXX
   if @NO_REGIST <> 'ADMIN'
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
		and 사원코드 = @NO_REGIST

		if @n본부 <> @n본부_등록사원
		begin
			Raiserror('오류가 발생했습니다.',16, 1, '', '', '')
			return
		end
   end

	
	----마감 여부 체크
	--IF EXISTS	(
	--			SELECT	1
	--			FROM	FAV5_ACCOUNT_CLOSE
	--			WHERE	ACCYYMM = @ACCYYMM
	--			AND		CD_BRANCH = @CD_BRANCH
	--			AND		YN_CLOSE = 'T'
	--			AND		YN_ROWDATA = 'F'
	--			)
	--	BEGIN
	--		SET @MESSAGE = '이미 마감되었거나 자료생성 기능이 활성화되지 않아 자료를 생성할 수 없습니다.';
	--		RAISERROR(@MESSAGE, 16, -1);
	--		RETURN;
	--	END
	/***********************************************************************************
                         임시테이블 생성 (시작)
	 ***********************************************************************************/
	CREATE TABLE #보험사코드(
	 항목코드       VARCHAR(10)
	)

	CREATE TABLE #수입건별(
		업적년월	VARCHAR(10)
		,직상점포코드	VARCHAR(20)
		,보험사코드		VARCHAR(6)
		,증권번호		VARCHAR(30)
		,사원코드		VARCHAR(20)
		,보종코드		VARCHAR(10)
		,계약일자		VARCHAR(10)
	)
	/***********************************************************************************
							 임시테이블 생성 (끝)
	 ***********************************************************************************/

	DECLARE @본부코드 varchar(10) = ''
	,		@지사코드 varchar(10) = ''
	,		@항목코드 varchar(10) = ''


	select	@본부코드 = 본부
	,		@지사코드 = 지사
	from	F_ORG_TopDown(@점포코드)
	where	점포코드 = @점포코드

	/*
	1.보유계약
	지사별 기본타입이 있는 건 설정하고
	그외 지사별 기본타입이 없는 건은 본사 설정값으로

	*/
	select	지사코드
	into	#지사코드
	from	FAV5_DEFAULT_PAYTYPE (NOLOCK)
	where	ISNULL(지사코드,'') <> ''
	and		본부코드 = @본부코드
	group by 지사코드

	IF @보험사코드 = 'ISR000'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L','N')
			AND YN_USE = 'T'

			INSERT into #수입건별(업적년월, 직상점포코드, 보험사코드, 증권번호, 사원코드, 보종코드, 계약일자)
			select A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자	
			from PAY_증권번호별_환산기초 A (NOLOCK)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			where A.업적년월 = @업적년월
			--and A.보험사코드 = @보험사코드
			--and ISNULL(A.보종코드,'') IN ('없음','') 
			GROUP BY A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자

		  END
	  ELSE IF @보험사코드 = 'ISR100'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('L')
			AND YN_USE = 'T'

			INSERT into #수입건별(업적년월, 직상점포코드, 보험사코드, 증권번호, 사원코드, 보종코드, 계약일자)
			select A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자	
			from PAY_증권번호별_환산기초 A (NOLOCK)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			where A.업적년월 = @업적년월
			and LEFT(A.보험사코드,4) = 'ISR1'
			--and ISNULL(A.보종코드,'') IN ('없음','') 
			GROUP BY A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자
		  END
	  ELSE IF @보험사코드 = 'ISR200'
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT CD_CODE AS 항목코드
			FROM SY_HRCODE 
			WHERE CD_CODE <> '*'
			AND CL_CODE = 'IS01' 
			AND STR_RELATION2 IN ('N')
			AND YN_USE = 'T'

			INSERT into #수입건별(업적년월, 직상점포코드, 보험사코드, 증권번호, 사원코드, 보종코드, 계약일자)
			select A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자	
			from PAY_증권번호별_환산기초 A (NOLOCK)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			where A.업적년월 = @업적년월
			and LEFT(A.보험사코드,4) = 'ISR2'
			--and ISNULL(A.보종코드,'') IN ('없음','') 
			GROUP BY A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자
		  END
	  ELSE
		  BEGIN
		    INSERT INTO #보험사코드(항목코드)
			SELECT @보험사코드 AS 항목코드

			INSERT into #수입건별(업적년월, 직상점포코드, 보험사코드, 증권번호, 사원코드, 보종코드, 계약일자)
			select A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자	
			from PAY_증권번호별_환산기초 A (NOLOCK)
				inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
			where A.업적년월 = @업적년월
			and A.보험사코드 = @보험사코드
			--and ISNULL(A.보종코드,'') IN ('없음','') 
			GROUP BY A.업적년월, A.직상점포코드, A.보험사코드, A.증권번호, A.사원코드, A.보종코드, A.계약일자
		  END

	CREATE INDEX IDX_수입건별 ON #수입건별(보험사코드,증권번호)

	DECLARE AA CURSOR FOR  
	
	  SELECT 항목코드
	  FROM #보험사코드
	      
	OPEN AA;

	FETCH NEXT FROM AA INTO  @항목코드
	     
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		/****************************************************************************************************************************/
		--미 지정된 지급타입 자동 생성

		--FP정산용 지급타입 연결
		--보유계약을 삭제하는 경우가 발생해 타입을 테이블을 따로 관리한다.

		--######################################################################################

		--#######################################################################################################################
		--1. 지사 설정이 있는 건 처리 (시작)
		--#######################################################################################################################
		UPDATE	PT
		--2016.07.21
		SET		PT.CD_PAYTYPE	=  (CASE WHEN ISNULL(HU.사원코드, '') = ''
									 THEN IB.CD_PAYTYPE 	--분급타입
									 ELSE IB.CD_DIVTYPE 	--지급타입
									 END)
															
		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		FROM	FAV5_CONTRACT_PAYTYPE						PT	
				INNER JOIN #수입건별						OC	WITH(NOLOCK) ON	PT.ISRCORPCD = OC.보험사코드 AND PT.CONTACTNO = OC.증권번호	
				LEFT OUTER JOIN 사원_분급이력				HU  WITH(NOLOCK) ON OC.사원코드	= HU.사원코드 AND @업적년월 BETWEEN HU.시작년월 AND HU.종료년월 AND HU.구분 = '분급대상'
				inner join 사원마스터_시점별V b (nolock) on OC.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드

				--보종별기본타입
				LEFT OUTER JOIN FAV5_DEFAULT_PAYTYPEV		IB	WITH(NOLOCK) ON	OC.보험사코드 = IB.ISRCORPCD
																AND OC.보종코드 = ISNULL(IB.BOJONG_CODE,'')
																AND IB.CD_DEPT = c.지사		--@FA_DEPTCD 			--0000000001: 한국보험금융(주)
																AND LEFT(OC.계약일자,6) BETWEEN IB.시작년월 AND IB.종료년월 

				INNER JOIN #지사코드						E   ON IB.지사코드 = E.지사코드

		WHERE	PT.ISRCORPCD = @항목코드
		AND		ISNULL(PT.CD_PAYTYPE, '') = ''		--절대 주석처리하면 안됨(타입이 없는것만 처리할것)
		AND		(ISNULL(IB.CD_PAYTYPE, '') <> '' OR ISNULL(IB.CD_DIVTYPE, '') <> '')
		;
		--#######################################################################################################################
		--1. 지사 설정이 있는 건 처리 (끝)
		--#######################################################################################################################

		

		--#######################################################################################################################
		--2. 그 외 본사 기본값 처리 (시작)
		--#######################################################################################################################
		UPDATE	PT
		--2016.07.21
		SET		PT.CD_PAYTYPE	=  (CASE WHEN ISNULL(HU.사원코드, '') = ''
									 THEN IB.CD_PAYTYPE 	--분급타입
									 ELSE IB.CD_DIVTYPE 	--지급타입
									 END)
															
		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		FROM	FAV5_CONTRACT_PAYTYPE						PT	
				INNER JOIN #수입건별						OC	WITH(NOLOCK) ON	PT.ISRCORPCD = OC.보험사코드 AND PT.CONTACTNO = OC.증권번호	
				LEFT OUTER JOIN 사원_분급이력				HU  WITH(NOLOCK) ON OC.사원코드	= HU.사원코드 AND @업적년월 BETWEEN HU.시작년월 AND HU.종료년월 AND HU.구분 = '분급대상'
				inner join 사원마스터_시점별V b (nolock) on OC.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
				--보종별기본타입
				LEFT OUTER JOIN FAV5_DEFAULT_PAYTYPEV		IB	WITH(NOLOCK) ON	OC.보험사코드 = IB.ISRCORPCD
																AND OC.보종코드 = ISNULL(IB.BOJONG_CODE,'')
																AND IB.CD_DEPT = @본부코드		--@FA_DEPTCD 			--0000000001: 한국보험금융(주)
																AND LEFT(OC.계약일자,6) BETWEEN IB.시작년월 AND IB.종료년월 

				LEFT OUTER JOIN #지사코드					E	ON IB.지사코드 = E.지사코드

		WHERE	PT.ISRCORPCD = @항목코드
		AND		ISNULL(PT.CD_PAYTYPE, '') = ''		--절대 주석처리하면 안됨(타입이 없는것만 처리할것)
		AND		(ISNULL(IB.CD_PAYTYPE, '') <> '' OR ISNULL(IB.CD_DIVTYPE, '') <> '')
		AND		E.지사코드 IS NULL

		--#######################################################################################################################
		--2. 그 외 본사 기본값 처리 (끝)
		--#######################################################################################################################


		--정산 지급 대상자료 지급타입 연결	
		UPDATE	PD
		SET		PD.지급타입	= PT.CD_PAYTYPE	
		,		PD.수정자	= @NO_REGIST
		,		PD.수정일자	= GETDATE()
		FROM	Pay_증권번호별_환산기초			PD	
				--FP정산용 지급타입에서 연결
				INNER JOIN FAV5_CONTRACT_PAYTYPE		PT	WITH(NOLOCK)	ON	PD.증권번호 = PT.CONTACTNO AND PD.보험사코드 = PT.ISRCORPCD
				inner join 사원마스터_시점별V b (nolock) on PD.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
				inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드

		WHERE	PD.업적년월 = @업적년월
		AND		PD.보험사코드 = @항목코드
		AND		ISNULL(PD.지급타입, '') = ''		--지급타입 없는 것만 연결
		AND		ISNULL(PD.보종코드,'') <> ''
		AND		PD.보종코드 <> '없음'
		;

		PRINT @항목코드
		PRINT Replace(Convert(varchar(12),Getdate(),114),':','');

		FETCH NEXT FROM AA INTO @항목코드

	END
	     
	CLOSE AA;
	DEALLOCATE AA;

	DROP TABLE #수입건별;
	

END


