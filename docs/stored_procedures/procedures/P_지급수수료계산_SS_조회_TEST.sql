
/****************************************************************************************
-- 작성일	:	2019.06.18
-- 작성자	:	B.S.H
-- 설명		:	 Special Subsidy 업적현황 조회 

-- 사용하는 화면 : 인사조직 > 인사관리 > 평가관리 > Special Subsidy 업적현황
-- 참고사항	:

   2.지급율 : 

   3.수수료코드 
     SpecialSubsidy(HR00004),SpecialSubsidyPlus(HR00005)  조회 화면

-- 변경이력	:	

-- DROP Proc P_지급수수료계산_SS_조회

-- EXEC P_지급수수료계산_SS_조회 '201907','0000000001','201701','201905','001000','201701','201905','ADMIN'
-- EXEC P_지급수수료계산_SS_조회 '201907','0000000001','201701','201905','','201701','201905','ADMIN'
****************************************************************************************/
CREATE PROCEDURE [dbo].[P_지급수수료계산_SS_조회_TEST]
  @지급년월          VARCHAR(6)  = '',
  @점포코드	         VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)
  @위촉시작년월      VARCHAR(6)  = '',
  @위촉종료년월      VARCHAR(6)  = '',  
  @사원코드	         VARCHAR(10) = '',
  @환수평가시작년월  VARCHAR(6)  = '',
  @환수평가종료년월  VARCHAR(6)  = '',  
  @작업자            VARCHAR(10) = ''
AS
SET NOCOUNT ON;

DECLARE  @회사코드        VARCHAR(10) = '0000000001'  --메트라이프 금융서비스(주)
        ,@보험사코드      VARCHAR(10) = 'ISR112'     --DEFAULT VALUE(메트라이프)

		,@평가시작년월    VARCHAR(6) = ''
		,@평가종료년월    VARCHAR(6) = ''
		,@이전지급년월    VARCHAR(6) = ''
		,@업적년월        VARCHAR(6) = ''
		,@업적년월말일자  VARCHAR(8) = ''
		,@이전업적년월    VARCHAR(6) = ''   --업적년월 - 1달
		,@마감여부        VARCHAR(1) = 'N'  --Y:마감, N:미마감
		,@순번            INT = 0
	    ,@I               INT = 0
		,@칼럼명          VARCHAR(20) = ''
		,@SQL01           VARCHAR(500) = ''
		,@SQL02           VARCHAR(500) = ''
		;   
		
   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   --업적년월 - 1달
   SELECT @이전업적년월=  CONVERT(VARCHAR(6),DATEADD(MM,-1,@업적년월+'01'),112);

   --이전지급년월 = 업적년월(지급년월 - 1달)
   SET @이전지급년월 = @업적년월;

   --평가 시작년월(-13달)/종료년월(-1달)
   SELECT @평가시작년월 = CONVERT(VARCHAR(6),(DATEADD(M, -13, LEFT(@업적년월,6)+'01')),112)
   SELECT @평가종료년월 = @업적년월
 
   --지급년월기분 마감여부 체크
   -------------------------------------------------------------//시작
   IF @지급년월 <= '201905' SET @마감여부 = 'Y'
   ELSE 
   BEGIN
        IF EXISTS(SELECT *
	                FROM SY_마감관리_지사수수료_정산마감 (NOLOCK)
	                WHERE 지급년월 = @지급년월
			          AND 마감구분 = '지급'			          
					  AND 보험사코드 IN ('HR00004','HR00005')  --SpecialSubsidy(HR00004),SpecialSubsidyPlus(HR00005)
				      AND 수수료정산 = 'T')
        BEGIN
		     SET @마감여부 = 'Y'
		END
   END
   -------------------------------------------------------------//끝

/********************************************************************************
                        임시테이블 생성 (시작)
*********************************************************************************/
CREATE TABLE #임시자료(
 [사원코드]         [varchar](10) NULL,
 [점포코드]         [varchar](10) NULL, 
 [위촉일자]         [VARCHAR](8) NULL,
 [해촉일자]         [VARCHAR](8) NULL,
 [수수료코드]       [VARCHAR](10) NULL, 
 [재직상세]         [VARCHAR](10) NULL,
 [직책코드]         [varchar](10) NULL,
 [직급코드]         [varchar](10) NULL,
 [본부코드]         [VARCHAR](10) NULL,
 [본부명]           [VARCHAR](50) NULL,
 [지사코드]         [VARCHAR](10) NULL,
 [지사명]           [VARCHAR](50) NULL,
 [지점코드]         [VARCHAR](10) NULL,
 [지점명]           [VARCHAR](50) NULL,
 [팀코드]           [VARCHAR](10) NULL,
 [팀명]             [VARCHAR](50) NULL,
	 
 [위촉차월수]       [INT] DEFAULT 0,
 [해촉차월수]       [INT] DEFAULT 0,
 [직책차월수]       [INT] DEFAULT 0,  
 [SSPLUS금액]       [numeric](18, 0) DEFAULT 0,  --S/S +
 [지급액]           [numeric](18, 0) DEFAULT 0,  --S/S
 [SS지원액]         [numeric](18, 0) DEFAULT 0,  --SpecialSubsidyAmount
 [SS총지원액]       [numeric](18, 0) DEFAULT 0,  --SpecialSubsidyAmount * 6회
 [SSPLUS총지원액]   [numeric](18, 0) DEFAULT 0,  --SpecialSubsidyPlusAmount * 6회
 [총지급액]         [numeric](18, 0) DEFAULT 0,
 [달성율]           [FLOAT] DEFAULT 0,
 [해촉자반영]       [varchar](1) DEFAULT 'N', 
 [평가결과]         [varchar](1) DEFAULT 'N', 
 [지급대상자]       [varchar](1) DEFAULT 'N', 
 [해촉대상자]       [VARCHAR](1) DEFAULT 'N',
 [자격정지자]       [VARCHAR](1) DEFAULT 'N', --멘토자격정지자
 [활동정지자]       [VARCHAR](1) DEFAULT 'N',
 [영업정지자]       [VARCHAR](1) DEFAULT 'N',
 [이행보증가입자]   [VARCHAR](1) DEFAULT 'N',
 [SS프로모션대상자] [VARCHAR](1) DEFAULT 'N',
 [평가대상자7차월]  [VARCHAR](1) DEFAULT 'N', 
 [위촉4차월미평가자] [VARCHAR](1) DEFAULT 'N',
 
 [현직책코드]       [varchar](10) NULL,
 [발령년월]         [VARCHAR](6) NULL,
 [유지가감율]       [FLOAT] DEFAULT 0,
 [기준지급액]       [numeric](18, 0) DEFAULT 0,

 [평가년월]         [VARCHAR](6) NULL,
 [환수평가년월]     [VARCHAR](6) NULL,

 [기준값]           [NUMERIC](18,0) DEFAULT 0,   --책입업적
 [기준값1차]        [NUMERIC](18,0) DEFAULT 0,
 [기준값2차]        [NUMERIC](18,0) DEFAULT 0,
 [기준값3차]        [NUMERIC](18,0) DEFAULT 0,

 [유효업적]         [NUMERIC](18,0) DEFAULT 0,
 [유효업적1차]      [NUMERIC](18,0) DEFAULT 0,
 [유효업적2차]      [NUMERIC](18,0) DEFAULT 0,
 [유효업적3차]      [NUMERIC](18,0) DEFAULT 0,

 [미달업적]         [NUMERIC](18,0) DEFAULT 0,
 [MET_NMC1차]      [NUMERIC](18,0) DEFAULT 0,
 [MET_NMC2차]      [NUMERIC](18,0) DEFAULT 0,
 [MET_NMC3차]      [NUMERIC](18,0) DEFAULT 0,
 [ETC_NMC1차]      [NUMERIC](18,0) DEFAULT 0,
 [ETC_NMC2차]      [NUMERIC](18,0) DEFAULT 0,
 [ETC_NMC3차]      [NUMERIC](18,0) DEFAULT 0,

 [평가종료년월_1차] [VARCHAR](6) NULL,
 [평가종료년월_2차] [VARCHAR](6) NULL,
 [평가종료년월_3차] [VARCHAR](6) NULL,
 [환수금액_14차월평가시]     [NUMERIC](18,0) DEFAULT 0
)

CREATE TABLE #최종결과(
  [사원코드]        [varchar](10) NULL,
  [본부코드]        [VARCHAR](10) NULL,
  [본부명]          [VARCHAR](50) NULL,
  [지사코드]        [VARCHAR](10) NULL,
  [지사명]          [VARCHAR](50) NULL,
  [지점코드]        [VARCHAR](10) NULL,
  [지점명]          [VARCHAR](50) NULL,
  [팀코드]          [VARCHAR](10) NULL,
  [팀명]            [VARCHAR](50) NULL,
  [위촉일자]        [VARCHAR](8) NULL,
  [해촉일자]        [VARCHAR](8) NULL,
  [퇴직일자]        [VARCHAR](8) NULL,  
  [재직상세]        [VARCHAR](10) NULL,
     
  [위촉차월수]      [INT] DEFAULT 0,
  [해촉차월수]      [INT] DEFAULT 0,
  
  [SS프로모션대상자]  [VARCHAR](1) DEFAULT 'N',
  [평가대상자7차월]   [VARCHAR](1) DEFAULT 'N', 
  [위촉4차월미평가자] [VARCHAR](1) DEFAULT 'N',
  [해촉대상자]        [VARCHAR](1) DEFAULT 'N',
  [평가년월]          [VARCHAR](6) NULL,
  [환수평가년월]      [VARCHAR](6) NULL,

  [기준값]            [NUMERIC](18,0) DEFAULT 0,
  [유효업적]          [NUMERIC](18,0) DEFAULT 0,
  [미달업적]          [NUMERIC](18,0) DEFAULT 0,

  [지급액]           [numeric](18, 0) DEFAULT 0,  --S/S
  [SSPLUS금액]       [numeric](18, 0) DEFAULT 0,  --S/S +  
  [SS지원액]         [numeric](18, 0) DEFAULT 0,  --SpecialSubsidyAmount
  [SS총지원액]       [numeric](18, 0) DEFAULT 0,  --SpecialSubsidyAmount * 6회

  [구분]             [VARCHAR](2) DEFAULT '10',    --10: 기본값(S/S), 11: (S/S+), 21:메트성적, 22:타생보성적, 30:성적합계, 40:환수년월, 50 :환수금액
  [결과01]           [NUMERIC](18,0) DEFAULT 0,
  [결과02]           [NUMERIC](18,0) DEFAULT 0,
  [결과03]           [NUMERIC](18,0) DEFAULT 0,
  [결과04]           [NUMERIC](18,0) DEFAULT 0,
  [결과05]           [NUMERIC](18,0) DEFAULT 0,
  [결과06]           [NUMERIC](18,0) DEFAULT 0,
  [결과07]           [NUMERIC](18,0) DEFAULT 0,
  [결과08]           [NUMERIC](18,0) DEFAULT 0,
  [결과09]           [NUMERIC](18,0) DEFAULT 0,
  [결과10]           [NUMERIC](18,0) DEFAULT 0,
  [결과11]           [NUMERIC](18,0) DEFAULT 0,
  [결과12]           [NUMERIC](18,0) DEFAULT 0,
  [결과13]           [NUMERIC](18,0) DEFAULT 0,
  [결과14]           [NUMERIC](18,0) DEFAULT 0,

  [기준값1차]        [NUMERIC](18,0) DEFAULT 0,
  [기준값2차]        [NUMERIC](18,0) DEFAULT 0,
  [기준값3차]        [NUMERIC](18,0) DEFAULT 0  
) 

CREATE TABLE #성적계산(
  사원코드   VARCHAR(10)
 ,MET_NMC    NUMERIC(18,0) DEFAULT 0
 ,ETC_NMC    NUMERIC(18,0) DEFAULT 0
 ,TOT_NMC    NUMERIC(18,0) DEFAULT 0
)
/********************************************************************************
                        임시테이블 생성 (끝)
*********************************************************************************/
BEGIN

     --1.대상자 임시 저장
	 --*************************************************************************/시작
	 --1.기본 대상자
     INSERT #임시자료(사원코드,위촉일자,해촉일자,재직상세,위촉차월수,SS지원액,해촉대상자
	                  ,본부코드,본부명,지사코드,지사명,지점코드,지점명,팀코드,팀명)
     SELECT D.사원코드, ISNULL(D.위촉일자,''),ISNULL(D.해촉일자,''),ISNULL(D.재직상세,'')
	        ,dbo.UFN_GET_위촉차월수(D.사원코드, @지급년월+'01') AS 위촉차월수
			,(CASE WHEN ISNULL(A.FACT1,'') = '' THEN 0
		           ELSE CONVERT(NUMERIC(18,0),REPLACE(REPLACE(REPLACE(A.FACT1,'','0'),',',''),'/',''))
			       END) AS SS지원액

            ,(CASE WHEN (ISNULL(D.해촉일자,'') <> '' AND LEFT(D.해촉일자,6) <= @지급년월) THEN 'Y' ELSE 'N' END) AS 해촉대상자

			,B.본부, B.본부명, B.지사, B.지사명, B.지점, B.지점명, B.팀, B.팀명
       FROM 사원_수수료계산요소 A (NOLOCK)
            INNER JOIN 사원마스터 D  (NOLOCK) ON A.사원코드 = D.사원코드

            INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                      FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@지급년월) AA
	                           INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                            AND @지급년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
      WHERE A.구분코드 = '04'  --SpecialSubsidy(SpecialSubsidyAmount)
        AND D.위촉일자 <> ''
        AND D.위촉일자 BETWEEN @위촉시작년월+'01' AND @위촉종료년월+'31'
		AND (CASE WHEN @사원코드 = '' THEN '1' ELSE D.사원코드 END)
		  = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
	 --*************************************************************************/끝
	   
     --2.SSPlusPromotion 대상자 설정
	 --*************************************************************************/시작
      UPDATE AA
	  SET AA.SS프로모션대상자 = 'Y'
        FROM #임시자료 AA
	         INNER JOIN (SELECT A.사원코드
	                       FROM 사원_수수료계산요소 A (NOLOCK) 
                          WHERE A.구분코드 = '07'  --'SSPlusPromotion' 
						    AND A.Fact1 = 'Y') BB  ON AA.사원코드 = BB.사원코드
       
	 --※해당자는 4차월 평가없음.
     UPDATE A
	    SET A.위촉4차월미평가자 = 'Y'
		   ,A.평가대상자7차월 = 'Y'
       FROM #임시자료 A
	  WHERE A.SS프로모션대상자 = 'Y' 
	    AND LEFT(A.위촉일자,6) BETWEEN '201808' AND '201912' --고정값
	  --*************************************************************************/끝
	  
	 /****************************************************************************
                    20.지급년월 기준 인사수수료 임시저장 (시작)
     SpecialSubsidy(HR00004) 인경우 : SpecialSubsidyPlus(HR00005) 포함
	 *****************************************************************************/
	 --1.지급년월 기준 수당금액 저장(+금액만)
	 SELECT A.사원코드
	        ,SUM(CASE WHEN A.수수료코드 = 'HR00004' THEN A.확정금액 ELSE 0 END) AS SS금액
			,SUM(CASE WHEN A.수수료코드 = 'HR00005' THEN A.확정금액 ELSE 0 END) AS SSPLUS금액
       INTO #인사수수료
	   FROM Pay_지급수수료_인사 A
	        INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드
	  WHERE A.지급년월 <= @지급년월
	    AND A.수수료코드 IN ('HR00004','HR00005')
		AND A.확정금액 > 0
      GROUP BY A.사원코드

     --2.지급년월 수당 마감시 결과값으로 반영함
	 --마감과 상관없이 총지급액 반영
     --IF @마감여부 = 'Y'
     --BEGIN
        UPDATE A
           SET A.지급액     = ISNULL(B.SS금액,0)
		      ,A.SSPLUS금액 = ISNULL(B.SSPLUS금액,0)
	          ,A.지급대상자 = 'Y'
          FROM #임시자료 A
	  	       INNER JOIN #인사수수료 B ON A.사원코드 = B.사원코드
	 --END  

	 --3.지급년월 기준 환수금액 저장
	 ------------------------------------------------------//시작
	 SELECT A.사원코드,A.지급년월
	        ,SUM(CASE WHEN A.수수료코드 = 'HR00004' THEN A.확정금액 ELSE 0 END) AS SS금액
			,SUM(CASE WHEN A.수수료코드 = 'HR00005' THEN A.확정금액 ELSE 0 END) AS SSPLUS금액
			,ROW_NUMBER() OVER (PARTITION BY A.사원코드 ORDER BY A.사원코드,A.지급년월) AS 순번
       INTO #환수수수료
	   FROM Pay_지급수수료_인사 A
	        INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드
	  WHERE A.지급년월 <= @지급년월
	    AND A.수수료코드 IN ('HR00004','HR00005')
		AND A.확정금액 < 0
      GROUP BY A.사원코드,A.지급년월
	 ------------------------------------------------------//시작
	 /****************************************************************************
                    20.지급년월 기준 인사수수료 임시저장 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                    30.평가차월 설정 (시작)
	 *****************************************************************************/
	 --위촉4차월(7차월) : 평가년월,  위촉14차월 : 환수평가년월 설정
	 UPDATE A
	    SET A.평가년월 = (CASE WHEN A.위촉4차월미평가자 = 'N' 
		                       THEN CONVERT(VARCHAR(6),DATEADD(M, +3, A.위촉일자),112)  --위촉4차월때 평가대상자
							   ELSE CONVERT(VARCHAR(6),DATEADD(M, +6, A.위촉일자),112)  --위촉7차월때 평가대상자
							   END)
           ,A.환수평가년월 = CONVERT(VARCHAR(6),DATEADD(M, +13, A.위촉일자),112)
	   FROM #임시자료 A

     --2.검색조건에 맞지 않는 자료 삭제
	 DELETE FROM #임시자료 WHERE NOT(환수평가년월 BETWEEN @환수평가시작년월 AND @환수평가종료년월);
	 /****************************************************************************
                    30.평가차월 설정 (끝)
	 *****************************************************************************/	 

	 /****************************************************************************
                    39.기준값(목표액) 설정 (시작)
     --평가차월과 상관없이 보여줌
	 *****************************************************************************/
	 --1~6차월 평가기준값, 7 ~ 13차월 평가기준값, 14차월 이상 평가기준값 구해기 위해서  FUNCTION 변경사용함
	 --기존(UFN_GET_SpecialSubsidy_차월평가조회_업적현황) --> 변경(UFN_GET_SpecialSubsidy_차월평가조회_업적현황)
     UPDATE A
        SET --A.기준값    = (SELECT 기준값 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
		    A.기준값1차 = (SELECT 기준값 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액, 1,'HR00004',A.SS프로모션대상자,'1차기준값'))   --※위촉차월수 =  1 고정
		   ,A.기준값2차 = (SELECT 기준값 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액, 7,'HR00004',A.SS프로모션대상자,'2차기준값'))   --※위촉차월수 =  7 고정
		   ,A.기준값3차 = (SELECT 기준값 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,14,'HR00004',A.SS프로모션대상자,'3차기준값'))   --※위촉차월수 = 14 고정
       FROM #임시자료 A
	 -- WHERE A.해촉대상자 <> 'Y'
	 /****************************************************************************
                    39.기준값(목표액) 설정 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                    40.위촉 4차월 평가 설정 (시작)
	 *****************************************************************************/
	 --1.[1차목표값] 위촉 1,2,3차월 : (위촉 1차월 ~ 3차월) 평가 -> 달성업적 누적값 조회
     UPDATE A
        SET A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
		AND A.위촉차월수 IN (1,2,3)
		AND 위촉4차월미평가자 <> 'Y'  --※해당자는 4차월 평가없음.

	 --1.위촉 4차월 : (위촉 1차월 ~ 3차월) 평가
     UPDATE A
        SET A.평가결과 = (SELECT 평가결과 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
		 --  ,A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
		AND A.위촉차월수 = 4
		AND 위촉4차월미평가자 <> 'Y'  --※해당자는 4차월 평가없음.
     /*		
     IF @마감여부 = 'N'
     BEGIN
	    --2.위촉 4차월 평가달성자  : SS프로모션대상자 (SS지원액 * 3개월 당월 선지급), SS프로모션 미대상자 (SS지원액 당월지급)
        UPDATE A
           SET A.지급대상자 = 'Y'
	          ,A.SS총지원액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','지급')
			  --,A.지급액 = (CASE WHEN SS프로모션대상자 = 'Y' THEN ROUND(A.SS지원액 * 3,0,1) ELSE A.SS지원액 END)
          FROM #임시자료 A
	     WHERE A.해촉대상자 <> 'Y'
	       AND A.위촉차월수 = 4
	       AND A.평가결과 = 'Y'
	  */	  
		                   /*  
	                     --3.위촉 4차월 평가달성자 중 (위촉 5 ~ 6 차월)은  전월 지급액 지급
                         UPDATE A
                            SET A.지급액 = ISNULL(B.확정금액,0)
	                           ,A.지급대상자 = 'Y'
                           FROM #임시자료 A
	  	                      INNER JOIN Pay_지급수수료_인사 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.수수료코드 = 'HR00004'  --SpecialSubsidy(HR00004)
	  	                                                             AND B.지급년월 = @이전지급년월 AND B.확정금액 > 0
	                      WHERE A.해촉대상자 <> 'Y'
	                        AND A.위촉차월수 IN (5,6)
	                        AND A.SS프로모션대상자 <> 'Y'
	                        AND (A.SS총지원액 < A.SS지원액 * 6)  --(이미 총액을 모두 받았으면... 제외)
		                    */
     --END
	 /****************************************************************************
                    40.위촉 4차월 평가 설정 (끝)
	 *****************************************************************************/


	 /****************************************************************************
                    41.위촉 7차월 평가 설정 (시작)
     --  SS프로모션대상자 (SS지원액 * 3개월 당월 선지급), SS프로모션 미대상자 (SS지원액 당월지급)
	 *****************************************************************************/
	 --1.총지급액 조회 : SpecialSubsidyAmount * 6회
     UPDATE A
        SET A.SS총지원액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','지급')
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
	    AND A.위촉차월수 = 7
		   
	 --2.SS총지급액 < (SS지원액 * 6회) 작으면  4차평가 미달자임.
     UPDATE A
        SET A.평가대상자7차월 = 'Y'
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
	    AND A.평가대상자7차월 <> 'Y'
	    AND A.위촉차월수 = 7
		AND (A.SS총지원액 < A.SS지원액 * 6)

	 --3.[위촉 4차월 미달성자] + [SS+ : 7차월 대상자]에 대한 평가
     UPDATE A
        SET A.평가결과 = (SELECT 평가결과 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
	       --,A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
	    AND A.위촉차월수 = 7
		AND A.평가대상자7차월 = 'Y'

     /*
	 --3-1.[2차목표값] 위촉 5,6 차월 : (위촉 5차월 ~ 6차월) 평가 -> 달성업적 누적값 조회
     UPDATE A
        SET A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
	    AND A.위촉차월수 IN (5,6,7)
		AND A.평가대상자7차월 <> 'Y'
     */

	 /*			
     IF @마감여부 = 'N'
     BEGIN
	      --4.위촉 7차월 평가달성자 : 미지급분 일시 지급
	      --------------------------------------------------------------//시작
	      --미지급분 일시 지급
           UPDATE A
              SET A.지급액 = (A.SS지원액 * 6) - A.SS총지원액
		         ,A.지급대상자 = 'Y'
             FROM #임시자료 A
	        WHERE A.해촉대상자 <> 'Y'
		      AND A.위촉차월수 = 7		   
		      AND A.평가대상자7차월 = 'Y'
		      AND A.평가결과 = 'Y'
	      
           --잘못 계산된 값인 경우 0처리
           UPDATE A
              SET A.지급액 = 0
		         ,A.지급대상자 = 'N'
             FROM #임시자료 A
	        WHERE A.해촉대상자 <> 'Y'
		      AND A.위촉차월수 = 7		   
		      AND A.평가대상자7차월 = 'Y'
		      AND A.평가결과 = 'Y'
		      AND A.지급대상자 = 'Y'
		      AND A.지급액 < 0
	      --------------------------------------------------------------//끝
     END
	 */
	 /****************************************************************************
                    41.위촉 7차월 평가 설정 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                    42.위촉 14차월 평가 설정 (시작)
	 *****************************************************************************/
	 /*
	 --1.[3차목표값] 위촉 8 ~ 13차월 : (위촉 8차월 ~ 13차월) 평가 -> 달성업적 누적값 조회
     UPDATE A
        SET A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
		AND A.위촉차월수 IN (8,9,10,11,12,13)
	*/

	 /*
	 --1.위촉 14차월 : (위촉 1차월 ~ 3차월) 평가
     UPDATE A
        SET A.평가결과 = (SELECT 평가결과 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
		   --,A.유효업적 = (SELECT 총NMC    FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))        
       FROM #임시자료 A
	  WHERE A.해촉대상자 <> 'Y'
		AND A.위촉차월수 = 14
     */

     --환수금액_14차월평가시
	 --2.미달성자중에서 유효업적 100% 미만시 [기지급액] 100% 환수 (1/12씩 분할환수(14 ~ 25차월))
	 --위촉차월수 = 14 고정
     UPDATE A
        SET A.환수금액_14차월평가시 = (SELECT 지급액 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,14,'HR00004',A.SS프로모션대상자,'14차월평가'))
       FROM #임시자료 A
      WHERE A.위촉차월수 >= 14
		     
     /*
     IF @마감여부 = 'N'
     BEGIN
	      --2.미달성자중에서 유효업적 100% 미만시 [기지급액] 100% 환수 (1/12씩 분할환수(14 ~ 25차월))
          UPDATE A
             SET A.지급액 = (SELECT 지급액 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
		        ,A.지급대상자 = 'Y'
            FROM #임시자료 A
	       WHERE A.해촉대상자 <> 'Y'
		     AND A.위촉차월수 = 14
		     AND A.평가결과 = 'N'

	      --3.미달성자중에서 유효업적 100% 미만시 [기지급액] 100% 환수 (1/12씩 분할환수(14 ~ 25차월))
          UPDATE A
             SET A.지급액 = (SELECT 지급액 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
		        ,A.지급대상자 = 'Y'
            FROM #임시자료 A
	       WHERE A.해촉대상자 <> 'Y'
		     AND A.위촉차월수 BETWEEN 15 AND 25

	      --6.위촉 14차월 평가 달성자 : 미지급분 일시 지급
	      ---------------------------------------------------------------------------/시작
	      --1.총지급액 조회 : SpecialSubsidyAmount * 6회
           UPDATE A
              SET A.SS총지원액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','지급')
             FROM #임시자료 A
	        WHERE A.해촉대상자 <> 'Y'
		      AND A.위촉차월수 = 14
		      AND A.평가결과 = 'Y'
	      
	      --2.미지급분 일시 지급
           UPDATE A
              SET A.지급액 = (A.SS지원액 * 6) - A.SS총지원액
		         ,A.지급대상자 = 'Y'
             FROM #임시자료 A
	        WHERE A.해촉대상자 <> 'Y'
		      AND A.위촉차월수 = 14
		      AND A.평가결과 = 'Y'
		      AND (A.SS총지원액 < A.SS지원액 * 6)
	      
           --3.잘못 계산된 값인 경우 0처리
           UPDATE A
              SET A.지급액 = 0
		         ,A.지급대상자 = 'N'
             FROM #임시자료 A
	        WHERE A.해촉대상자 <> 'Y'
		      AND A.위촉차월수 = 14
		      AND A.평가결과 = 'Y'
		      AND A.지급액 < 0
	      ---------------------------------------------------------------------------/끝
	 END
	 */
	 /****************************************************************************
                    42.위촉 14차월 평가 설정 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                          50.해촉자 계산 (시작)
	 *****************************************************************************/
 	 --9.해촉자 환수
	 --*************************************************************************/시작
	 /*
     IF @마감여부 = 'N'
     BEGIN
	      --9-1.12차월 이내 해촉시 구지급액 100% 환수
          UPDATE A
             SET A.지급액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','환수')
	            ,A.지급대상자 = 'Y'
	            ,A.해촉자반영 = 'Y'
            FROM #임시자료 A
	       WHERE A.해촉대상자 = 'Y'
	         AND LEFT(A.해촉일자,6) = @지급년월
	         AND A.위촉차월수 <= 12
	         AND A.SS프로모션대상자 <> 'Y'

	     --9-2.[SpecialSubsidyPlus] 대상자 24차월 이내 해촉시 구지급액 100% 환수
          UPDATE A
             SET A.지급액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','환수')
	            ,A.지급대상자 = 'Y'
	            ,A.해촉자반영 = 'Y'
            FROM #임시자료 A
	       WHERE A.해촉대상자 = 'Y'
	         AND LEFT(A.해촉일자,6) = @지급년월
	         AND A.위촉차월수 <= 24
	         AND A.SS프로모션대상자 = 'Y'
	  
	      --9-3.유효업적 미달로 환수 진행중 [14 ~ 25차월] 해촉시 당월 일시 환수
	      --    14차월 당시 평가결과 조회
          UPDATE A
             SET A.평가결과 = (SELECT 평가결과 FROM dbo.UFN_GET_SpecialSubsidy_차월평가조회_업적현황(@지급년월,A.사원코드,A.위촉일자,A.SS지원액,A.위촉차월수,'HR00004',A.SS프로모션대상자,''))
            FROM #임시자료 A
	       WHERE A.해촉대상자 = 'Y'		   
	         AND LEFT(A.해촉일자,6) = @지급년월
	         AND A.위촉차월수 BETWEEN 14 AND 25
	         AND A.해촉자반영 <> 'Y'

	      --9-3.유효업적 미달로 환수 진행중 [14 ~ 25차월] 해촉시 당월 일시 환수 -> 구지급액 100% 환수
          UPDATE A
             SET A.지급액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','환수')
	            ,A.지급대상자 = 'Y'
	            ,A.해촉자반영 = 'Y'
            FROM #임시자료 A
	       WHERE A.해촉대상자 = 'Y'
	         AND LEFT(A.해촉일자,6) = @지급년월
	         AND A.위촉차월수 BETWEEN 14 AND 25
	         AND A.평가결과 = 'N'
	         AND A.해촉자반영 <> 'Y'
     END 
	 */
     --*************************************************************************/끝
	 
	 --10.SpecialSubsidy 수당 지급후 환수 대상자이지만 사원정보(SpecialSubsidy) 없는 사람들 환수하기 위함.
	 --*************************************************************************/시작	
	 /* 
     IF @마감여부 = 'N'
     BEGIN
	      --1.사원정보 없지만 환수대상자 저장
	      SELECT A.사원코드, A.확정금액 AS 이전환수금액, CONVERT(NUMERIC(18,0),0) AS SS총지원액, CONVERT(NUMERIC(18,0),0) AS 지급액,
	             'N' AS 지급대상자,
	             ISNULL(D.해촉일자,'') AS 해촉일자,
	             (CASE WHEN (ISNULL(D.해촉일자,'') <> '' AND LEFT(D.해촉일자,6) <= @지급년월) THEN 'Y' ELSE 'N' END) AS 해촉대상자
	        INTO #추가환수대상자
            FROM Pay_지급수수료_인사 A (NOLOCK)
		         LEFT OUTER JOIN  #임시자료 B  ON A.사원코드 = B.사원코드 
		   	     LEFT OUTER JOIN  사원마스터 D (NOLOCK) ON A.사원코드 = D.사원코드 
          WHERE A.지급년월 = @이전지급년월
	        AND A.수수료코드 = 'HR00004'  --SpecialSubsidy(HR00004)
	        AND A.확정금액 < 0
	        AND B.사원코드 IS NULL
     
	      --2.총지원액 = 0 아니면 이전자료 환수금액 반영
          UPDATE A
             SET A.SS총지원액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','지급')
            FROM #추가환수대상자 A
	       WHERE A.해촉대상자 <> 'Y'

	      --3.해촉자 환수금액
          UPDATE A
             SET A.지급액 = dbo.UFN_GET_SpecialSubsidy총금액조회(A.사원코드,@지급년월,'HR00004','환수')
		        ,A.지급대상자 = 'Y'
            FROM #추가환수대상자 A
	       WHERE A.해촉대상자 = 'Y'
		     AND LEFT(A.해촉일자,6) = @지급년월

          --4.환수자료
          UPDATE A
             SET A.지급액 = A.이전환수금액
		        ,A.지급대상자 = 'Y'
           FROM #추가환수대상자 A
          WHERE SS총지원액 > 0
		    AND 이전환수금액 < 0
		    AND 해촉대상자 <> 'Y'

          DROP TABLE #추가환수대상자;	   
     END
	 */	 
	 --*************************************************************************/끝
	 /****************************************************************************
                          50.해촉자 계산 (끝)
	 *****************************************************************************/


	 /****************************************************************************
                          55.평가차월에 따른 년월 계산 (시작)
	 *****************************************************************************/
	 --1.평가1차월에 대한 시작/종료년월 설정
	 UPDATE #임시자료
	    SET 평가종료년월_1차 = CONVERT(VARCHAR(6),(DATEADD(M, 2, LEFT(위촉일자,6)+'01')),112)
	  WHERE 위촉차월수 <= 3
	 
	 --2.평가2차월에 대한 시작/종료년월 설정
	 UPDATE #임시자료
	    SET 평가종료년월_1차 = CONVERT(VARCHAR(6),(DATEADD(M, 2, LEFT(위촉일자,6)+'01')),112)
		   ,평가종료년월_2차 = CONVERT(VARCHAR(6),(DATEADD(M, 5, LEFT(위촉일자,6)+'01')),112)
	  WHERE 위촉차월수 IN (4,5,6,7)

	 --3.평가3차월에 대한 시작/종료년월 설정
	 UPDATE #임시자료
	    SET 평가종료년월_1차 = CONVERT(VARCHAR(6),(DATEADD(M, 2, LEFT(위촉일자,6)+'01')),112)
		   ,평가종료년월_2차 = CONVERT(VARCHAR(6),(DATEADD(M, 5, LEFT(위촉일자,6)+'01')),112)
		   ,평가종료년월_3차 = CONVERT(VARCHAR(6),(DATEADD(M, 11, LEFT(위촉일자,6)+'01')),112)
	  WHERE 위촉차월수 >= 8

    --4.평가종료년월이 지급년월 클 경우에는 지급년월까지만 조회
    UPDATE #임시자료 SET 평가종료년월_1차 = @지급년월 WHERE 평가종료년월_1차 > @지급년월;
	UPDATE #임시자료 SET 평가종료년월_2차 = @지급년월 WHERE 평가종료년월_2차 > @지급년월;
	UPDATE #임시자료 SET 평가종료년월_3차 = @지급년월 WHERE 평가종료년월_3차 > @지급년월;	
	 /****************************************************************************
                          55.평가차월에 따른 년월 계산 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                          60.(1~14) 차월 성적계산 (시작)
	 *****************************************************************************/
	 --1.1차 성적저장
	 INSERT #성적계산 (사원코드, MET_NMC, ETC_NMC, TOT_NMC)
     SELECT A.사원코드
	        ,SUM((CASE WHEN A.보험사코드 = 'ISR112'  THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS MET_NMC
			,SUM((CASE WHEN A.보험사코드 <> 'ISR112' THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS ETC_NMC
	        ,SUM(ISNULL(A.성적이월NMC,0)) AS TOT_NMC
       FROM 계약_유지율_보험사별 A (NOLOCK) 
	        INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
			INNER JOIN #임시자료 C ON A.사원코드 = C.사원코드
			                      AND A.산출년월 BETWEEN LEFT(C.위촉일자,6) AND C.평가종료년월_1차
      GROUP BY A.사원코드

	 --2.차월수별 저장
	 UPDATE A
	    SET A.MET_NMC1차  = B.MET_NMC
		   ,A.ETC_NMC1차  = B.ETC_NMC
		   ,A.유효업적1차 = B.TOT_NMC
	   FROM #임시자료 A
		    INNER JOIN #성적계산 B ON A.사원코드 = B.사원코드
     
	 TRUNCATE TABLE #성적계산;

	 --3.2차 성적저장
	 INSERT #성적계산 (사원코드, MET_NMC, ETC_NMC, TOT_NMC)
     SELECT A.사원코드
	        ,SUM((CASE WHEN A.보험사코드 = 'ISR112'  THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS MET_NMC
			,SUM((CASE WHEN A.보험사코드 <> 'ISR112' THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS ETC_NMC
	        ,SUM(ISNULL(A.성적이월NMC,0)) AS TOT_NMC
       FROM 계약_유지율_보험사별 A (NOLOCK) 
	        INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
			INNER JOIN #임시자료 C ON A.사원코드 = C.사원코드
			                      AND A.산출년월 BETWEEN LEFT(C.위촉일자,6) AND C.평가종료년월_2차
      WHERE ISNULL(C.평가종료년월_2차,'') <> ''
      GROUP BY A.사원코드

	 --4.차월수별 저장
	 UPDATE A
	    SET A.MET_NMC2차  = B.MET_NMC
		   ,A.ETC_NMC2차  = B.ETC_NMC
		   ,A.유효업적2차 = B.TOT_NMC
	   FROM #임시자료 A
		    INNER JOIN #성적계산 B ON A.사원코드 = B.사원코드
				 
	 TRUNCATE TABLE #성적계산;

	 --5.2차 성적저장
	 INSERT #성적계산 (사원코드, MET_NMC, ETC_NMC, TOT_NMC)
     SELECT A.사원코드
	        ,SUM((CASE WHEN A.보험사코드 = 'ISR112'  THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS MET_NMC
			,SUM((CASE WHEN A.보험사코드 <> 'ISR112' THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS ETC_NMC
	        ,SUM(ISNULL(A.성적이월NMC,0)) AS TOT_NMC
       FROM 계약_유지율_보험사별 A (NOLOCK) 
	        INNER JOIN SY_HRCODE B (NOLOCK) ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
			INNER JOIN #임시자료 C ON A.사원코드 = C.사원코드
			                      AND A.산출년월 BETWEEN LEFT(C.위촉일자,6) AND C.평가종료년월_3차
      WHERE ISNULL(C.평가종료년월_3차,'') <> ''
      GROUP BY A.사원코드

	 --6.차월수별 저장
	 UPDATE A
	    SET A.MET_NMC3차  = B.MET_NMC
		   ,A.ETC_NMC3차  = B.ETC_NMC
		   ,A.유효업적3차 = B.TOT_NMC
	   FROM #임시자료 A
		    INNER JOIN #성적계산 B ON A.사원코드 = B.사원코드
			
	 DROP TABLE #성적계산;
	 /****************************************************************************
                          60.(1~14) 차월 성적계산 (끝)
	 *****************************************************************************/
	 

	 /****************************************************************************
                          61.(1~14) 차월 성적계산 (시작)
	 *****************************************************************************/
	 --1.성적저장
     SELECT A.사원코드, A.산출년월, MAX(C.위촉일자) AS 위촉일자
	        ,SUM((CASE WHEN A.보험사코드 = 'ISR112'  THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS MET_NMC
			,SUM((CASE WHEN A.보험사코드 <> 'ISR112' THEN ISNULL(A.성적이월NMC,0) ELSE 0 END)) AS ETC_NMC
	        ,SUM(ISNULL(A.성적이월NMC,0)) AS TOT_NMC
			,0 AS 차월수
	   INTO #tmp_성적계산
       FROM 계약_유지율_보험사별 A (NOLOCK) 
	        INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
			INNER JOIN #임시자료 C ON A.사원코드 = C.사원코드
			                      AND A.산출년월 BETWEEN LEFT(C.위촉일자,6) AND C.평가종료년월_3차
      --WHERE A.산출년월 BETWEEN @평가시작년월 AND @평가종료년월
	  WHERE A.산출년월 <= @평가종료년월
      GROUP BY A.사원코드, A.산출년월

	 --2.차월수별 저장
	 UPDATE #tmp_성적계산 SET 차월수 = DATEDIFF(MM, LEFT(위촉일자,6)+'01', 산출년월+'01')+1
	 
     --3.성적차월별 결과저장(메트성적)
	 INSERT #최종결과(사원코드,구분,결과01,결과02,결과03,결과04,결과05,결과06,결과07,결과08,결과09,결과10,결과11,결과12,결과13,결과14)
	 SELECT 사원코드
	       ,'21' AS 구분     --21:메트성적
	       ,SUM(CASE WHEN 차월수 =  1 THEN MET_NMC ELSE 0 END) AS 결과_01
		   ,SUM(CASE WHEN 차월수 =  2 THEN MET_NMC ELSE 0 END) AS 결과_02
		   ,SUM(CASE WHEN 차월수 =  3 THEN MET_NMC ELSE 0 END) AS 결과_03
		   ,SUM(CASE WHEN 차월수 =  4 THEN MET_NMC ELSE 0 END) AS 결과_04
		   ,SUM(CASE WHEN 차월수 =  5 THEN MET_NMC ELSE 0 END) AS 결과_05
		   ,SUM(CASE WHEN 차월수 =  6 THEN MET_NMC ELSE 0 END) AS 결과_06
		   ,SUM(CASE WHEN 차월수 =  7 THEN MET_NMC ELSE 0 END) AS 결과_07
		   ,SUM(CASE WHEN 차월수 =  8 THEN MET_NMC ELSE 0 END) AS 결과_08
		   ,SUM(CASE WHEN 차월수 =  9 THEN MET_NMC ELSE 0 END) AS 결과_09
		   ,SUM(CASE WHEN 차월수 = 10 THEN MET_NMC ELSE 0 END) AS 결과_10
	       ,SUM(CASE WHEN 차월수 = 11 THEN MET_NMC ELSE 0 END) AS 결과_11
		   ,SUM(CASE WHEN 차월수 = 12 THEN MET_NMC ELSE 0 END) AS 결과_12
		   ,SUM(CASE WHEN 차월수 = 13 THEN MET_NMC ELSE 0 END) AS 결과_13
		   ,SUM(CASE WHEN 차월수 = 14 THEN MET_NMC ELSE 0 END) AS 결과_14
	   FROM #tmp_성적계산
      WHERE 차월수 >= 1
	 GROUP BY 사원코드
	 
     --4.성적차월별 결과저장(타생보성적)
	 INSERT #최종결과(사원코드,구분,결과01,결과02,결과03,결과04,결과05,결과06,결과07,결과08,결과09,결과10,결과11,결과12,결과13,결과14)
	 SELECT 사원코드
	       ,'22' AS 구분     --22:타생보성적
	       ,SUM(CASE WHEN 차월수 =  1 THEN ETC_NMC ELSE 0 END) AS 결과_01
		   ,SUM(CASE WHEN 차월수 =  2 THEN ETC_NMC ELSE 0 END) AS 결과_02
		   ,SUM(CASE WHEN 차월수 =  3 THEN ETC_NMC ELSE 0 END) AS 결과_03
		   ,SUM(CASE WHEN 차월수 =  4 THEN ETC_NMC ELSE 0 END) AS 결과_04
		   ,SUM(CASE WHEN 차월수 =  5 THEN ETC_NMC ELSE 0 END) AS 결과_05
		   ,SUM(CASE WHEN 차월수 =  6 THEN ETC_NMC ELSE 0 END) AS 결과_06
		   ,SUM(CASE WHEN 차월수 =  7 THEN ETC_NMC ELSE 0 END) AS 결과_07
		   ,SUM(CASE WHEN 차월수 =  8 THEN ETC_NMC ELSE 0 END) AS 결과_08
		   ,SUM(CASE WHEN 차월수 =  9 THEN ETC_NMC ELSE 0 END) AS 결과_09
		   ,SUM(CASE WHEN 차월수 = 10 THEN ETC_NMC ELSE 0 END) AS 결과_10
	       ,SUM(CASE WHEN 차월수 = 11 THEN ETC_NMC ELSE 0 END) AS 결과_11
		   ,SUM(CASE WHEN 차월수 = 12 THEN ETC_NMC ELSE 0 END) AS 결과_12
		   ,SUM(CASE WHEN 차월수 = 13 THEN ETC_NMC ELSE 0 END) AS 결과_13
		   ,SUM(CASE WHEN 차월수 = 14 THEN ETC_NMC ELSE 0 END) AS 결과_14
	  FROM #tmp_성적계산
      WHERE 차월수 >= 1
	 GROUP BY 사원코드
	 
     --5.성적차월별 결과저장(성적합계)
	 INSERT #최종결과(사원코드,구분,결과01,결과02,결과03,결과04,결과05,결과06,결과07,결과08,결과09,결과10,결과11,결과12,결과13,결과14)
	 SELECT 사원코드
	       ,'30' AS 구분     --30:성적합계
	       ,SUM(CASE WHEN 차월수 =  1 THEN TOT_NMC ELSE 0 END) AS 결과_01
		   ,SUM(CASE WHEN 차월수 =  2 THEN TOT_NMC ELSE 0 END) AS 결과_02
		   ,SUM(CASE WHEN 차월수 =  3 THEN TOT_NMC ELSE 0 END) AS 결과_03
		   ,SUM(CASE WHEN 차월수 =  4 THEN TOT_NMC ELSE 0 END) AS 결과_04
		   ,SUM(CASE WHEN 차월수 =  5 THEN TOT_NMC ELSE 0 END) AS 결과_05
		   ,SUM(CASE WHEN 차월수 =  6 THEN TOT_NMC ELSE 0 END) AS 결과_06
		   ,SUM(CASE WHEN 차월수 =  7 THEN TOT_NMC ELSE 0 END) AS 결과_07
		   ,SUM(CASE WHEN 차월수 =  8 THEN TOT_NMC ELSE 0 END) AS 결과_08
		   ,SUM(CASE WHEN 차월수 =  9 THEN TOT_NMC ELSE 0 END) AS 결과_09
		   ,SUM(CASE WHEN 차월수 = 10 THEN TOT_NMC ELSE 0 END) AS 결과_10
	       ,SUM(CASE WHEN 차월수 = 11 THEN TOT_NMC ELSE 0 END) AS 결과_11
		   ,SUM(CASE WHEN 차월수 = 12 THEN TOT_NMC ELSE 0 END) AS 결과_12
		   ,SUM(CASE WHEN 차월수 = 13 THEN TOT_NMC ELSE 0 END) AS 결과_13
		   ,SUM(CASE WHEN 차월수 = 14 THEN TOT_NMC ELSE 0 END) AS 결과_14
	  FROM #tmp_성적계산
      WHERE 차월수 >= 1
	 GROUP BY 사원코드

	 --6.성적없는 자료 저장
	 -----------------------------------------------------------------//시작
	 --1.(21:메트성적)
	 INSERT #최종결과(사원코드,구분)
	 SELECT DISTINCT A.사원코드,'21' AS 구분
	   FROM #임시자료 A
      WHERE NOT EXISTS (SELECT 'X' 
	                     FROM #최종결과 B
						WHERE A.사원코드 = B.사원코드
						  AND B.구분 = '21')

	 --2.(22:타생보성적)
	 INSERT #최종결과(사원코드,구분)
	 SELECT DISTINCT A.사원코드,'22' AS 구분
	   FROM #임시자료 A
      WHERE NOT EXISTS (SELECT 'X' 
	                     FROM #최종결과 B
						WHERE A.사원코드 = B.사원코드
						  AND B.구분 = '22')

	 --3.(30:성적합계)
	 INSERT #최종결과(사원코드,구분)
	 SELECT DISTINCT A.사원코드,'30' AS 구분
	   FROM #임시자료 A
      WHERE NOT EXISTS (SELECT 'X' 
	                     FROM #최종결과 B
						WHERE A.사원코드 = B.사원코드
						  AND B.구분 = '30')
	 -----------------------------------------------------------------//끝

	 DROP TABLE #tmp_성적계산;
	 /****************************************************************************
                          61.(1~14) 차월 성적계산 (끝)
	 *****************************************************************************/

	 /****************************************************************************
                          70. 환수금액 설정 (시작)
     40:환수년월, 50 :환수금액
	 *****************************************************************************/
	 --1.(40:환수년월) : 기본값으로 자료 저장
	 INSERT #최종결과(사원코드,구분)
	 SELECT DISTINCT A.사원코드, '40' AS 구분
	   FROM #임시자료 A
    
	 --2.(50 :환수금액) : 기본값으로 자료 저장
	 INSERT #최종결과(사원코드,구분, 지급액)
	 SELECT A.사원코드, '50' AS 구분, SUM(환수금액_14차월평가시) AS 지급액
	   FROM #임시자료 A
      GROUP BY A.사원코드
	   

	 SELECT @순번 = MAX(순번) FROM #환수수수료;
	 SET @I = 1;

	 WHILE @I <= @순번
	 BEGIN
	      SET @칼럼명 = '결과'+ RIGHT('0'+CONVERT(VARCHAR(2),@I),2);

          --1.환수년월 설정
	      SET @SQL01 =          ' UPDATE A '
		  SET @SQL01 = @SQL01 + '    SET '+@칼럼명+' = CONVERT(NUMERIC(10), B.지급년월) '
		  SET @SQL01 = @SQL01 + '   FROM #최종결과 A '
		  SET @SQL01 = @SQL01 + '        INNER JOIN #환수수수료 B ON A.사원코드 = B.사원코드 '
          SET @SQL01 = @SQL01 + '  WHERE A.구분 = ''40''  '
		  SET @SQL01 = @SQL01 + '    AND B.순번 = ' + CONVERT(VARCHAR(2),@I)

          --2.환수금액 설정
	      SET @SQL02 =          ' UPDATE A '
		  SET @SQL02 = @SQL02 + '    SET '+@칼럼명+' = B.SS금액 + B.SSPLUS금액 '
		  SET @SQL02 = @SQL02 + '   FROM #최종결과 A '
		  SET @SQL02 = @SQL02 + '        INNER JOIN #환수수수료 B ON A.사원코드 = B.사원코드 '
          SET @SQL02 = @SQL02 + '  WHERE A.구분 = ''50''  '
		  SET @SQL02 = @SQL02 + '    AND B.순번 = ' + CONVERT(VARCHAR(2),@I)

		  --3.환수년월,금액 반영
		  EXEC(@SQL01 + @SQL02);

		  SET @I = @I + 1;
	 END

	 --환수잔액(14차월 평가시 환수금액 - 매월 환수금액)
	 UPDATE A
	    SET A.기준값1차 = (A.지급액 - B.환수총액)
	   FROM #최종결과 A 
	        INNER JOIN (SELECT 사원코드, SUM(SS금액 + SSPLUS금액) AS 환수총액
			              FROM #환수수수료
						 GROUP BY 사원코드) B ON A.사원코드 = B.사원코드
       WHERE A.구분 = '50'
	    AND A.지급액 <> 0

	 DROP TABLE #환수수수료;
	 /****************************************************************************
                          70. 환수금액 설정 (끝)
	 *****************************************************************************/

   /**************************************************************************************************
	                        90.최종 결과(시작)
   --IF @수수료코드 = 'HR00004'  --SpecialSubsidy(HR00004) 인경우 : SpecialSubsidyPlus(HR00005) 포함
   --   DELETE FROM Pay_지급수수료_수수료합계 WHERE 지급년월 = @지급년월 AND 수수료코드 IN ('HR00004','HR00005') AND 작업구분 = '자동'; 
   ***************************************************************************************************/
   --0.미달업적 설정
   -------------------------------------------------------------------------------------------------------//시작
   --UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END);
   /*
   --1.위촉 4차월 : (위촉 1차월 ~ 3차월) 평가		
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 = 4
	  AND 위촉4차월미평가자 <> 'Y'  --※해당자는 4차월 평가없음.

   --1-1.[1차목표값] 위촉 1,2,3차월 : (위촉 1차월 ~ 3차월) 평가	 -> 달성업적 누적값 조회	
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 IN (1,2,3)
	  
   --2.[위촉 4차월 미달성자] + [SS+ : 7차월 대상자]에 대한 평가
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 = 7
	  AND 평가대상자7차월 = 'Y'

   --2-1.[2차목표값] 위촉 5,6차월 : (위촉 5차월 ~ 6차월) 평가	 -> 달성업적 누적값 조회	
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 IN (5,6,7)
	  AND 평가대상자7차월 <> 'Y'

   --3.위촉 14차월
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 = 14

   --3-1.[3차목표값] 위촉 8 ~ 13차월 : (위촉 8차월 ~ 13차월) 평가	 -> 달성업적 누적값 조회	
   UPDATE #임시자료 SET 미달업적 = (CASE WHEN (기준값 - 유효업적) > 0 THEN (기준값 - 유효업적) ELSE 0 END) 
    WHERE 위촉차월수 IN (8,9,10,11,12,13)
	*/
   -------------------------------------------------------------------------------------------------------//끝

   --1.[S/S] 기본값 저장
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'10' AS 구분     --10 : 기본값(S/S)
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,지급액
		 ,SS지원액
		 ,SS총지원액
		 ,평가년월,환수평가년월
		 ,0 AS 기준값       --,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 기준값   END) AS 기준값
		 ,0 AS 유효업적     --,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 유효업적 END) AS 유효업적
		 ,0 AS 미달업적     --,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 미달업적 END) AS 미달업적
		
		 --구분값(10) : 책임업적(기준값)
		 ,기준값1차 AS 기준값1차--,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 기준값1차   END) AS 기준값1차
		 ,기준값2차 AS 기준값2차--,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 기준값2차   END) AS 기준값2차
		 ,기준값3차 AS 기준값3차--,(CASE WHEN SS프로모션대상자 = 'Y' THEN 0 ELSE 기준값3차   END) AS 기준값3차
   FROM #임시자료 
   
   --2.[S/S+] 기본값 저장
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'11' AS 구분     --11 : (S/S+)
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,(CASE WHEN SS프로모션대상자 = 'Y' THEN SSPLUS금액     ELSE 0 END) AS 지급액
		 ,(CASE WHEN SS프로모션대상자 = 'Y' THEN SS지원액       ELSE 0 END) AS SS지원액
		 ,(CASE WHEN SS프로모션대상자 = 'Y' THEN SSPLUS총지원액 ELSE 0 END) AS SS총지원액
		 ,평가년월,환수평가년월
		 
		 ,기준값    AS 기준값     --,(CASE WHEN SS프로모션대상자 = 'N'  THEN 0 ELSE 기준값    END) AS 기준값
		 ,유효업적  AS 유효업적   --,(CASE WHEN SS프로모션대상자 = 'N'  THEN 0 ELSE 유효업적  END) AS 유효업적
		 ,미달업적  AS 미달업적   --,(CASE WHEN SS프로모션대상자 = 'N'  THEN 0 ELSE 미달업적  END) AS 미달업적
		 		 
		 --구분값(11) : 기준값  -> 유효업적
		 ,유효업적1차 AS 기준값1차--,(CASE WHEN SS프로모션대상자 = 'N' THEN 0 ELSE 기준값1차   END) AS 기준값1차
		 ,유효업적2차 AS 기준값2차--,(CASE WHEN SS프로모션대상자 = 'N' THEN 0 ELSE 기준값2차   END) AS 기준값2차
		 ,유효업적3차 AS 기준값3차--,(CASE WHEN SS프로모션대상자 = 'N' THEN 0 ELSE 기준값3차   END) AS 기준값3차
   FROM #임시자료 


   --3.[S/S, S/S+]  미달업적 = 책임업적 - 유효업적
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'15' AS 구분     --15 : 미달업적 = 책임업적 - 유효업적
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,0 AS 지급액
		 ,0 AS SS지원액
		 ,0 AS SS총지원액
		 ,평가년월,환수평가년월
		 ,0 AS 기준값
		 ,0 AS 유효업적
		 ,0 AS 미달업적
				 		 
		 --구분값(15) : 미달업적 = 책임업적 - 유효업적
		 ,(CASE WHEN ISNULL(평가종료년월_1차,'') = ''  THEN 0
		        ELSE (CASE WHEN (유효업적1차 - 기준값1차) > 0 THEN 0 ELSE (유효업적1차 - 기준값1차) END) 
				END) AS 기준값1차
		 ,(CASE WHEN ISNULL(평가종료년월_2차,'') = ''  THEN 0
		         ELSE (CASE WHEN (유효업적2차 - 기준값2차) > 0 THEN 0 ELSE (유효업적2차 - 기준값2차) END) 
				 END) AS 기준값2차
         ,(CASE WHEN ISNULL(평가종료년월_3차,'') = ''  THEN 0
		        ELSE (CASE WHEN (유효업적3차 - 기준값3차) > 0 THEN 0 ELSE (유효업적3차 - 기준값3차) END) 
				END) AS 기준값3차
   FROM #임시자료 


   --4.메트 NMC 유효업적(1,2,3차)
   UPDATE A
      SET A.기준값1차 = MET_NMC1차
	     ,A.기준값2차 = MET_NMC2차
		 ,A.기준값3차 =	MET_NMC3차
	 FROM #최종결과 A
	      INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드
    WHERE A.구분 = '21'

	/*
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적                  
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'21' AS 구분     --메트 NMC 유효업적
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,0 AS 지급액
		 ,0 AS SS지원액
		 ,0 AS SS총지원액
		 ,평가년월,환수평가년월
		 ,0 AS 기준값
		 ,0 AS 유효업적
		 ,0 AS 미달업적
				 		 
		 --구분값(21) : 메트 NMC 유효업적
		 ,MET_NMC1차 AS 기준값1차
		 ,MET_NMC2차 AS 기준값2차
		 ,MET_NMC3차 AS 기준값3차
   FROM #임시자료 
   */

   --5.타생보 NMC 유효업적(1,2,3차)
   UPDATE A
      SET A.기준값1차 = ETC_NMC1차
	     ,A.기준값2차 = ETC_NMC2차
		 ,A.기준값3차 =	ETC_NMC3차
	 FROM #최종결과 A
	      INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드
    WHERE A.구분 = '22'
/*
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적                  
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'22' AS 구분     --타생보 NMC 유효업적
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,0 AS 지급액
		 ,0 AS SS지원액
		 ,0 AS SS총지원액
		 ,평가년월,환수평가년월
		 ,0 AS 기준값
		 ,0 AS 유효업적
		 ,0 AS 미달업적
				 		 
		 --구분값(22) : 타생보 NMC 유효업적
		 ,ETC_NMC1차 AS 기준값1차
		 ,ETC_NMC2차 AS 기준값2차
		 ,ETC_NMC3차 AS 기준값3차
   FROM #임시자료 
   */

   --6.합계(메트+타생보) NMC 유효업적(1,2,3차)
   UPDATE A
      SET A.기준값1차 = 유효업적1차
	     ,A.기준값2차 = 유효업적2차
		 ,A.기준값3차 =	유효업적3차
	 FROM #최종결과 A
	      INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드
    WHERE A.구분 = '30'

	/*
   INSERT #최종결과(사원코드,구분,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
                   ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자,지급액,SS지원액,SS총지원액
                   ,평가년월,환수평가년월,기준값,유효업적,미달업적                  
				   ,기준값1차,기준값2차,기준값3차)
   SELECT 사원코드
	     ,'30' AS 구분     --(메트+타생보) NMC 유효업적
		 ,위촉일자,해촉일자,재직상세,위촉차월수,해촉차월수,해촉대상자
		 ,SS프로모션대상자,평가대상자7차월,위촉4차월미평가자
		 ,0 AS 지급액
		 ,0 AS SS지원액
		 ,0 AS SS총지원액
		 ,평가년월,환수평가년월
		 ,0 AS 기준값
		 ,0 AS 유효업적
		 ,0 AS 미달업적
				 		 
		 --구분값(30) : (메트+타생보) NMC 유효업적
		 ,유효업적1차 AS 기준값1차
		 ,유효업적2차 AS 기준값2차
		 ,유효업적3차 AS 기준값3차
   FROM #임시자료 
   */

   --9.기본정보 반영
   UPDATE A
      SET A.위촉일자           = B.위촉일자
	     ,A.해촉일자           = B.해촉일자
		 ,A.재직상세           = B.재직상세
		 ,A.위촉차월수         = B.위촉차월수
		 ,A.해촉차월수         = B.해촉차월수
		 ,A.해촉대상자         = B.해촉대상자
         ,A.SS프로모션대상자   = B.SS프로모션대상자
		 ,A.평가대상자7차월    = B.평가대상자7차월
		 ,A.위촉4차월미평가자  = B.위촉4차월미평가자
		 --,A.지급액             = B.지급액
		 --,A.SS지원액           = B.SS지원액
		 --,A.SS총지원액         = B.SS총지원액
         ,A.평가년월           = B.평가년월
		 ,A.환수평가년월       = B.환수평가년월
		 --,A.기준값             = B.기준값
		 --,A.유효업적           = B.유효업적
		 --,A.미달업적           = B.미달업적
        
		 ,A.본부코드       = ISNULL(B.본부코드,'')
		 ,A.본부명         = ISNULL(B.본부명,'')
		 ,A.지사코드       = ISNULL(B.지사코드,'')
		 ,A.지사명         = ISNULL(B.지사명,'')
		 ,A.지점코드       = ISNULL(B.지점코드,'')
		 ,A.지점명         = ISNULL(B.지점명,'')
		 ,A.팀코드         = ISNULL(B.팀코드,'')
		 ,A.팀명           = ISNULL(B.팀명,'')
	 FROM #최종결과 A
	      INNER JOIN #임시자료 B ON A.사원코드 = B.사원코드	
   -- WHERE A.구분 NOT IN ('10','11','15')

   --결과 조회
   SELECT A.*, M.사원명
	 FROM #최종결과 A
	 INNER JOIN 사원마스터 M ON A.사원코드 = M.사원코드
    ORDER BY A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.사원코드,A.구분
     
   DROP TABLE #임시자료;
   DROP TABLE #최종결과;
END



