

/***************************************************************
-- 작성일	:	2019.03.14
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                MP OVERRIDE 조회 화면 : (PayMentorQualBonus.xfdl) 

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_인명별조회항목)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_MPOVERRIDE조회

-- EXEC P_지급수수료_MPOVERRIDE조회 '201811','0000000001','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_MPOVERRIDE조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @구분             VARCHAR(10) = '',  --전체(A), 지급,해촉당월환수(10), 적립(20), 적립지급(30)
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00009'  --MP OVERRIDE(MT00009)
	   ,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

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
	[직책변경일자]     [VARCHAR](10) NULL,
	[당월누적NMC]      [NUMERIC](18, 0) DEFAULT 0,
	[전월누적NMC]      [NUMERIC](18, 0) DEFAULT 0,
	[당월NMC]          [NUMERIC](18, 0) DEFAULT 0,	
	[당월환수성적]     [NUMERIC](18, 0) DEFAULT 0,
	[익월환수성적]     [NUMERIC](18, 0) DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 지급액, 지급율, 비고, 구분)
                --본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.기여자사원코드, A.보험사코드, A.수수료명, 
          A.지급액, A.지급율, A.비고, A.구분
		  --B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드--, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드   
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
	   
   --2.(기여자사원코드)의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.권한코드
		 ,A.직책변경일자 = B.시작일자+'01'
	 FROM #결과 A
	      INNER JOIN 사원_직급변경이력 B (NOLOCK) ON A.기여자사원코드 = B.사원코드 AND (@지급년월 BETWEEN LEFT(B.시작일자,6) AND LEFT(B.종료일자,6))
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   --1.[당월자료] 당월NMC 설정
   UPDATE A 
      SET A.당월NMC = ISNULL(B.성적이월NMC,0)
	 FROM #결과 A
	      INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON B.산출년월 = @업적년월 AND A.기여자사원코드 = B.사원코드 AND B.보험사코드 = @보험사코드
    WHERE A.구분 IN ('지급','환수')

   --2.MP 기준 : Mentor(00023), Mentee(00025), 일반(00027), 독립(00032) 직책별 합계
   --------------------------------------------------------------//시작
   --2-1.[지급/환수] 저장
   SELECT 지급년월
          ,사원코드
		  ,SPACE(20)     AS 구분
          ,SPACE(8)      AS 위촉일자
		  ,SPACE(8)      AS 해촉일자
          ,SUM(당월NMC)  AS 총NMC
		  ,SUM(CASE WHEN 직책코드 = '00025'  THEN 당월NMC ELSE 0 END) AS 멘티NMC
		  ,SUM(CASE WHEN 직책코드 <> '00025' THEN 당월NMC ELSE 0 END) AS 멘티제외NMC
		  ,CONVERT(INT,0)   AS 하위인원수
		  ,SUM(지급율)      AS 총지급율
		  ,SUM(지급액)      AS 지급액
		  
		  ,CONVERT(NUMERIC(18,0),0)  AS 분급적립액
		  ,CONVERT(FLOAT,0) AS 지급율   --총지급율 / 하위인원수

		  ,CONVERT(INT,0)   AS 위촉차월수
		  ,CONVERT(INT,0)   AS 해촉차월수
		  ,SPACE(1)         AS seed구분
     INTO #MP결과
     FROM #결과
    WHERE 구분 IN ('지급','환수')
	GROUP BY 지급년월,사원코드

   --2-2.[분급적립지급] 저장
   INSERT #MP결과(지급년월,사원코드,구분,총NMC,멘티NMC,멘티제외NMC,총지급율,지급액)
   SELECT 지급년월
          ,사원코드
		  ,구분
          ,SUM(당월NMC)  AS 총NMC
		  ,SUM(CASE WHEN 직책코드 = '00025'  THEN 당월NMC ELSE 0 END) AS 멘티NMC
		  ,SUM(CASE WHEN 직책코드 <> '00025' THEN 당월NMC ELSE 0 END) AS 멘티제외NMC
		  ,SUM(지급율)      AS 총지급율
		  ,SUM(지급액)      AS 지급액
     FROM #결과
    WHERE 구분 = '분급적립지급'
	GROUP BY 지급년월,사원코드,구분

   --2-3.[분급적립] 저장
   UPDATE A
      SET A.분급적립액 = B.분급적립액
     FROM #MP결과 A
	      INNER JOIN (SELECT 사원코드, SUM(지급액) AS 분급적립액
		                FROM #결과
					   WHERE 구분 = '분급적립'
					   GROUP BY 사원코드) AS B ON A.사원코드 = B.사원코드
    WHERE A.구분 = ''
   --------------------------------------------------------------//끝
      
   --4.하위 인원수 재설정(중복자 있음 : 지급/분급적립)
   --------------------------------------------------------------//시작
   --4-1.[지급/환수] 하위인원수
   SELECT 사원코드, COUNT(*) 인원수
     INTO #하위인원수
     FROM (
            SELECT 사원코드, 기여자사원코드
	         FROM #결과
			 WHERE 구분 IN ('지급','환수')
            GROUP BY 사원코드, 기여자사원코드) AA
    GROUP BY 사원코드

   --4-2.[지급/환수] 하위인원수 설정
   UPDATE A
      SET A.하위인원수 = B.인원수
	     ,A.지급율     = A.총지급율 / B.인원수
     FROM #MP결과 A
	      INNER JOIN #하위인원수 B ON A.사원코드 = B.사원코드
    WHERE A.구분 = ''

   --4-3.[지급/환수] 하위인원수
   SELECT 사원코드, COUNT(*) 인원수
     INTO #하위인원수2
     FROM (
            SELECT 사원코드, 기여자사원코드
	         FROM #결과
			 WHERE 구분 = '분급적립지급'
            GROUP BY 사원코드, 기여자사원코드) AA
    GROUP BY 사원코드

   --4-4.[지급/환수] 하위인원수 설정
   UPDATE A
      SET A.하위인원수 = B.인원수
	     ,A.지급율     = A.총지급율 / B.인원수
     FROM #MP결과 A
	      INNER JOIN #하위인원수2 B ON A.사원코드 = B.사원코드
    WHERE A.구분 = '분급적립지급'

   DROP TABLE #결과;
   DROP TABLE #하위인원수;
   DROP TABLE #하위인원수2;
   --------------------------------------------------------------//끝

   --5.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @지급년월+'01') END)
		 --,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.seed구분  = ISNULL(B.시드,'N')
     FROM #MP결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	 
   --9.결과 조회
   --구분 : 전체(A), 지급(환수,적립지급포함)(10), 분급적립(20), 분급적립지급(30) 에 따른 조건값만 추출
   SELECT A.지급년월, A.사원코드, A.지급액, A.지급율, A.분급적립액,
		  A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명, --업적년월 기준 조직도 조회
		  
		  A.총NMC, A.멘티NMC, A.멘티제외NMC,
		  A.구분
     FROM #MP결과 A          
		  INNER JOIN 사원점포변경이력_시점별V B  ON A.사원코드 = B.사원코드 
	  	                                        AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
    ORDER BY A.지급년월,B.본부,B.지점,B.팀,A.사원코드,A.구분

END

