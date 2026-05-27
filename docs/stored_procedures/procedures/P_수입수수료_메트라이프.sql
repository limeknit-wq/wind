


-- =============================================
-- Author:		손혜진
-- Create date: 2021.02.22
-- Description:	메트라이프
-- =============================================
CREATE PROCEDURE [dbo].[P_수입수수료_메트라이프]
@업적년월 varchar(10) = ''
,@등록자   varchar(10) = ''

AS
BEGIN

	SET NOCOUNT ON;

	create table #결과 (
		증권번호	varchar(50) null,
		모집자코드	varchar(20) null,
		수금자코드	varchar(20) null,	
		상태		varchar(50) default '',
		상품구분	varchar(20) null,
		상품명		varchar(100) null,
		납입회차	numeric(18) default 0,
		계약일자	varchar(10) null,
		납입방법	varchar(50) null,
		계약자명	varchar(50) null,
		보험료		numeric(18) default 0,
		환산보험료	numeric(18) default 0,
		최종납입일	varchar(10) null,
		

		장기유지보너스	numeric(18,0) default 0,	-- 지급,환수 포함
		BC			numeric(18,0) default 0,		-- 지급,환수 포함
		PB			numeric(18,0) default 0,		-- 지급,환수 포함
		CB			numeric(18,0) default 0,		-- 지급,환수 포함
        [PI]		numeric(18,0) default 0,  		-- 2021-12-21 추가
        DI			numeric(18,0) default 0,  		-- 2022-09-16 추가
        GC			numeric(18,0) default 0,  		-- 2023-02-16 추가
		보종			varchar(100) null,				-- 2023-02-16 추가
		원장테이블명	  varchar(100) null
	)
	
	-- ~ 2020.12.30 계약 수수료
	INSERT INTO #결과(
		증권번호,모집자코드,수금자코드,상태,상품명,납입회차,계약일자
		,납입방법,계약자명,보험료,환산보험료,최종납입일,장기유지보너스
		,BC,PB,CB,[PI]
		,원장테이블명
	)
	SELECT	 증권번호,모집자코드,수금자코드
            -- ,계약상태
            ,(CASE WHEN ISNULL(부활SC,0) > 0 THEN '부활' ELSE 계약상세상태 END) AS 상태 -- 2022-05-17부터 부활표시
            ,주보종명,당월입금회차
			,left(replace(계약일자,'-',''),8) AS 계약일자
			,납입주기명,계약자명,납입보험료KRW,성적		--2023.12.05 성적항목 추가 조하영
			,left(replace(최종납입일자,'-',''),8) AS 최종납입일
			,(장기유지보너스지급-장기유지보너스환수) AS 장기유지보너스
			,(유지BC1차년도+유지BC2차년도+유지BC3차년도+부활BC1차년도
			 -환수BC1차년도-환수BC2차년도-환수BC3차년도-대체환수BC1차년도+대체취소BC1차년도) AS BC
			,(PB부활금액-PB환수금액) AS PB --2021.05.20 다시 사용
            --,(PB환수금액 * -1) AS PB -- 2021--03-24 변경
			 ,(CB부활금액-CB환수금액) AS CB --2021.05.20 다시 사용 
            --,(CB환수금액 * -1) AS CB  -- 2021--03-24 변경
            ,ISNULL(PI지급,0)-ABS(ISNULL(PI환수,0)) AS [PI],
		   'RAW2_메트라이프_증번별202012까지' AS 원장테이블명
	FROM	RAW2_메트라이프_증번별202012까지
	WHERE	업적년월 = @업적년월
    AND     ISNULL(증권번호,'') <> ''
	AND		증권번호 not like '%건%'  --전체 합계칸 제거


	-- 2021.01.01~ 계약 수수료
	INSERT INTO #결과(
		증권번호,모집자코드,수금자코드,상태,상품명,납입회차,계약일자
		,납입방법,계약자명,보험료,환산보험료,최종납입일,장기유지보너스
		,BC,PB,CB,DI,GC
		,보종
		,원장테이블명
	)
	SELECT	 증권번호,모집자코드,수금자코드
            -- ,계약상태
            ,(CASE WHEN ISNULL(부활CSC1차년도,0) > 0 OR ISNULL(부활CSC2차년도,0) > 0 THEN '부활' ELSE 계약상세상태 END) AS 상태 -- 2022-05-17부터 부활표시 / 20221123부터 계약상태->계약상세상테
            ,주보종명,당월입금회차
			,left(replace(계약일자,'-',''),8) AS 계약일자
			,납입주기명,계약자명,납입보험료KRW,성적		--2023.12.05 성적항목 추가 조하영
			,left(replace(최종납입일자,'-',''),8) AS 최종납입일
			,0 AS 장기유지보너스
			
			-- ,(모집BC1차년도-환수BC1차년도-대체환수BC1차년도+대체취소BC1차년도+부활BC1차년도) AS BC
			,(
				모집BC1차년도-환수BC1차년도-대체환수BC1차년도+대체취소BC1차년도+부활BC1차년도
				+유지BC2차년도+부활BC2차년도-환수BC2차년도
				+유지BC3차년도-환수BC3차년도
				+유지BC4차년도-환수BC4차년도
			) AS BC -- 2022-02-23 변경
			,0 AS PB
			,0 AS CB
			,ISNULL(DI지급금액,0)+(ISNULL(DI환수금액,0)* -1) AS DI
			,(
				지급GC1차년도+부활GC1차년도-환수GC1차년도-대체환수GC1차년도+대체취소GC1차년도+지급GC2차년도-환수GC2차년도
			) AS GC -- 2023-02-16 이상협 추가
			,GC보종 AS 보종, -- 2023-02-16 이상협 추가
		   'RAW2_메트라이프_증번별202101부터' AS 원장테이블명
	FROM	RAW2_메트라이프_증번별202101부터
	WHERE	업적년월 = @업적년월
    AND     ISNULL(증권번호,'') <> ''
	AND		증권번호 not like '%건%'  --전체 합계칸 제거
	-- 2016.04.06 로직 추가
	-- 증권번호 앞 0 제거 -------------------------------------------------------
	WHILE 1=1 
	BEGIN
		  UPDATE #결과 SET 증권번호 = SUBSTRING(증권번호,2,50) WHERE 증권번호 LIKE '0%'
		  IF @@ROWCOUNT = 0 BREAK
	END
	-----------------------------------------------------------------------------
 
	-- 모집자코드/수금자코드 앞 0 제거 ----------------------------------------------------------------
	WHILE 1=1 
	BEGIN
		  UPDATE #결과 SET 모집자코드 = SUBSTRING(모집자코드,2,50) WHERE 모집자코드 LIKE '0%'
		  IF @@ROWCOUNT = 0 BREAK
	END

	WHILE 1=1 
	BEGIN
		  UPDATE #결과 SET 수금자코드 = SUBSTRING(수금자코드,2,50) WHERE 수금자코드 LIKE '0%'
		  IF @@ROWCOUNT = 0 BREAK
	END
	---------------------------------------------------------------------------------------------------

	--- 매칭 -----------------------------------------------------------------------------------------------------------------------------
	UPDATE #결과 SET 계약일자   = ISNULL((SELECT TOP 1 계약일자   FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(계약일자,'')  <> ''),'')
	UPDATE #결과 SET 납입방법   = ISNULL((SELECT TOP 1 납입방법   FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(납입방법,'')  <> ''),'')   
	UPDATE #결과 SET 보험료     = ISNULL((SELECT TOP 1 보험료     FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(보험료,0)     <> 0 ),0 )   
	UPDATE #결과 SET 최종납입일 = ISNULL((SELECT MAX(최종납입일)  FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(최종납입일,'')<> ''),'')
	UPDATE #결과 SET 상품명     = ISNULL((SELECT TOP 1 상품명     FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(상품명,  '')  <> ''),'')   
	UPDATE #결과 SET 계약자명	= ISNULL((SELECT TOP 1 계약자명	  FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(계약자명,	'')<> ''),'')   
	UPDATE #결과 SET 상품구분   = ISNULL((SELECT TOP 1 상품구분   FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(상품구분,'')  <> ''),'')   


	--1.모집사원 공백시 반영 : (※2020.08.12 백성흠 추가)
	UPDATE #결과 
	   SET 모집자코드 = ISNULL((SELECT TOP 1 모집자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(모집자코드,'')  <> ''),'') 
	  WHERE ISNULL(모집자코드,'') = ''

	--2.수금자코드 공백시 반영 : (※2020.08.12 백성흠 추가)
	UPDATE #결과 
	   SET 수금자코드 = ISNULL((SELECT TOP 1 수금자코드	FROM #결과 A WHERE A.증권번호 = #결과.증권번호 AND ISNULL(수금자코드,'')  <> ''),'') 
	  WHERE ISNULL(수금자코드,'') = ''
	-----------------------------------------------------------------------------------------------------------------------------------------

	-- 결과 저장 -------------------------------------------------------------------------------------------------------//시작
	delete from Pay_메트라이프 where 업적년월 = @업적년월

	-- 예외처리 : 임차지원OA상환, OAPlus환수, Claw-Back환수액
	insert Pay_메트라이프
		   (  업적년월, 증권번호, 계약코드, 조직명, 모집사원, 수금사원, 계약일자, 납입방법, 유지회차
			, 보험료, 환산보험료, 최종납입일, 계약자명, 상태, 상품명
			, 보종
			, 장기유지보너스, BC, PB1, CB ,[PI],DI, GC
			, 합계
			, 원장테이블명
			, 비고, 등록자, 시스템일자)       
	select @업적년월
		   , 증권번호
		   , '' AS 계약코드
		   , '' AS 조직명 
		   , 모집자코드
		   , 수금자코드
		   , MAX(계약일자)			AS 계약일자
		   , 납입방법
		   , 납입회차
		   , MAX(보험료)			AS 보험료 
		   , 환산보험료 
		   , MAX(최종납입일)		AS 최종납입일
		   , MAX(계약자명)			AS 계약자명 
		   , 상태 
		   , MAX(상품명)			AS 상품명
		   , MAX(보종)			AS 보종
		   , SUM(ISNULL(장기유지보너스,0))	AS 장기유지보너스
		   , SUM(ISNULL(BC,0))			AS BC
		   , SUM(ISNULL(PB,0))			AS PB
		   , SUM(ISNULL(CB,0))  		AS CB
           , SUM(ISNULL([PI],0))		AS [PI]
		   , SUM(ISNULL(DI,0))  		AS DI
		   , SUM(ISNULL(GC,0))  		AS GC
		   --합계
		   , SUM(ISNULL(장기유지보너스,0))
		   + SUM(ISNULL(BC,0))
		   + SUM(ISNULL(PB,0))
		   + SUM(ISNULL(CB,0))
           + SUM(ISNULL([PI],0))
		   + SUM(ISNULL(DI,0))
		   + SUM(ISNULL(GC,0))

		   ,MAX(원장테이블명)
		   ,'' AS 비고 
		   ,@등록자
		   ,GETDATE()
	  from #결과
	 where isnull(장기유지보너스,0)+isnull(BC,0)+isnull(PB,0)+isnull(CB,0)+isnull([PI],0)+isnull(DI,0)+isnull(GC,0) <> 0
	 group by 증권번호, 모집자코드, 수금자코드, 납입방법, 납입회차, 환산보험료, 상태
	-- 결과 저장 -------------------------------------------------------------------------------------------------------//끝 

	

END
