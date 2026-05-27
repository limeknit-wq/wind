-- =============================================
-- Author:		손혜진
-- Create date: 2021.02.22
-- Description:	메트라이프
-- =============================================
CREATE PROCEDURE [dbo].[P_수입수수료_메트라이프_백업_20220916]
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
        [PI]		numeric(18,0) default 0  		-- 2021-12-21 추가
	)
	
	-- ~ 2020.12.30 계약 수수료
	INSERT INTO #결과(
		증권번호,모집자코드,수금자코드,상태,상품명,납입회차,계약일자
		,납입방법,계약자명,보험료,환산보험료,최종납입일,장기유지보너스
		,BC,PB,CB,[PI]
	)
	SELECT	 증권번호,모집자코드,수금자코드
            -- ,계약상태
            ,(CASE WHEN ISNULL(부활SC,0) > 0 THEN '부활' ELSE 계약상태 END) AS 상태 -- 2022-05-17부터 부활표시
            ,주보종명,당월입금회차
			,left(replace(계약일자,'-',''),8) AS 계약일자
			,납입주기명,계약자명,납입보험료KRW,SC금액
			,left(replace(최종납입일자,'-',''),8) AS 최종납입일
			,(장기유지보너스지급-장기유지보너스환수) AS 장기유지보너스
			,(유지BC1차년도+유지BC2차년도+유지BC3차년도+부활BC1차년도
			 -환수BC1차년도-환수BC2차년도-대체환수BC1차년도+대체취소BC1차년도) AS BC
			,(PB부활금액-PB환수금액) AS PB --2021.05.20 다시 사용
            --,(PB환수금액 * -1) AS PB -- 2021--03-24 변경
			 ,(CB부활금액-CB환수금액) AS CB --2021.05.20 다시 사용 
            --,(CB환수금액 * -1) AS CB  -- 2021--03-24 변경
            ,ISNULL(PI지급,0)-ABS(ISNULL(PI환수,0)) AS [PI]
	FROM	RAW2_메트라이프_증번별202012까지
	WHERE	업적년월 = @업적년월
    AND     ISNULL(증권번호,'') <> ''
	AND		증권번호 not like '%건%'  --전체 합계칸 제거


	-- 2021.01.01~ 계약 수수료
	INSERT INTO #결과(
		증권번호,모집자코드,수금자코드,상태,상품명,납입회차,계약일자
		,납입방법,계약자명,보험료,환산보험료,최종납입일,장기유지보너스
		,BC,PB,CB
	)
	SELECT	 증권번호,모집자코드,수금자코드
            -- ,계약상태
            ,(CASE WHEN ISNULL(부활CSC1차년도,0) > 0 OR ISNULL(부활CSC2차년도,0) > 0 THEN '부활' ELSE 계약상태 END) AS 상태 -- 2022-05-17부터 부활표시
            ,주보종명,당월입금회차
			,left(replace(계약일자,'-',''),8) AS 계약일자
			,납입주기명,계약자명,납입보험료KRW,CSC금액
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
			, 장기유지보너스, BC, PB1, CB ,[PI]
			, 합계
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
		   , SUM(ISNULL(장기유지보너스,0))	AS 장기유지보너스
		   , SUM(ISNULL(BC,0))			AS BC
		   , SUM(ISNULL(PB,0))			AS PB
		   , SUM(ISNULL(CB,0))  		AS CB
           , SUM(ISNULL([PI],0))		AS [PI]
		  
		   --합계
		   , SUM(ISNULL(장기유지보너스,0))
		   + SUM(ISNULL(BC,0))
		   + SUM(ISNULL(PB,0))
		   + SUM(ISNULL(CB,0))
           + SUM(ISNULL([PI],0))

		   ,'' AS 비고 
		   ,@등록자
		   ,GETDATE()
	  from #결과
	 where isnull(장기유지보너스,0)+isnull(BC,0)+isnull(PB,0)+isnull(CB,0)+isnull([PI],0) <> 0
	 group by 증권번호, 모집자코드, 수금자코드, 납입방법, 납입회차, 환산보험료, 상태
	-- 결과 저장 -------------------------------------------------------------------------------------------------------//끝 



END
