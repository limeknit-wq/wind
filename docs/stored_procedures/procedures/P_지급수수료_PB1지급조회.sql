
/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                PB I지급,해촉당월환수 화면 : (PayPB1GivePgm.xfdl) 

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_인명별항목)

-- Drop Proc P_지급수수료_PB1지급조회

-- EXEC P_지급수수료_PB1지급조회 '201901','201906','PB1','0000000001','001274','ISR112','10','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_PB1지급조회]
  @시작지급년월     VARCHAR(6)  = '',
  @종료지급년월     VARCHAR(6)  = '',
  @조회구분  	    VARCHAR(50) = '',   --PBII(MT00003), Mentoring Bonus(MT00005), MP Override(MT00009),...
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '',  
  @보험사코드       VARCHAR(10) = '',
  @구분             VARCHAR(10) = '',  --전체(A), 지급,해촉당월환수(10), 적립(20), 적립지급(30)
  @상이자료조회     VARCHAR(1)  = '',  --Y:mlk와 mfs 지급액 상이건 조회, N : 모두 조회
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = ''
	   ,@업적년월       VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';

   --수수료코드 매칭작업
   --참고: SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'
   SET @수수료코드 = 'MT00002';  --PBI(MT00002)
  
   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@종료지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   IF @구분 IN ('','undefined','A') SET @구분 = '';

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,	
	[업적년월]        [VARCHAR](6)  NULL,	
 	[수수료코드]      [VARCHAR](10) NULL,
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL,
 	[증권번호]        [VARCHAR](50) NULL,
 	[계약상태]        [VARCHAR](50) NULL,
	[구분]            [VARCHAR](50) NULL,
 	[회차]            [INT] DEFAULT 0,	
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,
	[익월환수성적]    [NUMERIC](18, 0) DEFAULT 0,
 	[지급율]          [FLOAT] DEFAULT 0,
	[유지가감율]      [FLOAT] DEFAULT 0,
	[유지지급율]      [FLOAT] DEFAULT 0,
 	[비고]            [VARCHAR](100) NULL,

	[seed구분]        [VARCHAR](1) DEFAULT 'N',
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
	[자격정지자]      [VARCHAR](1) NULL,
	[증액불가자]      [VARCHAR](1) NULL,
	[IQA25유지율]     [FLOAT] DEFAULT 0,
	[NMC]             [NUMERIC](18, 0) DEFAULT 0,

	[적립액]          [NUMERIC](18, 0) DEFAULT 0,
	[분급적립액]      [NUMERIC](18, 0) DEFAULT 0,
	[RISk적립액]      [NUMERIC](18, 0) DEFAULT 0,
	[기지급총액]      [NUMERIC](18, 0) DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 업적년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 지급액, 지급율, 비고, 구분,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월
          ,CONVERT(VARCHAR(6),DATEADD(DD,-1,A.지급년월+'01'),112) AS 업적년월
          ,A.수수료코드, A.사원코드, A.기여자사원코드, A.보험사코드, A.수수료명
          ,A.지급액, A.지급율, A.비고, A.구분
		  ,B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드   
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
	   
   --구분 : 전체(A), 지급(10),해촉당월환수(11), 적립(20), 적립지급(30) 에 따른 조건값만 추출
   IF @구분 = '10'  DELETE FROM #결과 WHERE 구분 NOT IN ('지급');
   IF @구분 = '11'  DELETE FROM #결과 WHERE 구분 NOT IN ('환수');
   IF @구분 = '20'  DELETE FROM #결과 WHERE 구분 NOT LIKE '%적립';
   IF @구분 = '30'  DELETE FROM #결과 WHERE 구분 NOT LIKE '%적립지급';


   --지급 조회시 : 적립/분급적립/Risk적립 조회
   IF @구분 = '10'
   BEGIN
          --1.적립액 저장
          SELECT A.지급년월
		         ,A.사원코드
                 ,SUM(CASE WHEN A.구분 = '적립'                   THEN A.지급액 ELSE 0 END) AS 적립액
				 ,SUM(CASE WHEN A.구분 = '분급적립'               THEN A.지급액 ELSE 0 END) AS 분급적립액
				 ,SUM(CASE WHEN A.구분 IN ('Risk적립','RISK적립') THEN A.지급액 ELSE 0 END) AS RISk적립액
            INTO #적립액
            FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)
                 INNER JOIN #결과 B ON A.사원코드 = B.사원코드
           WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
        	 AND A.수수료코드 = @수수료코드
        	 AND A.보험사코드 = @보험사코드
		   GROUP BY A.지급년월,A.사원코드

          --2.적립액 반영
          UPDATE A
		     SET A.적립액     = B.적립액
				,A.분급적립액 = B.분급적립액
				,A.RISk적립액 = B.RISk적립액
            FROM #결과 A WITH(NOLOCK)          
                 INNER JOIN #적립액 B ON A.사원코드 = B.사원코드 AND A.지급년월 = B.지급년월

          DROP TABLE #적립액;
   END

   --2.사원직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                         AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정   
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')		 
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, A.업적년월+'01') END) --※중요 : 업적년월기준으로 위촉차월수 계산함.
		 --,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @업적년월+'01') END) --※중요 : 업적년월기준으로 위촉차월수 계산함.
		 ,A.seed구분  = ISNULL(B.시드,'N')
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   --1.[업적년월] 기준으로 유지가감율 설정 : 12차월 이하자 기준 유지율 미적용
   UPDATE A 
      SET A.유지가감율 = dbo.UFN_GET_PB1유지가감율(A.사원코드,A.지급년월,A.업적년월)
	    --A.유지가감율 = dbo.UFN_GET_PB1유지가감율(사원코드,지급년월,@업적년월)
     FROM #결과 A
	WHERE ISNULL(A.사원코드,'') <> ''
	  AND A.위촉차월수 >= 13
	  AND A.직책코드 NOT IN ('00021','00022')  --MP/AMP 유지가감율 미적용

   --2.IQA25유지율/NMC 설정
   UPDATE A 
      SET A.IQA25유지율  = ISNULL(B.확정25유지율,0)
	     ,A.NMC          = ISNULL(B.NMC,0)
		 ,A.익월환수성적 = ISNULL(B.환수성적,0)
	 FROM #결과 A
	      INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON A.업적년월 = B.산출년월   --B.산출년월 = @업적년월
		                                   AND A.사원코드 = B.사원코드 AND B.보험사코드 = @보험사코드

   --3.자격정지자 적용 : 로직 추가할 것 (사원정보 항목 체크)
   --※직책 한단계 Down 적용하기 위함.
   -----------------------------------------------------------//시작
   UPDATE A
      SET A.자격정지자 = 'Y'
     FROM #결과 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 AND B.구분코드 = '02'  --자격정지(StopQualifications)
	                              AND (@종료지급년월 BETWEEN LEFT(REPLACE(B.Fact2,'-',''),6) AND LEFT(ISNULL(REPLACE(B.Fact3,'-',''),'999912'),6))
   -----------------------------------------------------------//시작

   --4.증액불가자 적용
   UPDATE A
      SET A.증액불가자 = 'Y'
     FROM #결과 A
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'L'   --증액불가
		                                    AND (@종료지급년월 BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      4.기지급총액 항목 추가 (시작)
    ******************************************************************************************************/
   --1.[기급년월] 기준으로 기지급총액 설정
   UPDATE A 
      SET A.기지급총액 = dbo.UFN_GET_PB1총지급액_시점별(A.사원코드,A.지급년월,A.보험사코드,A.수수료코드,'총지급')
     FROM #결과 A
	WHERE ISNULL(A.사원코드,'') <> ''
   /******************************************************************************************************
                                      4.기지급총액 항목 추가 (끝)
    ******************************************************************************************************/

   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액, 
		  LEFT(CONVERT(VARCHAR,(A.지급율 * 100)),7)                AS 총지급율, 
		  LEFT(CONVERT(VARCHAR,(A.지급율 - A.유지가감율) * 100),7) AS 지급율, 
		  LEFT(CONVERT(VARCHAR,(A.유지가감율 * 100)),7)            AS 유지가감율, 
		  A.유지지급율, 
		  A.구분, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
		  A.익월환수성적, A.자격정지자, A.증액불가자, A.IQA25유지율, A.NMC
		  ,A.적립액,A.분급적립액,A.RISk적립액,A.기지급총액
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드,A.구분

END

