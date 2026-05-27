

/***************************************************************
-- 작성일	:	2019.03.19
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                MP Allowance 조회 화면 : (PayMpAllowance.xfdl) 

-- 변경이력	: 
-- 참고사항	: 인명별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_인명별조회항목)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_MPALLOWANCE조회

-- EXEC P_지급수수료_MPALLOWANCE조회 '201811','0000000001','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_MPALLOWANCE조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  --@구분             VARCHAR(10) = '',  --전체(A), 지급,해촉당월환수(10), 적립(20), 적립지급(30)
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드        VARCHAR(10) = 'MT00017'  --MP Allowance (MT00017)
	   ,@보험사코드        VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@업적년월          VARCHAR(6) = ''
	   ,@이전업적년월      VARCHAR(6) = ''
	   ,@업적년월말일자    VARCHAR(8) = ''
	   ,@평가차월시작년월  VARCHAR(6) = ''
	   ,@평가차월종료년월  VARCHAR(6) = ''
	   ,@3개월평균NMC      NUMERIC(10,0) = 2500000  --2,500,000
	   ;

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   --평가차월 시작년월(-3달)/종료년월(-1달)
   SELECT @평가차월시작년월 = CONVERT(VARCHAR(6),(DATEADD(M, -2, LEFT(@업적년월,6)+'01')),112)
   SELECT @평가차월종료년월 = @업적년월

   --IF @구분 IN ('','undefined','A') SET @구분 = '';

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,	
 	[수수료코드]      [VARCHAR](10) NULL,
 	[사원코드]        [VARCHAR](10) NULL,  --Mentor
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,  --Mentee
	[보험사코드]      [VARCHAR](10) NULL, 	
	[구분]            [VARCHAR](50) NULL, 	
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,	
 	[지급율]          [FLOAT] DEFAULT 0,
 	[비고]            [VARCHAR](100) NULL,
		
	[위촉일자]        [VARCHAR](8) NULL,
	[해촉일자]        [VARCHAR](8) NULL,    --사원 해촉일자
	[위촉차월수]      [INT] DEFAULT 0,	
	[해촉차월수]      [INT] DEFAULT 0,
	[직급코드]        [VARCHAR](10) NULL,
	[직책코드]        [VARCHAR](10) NULL,
	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,

	--SP별 추가되는 항목
    [하위적용시작년월]      [varchar](6) NULL,
    [하위적용종료년월]      [varchar](6) NULL,
	[직책차월수]            [INT] DEFAULT 0,
	[MP발령년월]            [VARCHAR](6) NULL,
	[해촉대상자]            [VARCHAR](1) DEFAULT 'N',
	[MP정착지원금대상자]    [VARCHAR](1) DEFAULT 'N',
	[직책변경일자]          [VARCHAR](10) NULL,
    [위촉3차월시작년월]     [varchar](6) NULL,
    [위촉3차월시점재적수]   [INT] DEFAULT 0,   --MP위촉3차월시점재적수
    [목표달성인원수]        [INT] DEFAULT 0,   --직전 3개월 평균NMC >= 2.5백만 인원수
    [재적대비달성율]        [FLOAT] DEFAULT 0,
	[총정착지원금]          [NUMERIC](18, 0) DEFAULT 0,	
	[당월정착지원금환수액]  [NUMERIC](18, 0) DEFAULT 0
 )
 
CREATE TABLE #임시_수수료내역(
  [사원코드]                 [varchar](10) NULL,
  [MP사원코드]               [varchar](10) NULL,
  [점포코드]                 [varchar](10) NULL,
  [지점코드]                 [varchar](10) NULL,
  [팀코드]                   [varchar](10) NULL,
  [보험사코드]               [varchar](10) NULL,
  [초회환산P]                [numeric](18, 0) DEFAULT 0,  
  [성적이월NMC]              [numeric](18, 0) DEFAULT 0, 
  [위촉일자]                 [VARCHAR](8) NULL,
  [해촉일자]                 [VARCHAR](8) NULL,    --사원 해촉일자
  [퇴직일자]                 [VARCHAR](8) NULL,  
  [수수료코드]               [VARCHAR](10) NULL,
  [위촉차월수]               [INT] DEFAULT 0,
  [해촉차월수]               [INT] DEFAULT 0,
  [해촉대상자]               [VARCHAR](1) NULL,  
  [MP직책차월수]             [INT] DEFAULT 0,
  [지급대상자]               [varchar](1) NULL, 
  [평균NMC]                  [numeric](18, 0) DEFAULT 0,
  [하위적용시작년월]         [varchar](6) NULL,
  [하위적용종료년월]         [varchar](6) NULL
) 
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      1. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 지급액, 지급율, 비고, 구분,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.기여자사원코드, A.보험사코드, A.수수료명, 
          A.지급액, A.지급율, A.비고, A.구분,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명		 
     FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드   
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
	   
   --2.사원코드의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.권한코드
		 ,A.MP발령년월 = LEFT(B.시작일자,6)
		 ,A.직책변경일자 = B.시작일자+'01'
	 FROM #결과 A
	      INNER JOIN 사원_직급변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@지급년월 BETWEEN LEFT(B.시작일자,6) AND LEFT(B.종료일자,6))

   --3.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.직책차월수 = dbo.UFN_GET_직책차월수(A.사원코드,A.직책코드,@지급년월+'01')   --수당지급년월기준
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드

   --4.해촉자 설정(매월 1일/ 15일 작업)
   UPDATE #결과 SET 해촉대상자 = 'Y' FROM #결과 WHERE ISNULL(해촉일자,'') <> '' AND LEFT(해촉일자,6) <= @지급년월  --수당지급년월 기준
   
   --5.2017.07월 이전 AMP위촉자 제외한 MP/AMP 대상자 : 위촉 4 ~ 13차월에 지급(업적월 기준 3 ~ 12차월, 총 10회)
   -- 단, AMP/MP 위촉 3 ~ 12차월에 위촉된 FP에 한해 평가
   UPDATE #결과 
      SET 하위적용시작년월 = CONVERT(VARCHAR(6),(DATEADD(M, +2, LEFT(MP발령년월,6)+'01')),112)
		 ,하위적용종료년월 = CONVERT(VARCHAR(6),(DATEADD(M, +11, LEFT(MP발령년월,6)+'01')),112)
    WHERE 해촉대상자 <> 'Y'
	--  AND 직책차월수 IN (7, 14);

   --6.점포코드 설정
   UPDATE A
      SET A.점포코드 = B.직상점포코드
     FROM #결과 A
	      LEFT OUTER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      2.하위조직 [목표달성 인원수] (시작)
    ******************************************************************************************************/
   --1.사원별 NMC(MLK + 타생보) 자료 임시저장
   INSERT #임시_수수료내역(사원코드, 초회환산P, 성적이월NMC)
   SELECT 사원코드, SUM(초회환산P), SUM(성적이월NMC)
     FROM 계약_유지율_보험사별 A (NOLOCK) 
	      INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
    WHERE A.산출년월 = @업적년월
	GROUP BY 사원코드

   --2.퇴직/해촉일자/위촉차월수 설정   
   UPDATE A
      SET  A.위촉일자 = ISNULL(B.위촉일자,'')
	      ,A.퇴직일자 = ISNULL(B.퇴직일자,'')
	      ,A.해촉일자 = ISNULL(B.해촉일자,'')
     FROM #임시_수수료내역 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   
   --3.사원에 대한 [지점] 정보
   UPDATE A
      SET A.지점코드 = B.지점
   FROM #임시_수수료내역 A
        INNER JOIN 사원점포변경이력 B (NOLOCK)  ON A.사원코드= B.사원코드 AND (@업적년월 BETWEEN B.시작년월 AND B.종료년월)

   --4.사원에 대한 [MP/AMP] 정보
   UPDATE A
      SET A.MP사원코드 = ISNULL(B.사원코드,'')
   FROM #임시_수수료내역 A
         INNER JOIN #결과 B ON A.지점코드 = B.점포코드
		 
   --5. [MP/AMP] 직급/직책 설정
   ---------------------------------------------------------------------//시작
   UPDATE A
      SET A.하위적용시작년월 = B.하위적용시작년월
		 ,A.하위적용종료년월 = B.하위적용종료년월
	 FROM #임시_수수료내역 A
	      INNER JOIN #결과 B ON A.MP사원코드 = B.사원코드
   ---------------------------------------------------------------------//끝
   
   --6.[MP/AMP] 위촉 (업적년월)3 ~ 12차월에 위촉된 FP에 한해 평가
   ---------------------------------------------------------------------//시작
   UPDATE A
      SET A.지급대상자 = 'Y'
	 FROM #임시_수수료내역 A
    WHERE LEFT(A.위촉일자,6) >= A.하위적용시작년월
	  AND LEFT(A.위촉일자,6) <= A.하위적용종료년월
	  AND LEFT(A.위촉일자,6) <= @지급년월
   ---------------------------------------------------------------------//끝

   --7.[직전 3개월 사원별 성적] 자료 추출 (시작)
   -- NMC(MLK + 타생보)
   ------------------------------------------------------------------------//시작
   --2-1.사원별 NMC(MLK + 타생보) 자료 임시저장   
   SELECT BB.사원코드, SUM(BB.성적이월NMC) AS 성적이월NMC, COUNT(*) AS 건수
     INTO #직전3차월목표인원수
     FROM (  
	       SELECT A.산출년월, A.사원코드, SUM(A.성적이월NMC) AS 성적이월NMC
             FROM 계약_유지율_보험사별 A (NOLOCK) 
	              INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
	 	          INNER JOIN #임시_수수료내역 C ON A.사원코드 = C.사원코드 AND C.지급대상자 = 'Y' AND C.MP사원코드 <> C.사원코드  --MP 본인 자료 제외
				                               AND C.MP직책차월수 IN (7,14)
            WHERE A.산출년월 BETWEEN @평가차월시작년월 AND @평가차월종료년월
	        GROUP BY A.산출년월, A.사원코드 ) AS BB
     GROUP BY BB.사원코드

   --2-2.평균NMC 계산
   UPDATE A
      SET A.평균NMC = B.성적이월NMC/B.건수
     FROM #임시_수수료내역 A
	      INNER JOIN #직전3차월목표인원수 B ON A.사원코드 = B.사원코드 AND B.건수 <> 0
    WHERE A.MP직책차월수 IN (7,14)

   --2-3.직전 3개월 평균NMC 2.5백만 이상 FP수 계산
   UPDATE A
      SET A.목표달성인원수 = B.건수
     FROM #결과 A
	      INNER JOIN (SELECT MP사원코드, COUNT(*) AS 건수
		                FROM #임시_수수료내역 
					   WHERE 지급대상자 = 'Y' AND 평균NMC >= @3개월평균NMC
					   GROUP BY MP사원코드) B ON A.사원코드 = B.MP사원코드 AND B.건수 <> 0
    WHERE A.MP정착지원금대상자 = 'Y' 
	  AND A.해촉대상자 <> 'Y'
	  AND A.직책차월수 IN (7,14)

	DROP TABLE #직전3차월목표인원수;
    ------------------------------------------------------------------------//끝
   /******************************************************************************************************
                                      2.하위조직 [목표달성 인원수] (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      3.위촉3차월 시점 재적인원수 (시작)
    ******************************************************************************************************/
   --3.MP정착지원금대상자 설정 : Allowance적립
   ---------------------------------------------------------------------------//시작
   UPDATE A
      SET A.MP정착지원금대상자 = 'Y' 
     FROM #결과 A
         INNER JOIN Pay_지급수수료_수수료합계 B (NOLOCK) ON A.사원코드= B.사원코드 AND B.수수료코드 = 'MT00100'  --Acting MP 정착지원금
		                                                 AND B.지급년월 <= @지급년월
    WHERE A.해촉대상자 <> 'Y'
   ---------------------------------------------------------------------------//끝

   --4-1.위촉3차월시작년월
   UPDATE #결과 SET 위촉3차월시작년월 = CONVERT(VARCHAR(6),(DATEADD(M, +2, LEFT(MP발령년월,6)+'01')),112)  
    WHERE MP정착지원금대상자 = 'Y' 
	  AND 해촉대상자 <> 'Y'
	  AND 직책차월수 IN (7,14)

   --3-2.MP 위촉 차월 시점 조직 재적인원수
   SELECT A.사원코드 AS MP사원코드, B.사원코드,SPACE(8) AS 위촉일자,SPACE(8) AS 해촉일자,'N' AS 해촉대상자,A.위촉3차월시작년월
     INTO #위촉3차월시점조직
     FROM (SELECT DISTINCT 사원코드, 점포코드, 위촉3차월시작년월
	         FROM #결과 
			WHERE MP정착지원금대상자 = 'Y' AND 해촉대상자 <> 'Y' AND 직책차월수 IN (7,14) ) AS A
           INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.점포코드= B.지점 AND (A.위촉3차월시작년월 BETWEEN B.시작년월 AND B.종료년월)
     
   --3-3.퇴직/해촉일자/위촉차월수 설정   
   UPDATE A
      SET  A.위촉일자 = ISNULL(B.위촉일자,'')
	      ,A.해촉일자 = ISNULL(B.해촉일자,'')
		  ,A.해촉대상자 = (CASE WHEN ISNULL(B.해촉일자,'') <> '' AND ISNULL(LEFT(B.해촉일자,6),'') <= A.위촉3차월시작년월 THEN 'Y' ELSE 'N' END)
     FROM #위촉3차월시점조직 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   
   --3-4.위촉3차월시점 재적인원수
   UPDATE AA
      SET AA.위촉3차월시점재적수 = BB.건수
	     ,AA.재적대비달성율 = ((AA.목표달성인원수*1.0)/(BB.건수*1.0))
	 FROM #결과 AA
	      INNER JOIN (SELECT MP사원코드, COUNT(*) AS 건수
                        FROM #위촉3차월시점조직
	                   WHERE 해촉대상자 = 'N'
	                   GROUP BY MP사원코드) BB ON AA.사원코드 = BB.MP사원코드 AND BB.건수 <> 0

   DROP TABLE #위촉3차월시점조직;
   /******************************************************************************************************
                                      3.위촉3차월 시점 재적인원수 (끝)
    ******************************************************************************************************/

	 
   --8.총정착지원금/당월정착지원금환수액 설정
   -- Acting MP 정착지원금(MT00100)
   UPDATE A
      SET A.총정착지원금 = dbo.UFN_GET_MP정착지원금총액(사원코드,@지급년월,@보험사코드,'MT00100','총액')  
	     ,A.당월정착지원금환수액 = dbo.UFN_GET_MP정착지원금총액(사원코드,@지급년월,@보험사코드,'MT00100','당월환수')
     FROM #결과 A


   --9.결과 조회
   --------------------------------------------------------------------------------------------------------//시작
   SELECT A.지급년월, A.사원코드, A.지급액, A.지급율, 
		  A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수,           
		  B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회 
		  
		  A.구분,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
		  A.위촉3차월시점재적수,A.목표달성인원수,
		  A.총정착지원금,A.당월정착지원금환수액
     FROM #결과 A
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,B.본부,B.지점,B.팀,A.사원코드,A.구분
   --------------------------------------------------------------------------------------------------------//끝
END

