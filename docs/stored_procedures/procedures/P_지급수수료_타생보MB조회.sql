

/***************************************************************
-- 작성일	:	2019.04.01
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                타생보 Mentoring Bonus 화면 : (PayOtherLifeMB.xfdl) 

-- 변경이력	: 
-- 참고사항	: 인명별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_인명별조회항목)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_타생보MB조회

-- EXEC P_지급수수료_타생보MB조회 '201811','0000000001','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_타생보MB조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @구분             VARCHAR(10) = '',  --전체(A), 지급,해촉당월환수(10), 적립(20), 적립지급(30)
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00014'  --타생보 Mentoring Bonus(MT00014)
	   --,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';
	     
   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);
   
   --업적년월 - 1달
   SET @이전업적년월=  CONVERT(VARCHAR(6),DATEADD(MM,-1,@업적년월+'01'),112);

   IF @구분 IN ('','undefined','A') SET @구분 = '';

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
	[성적이월없는NMC]  [NUMERIC](18, 0) DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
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
	  AND A.보험사코드 <> 'ISR112'  --타생보(메트라이프생명 제외) 
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
	   

   --구분 : 전체(A), 지급(환수,적립지급포함)(10), 분급적립(20), 분급적립지급(30) 에 따른 조건값만 추출
   IF @구분 = '10'  DELETE FROM #결과 WHERE 구분 = '분급적립';
   IF @구분 = '20'  DELETE FROM #결과 WHERE 구분 <> '분급적립';
   IF @구분 = '30'  DELETE FROM #결과 WHERE 구분 <> '분급적립지급';

   --2.Mentee/일반(기여자사원코드)의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
		 ,A.직책변경일자 = LEFT(B.직책위임월,6)+'01'
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.기여자사원코드 = B.사원코드 
		                                        AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
   
   /*
   --3.[멘토] 해촉일자/해촉차월수 설정   
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @지급년월+'01') END)
		 --,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.seed구분  = ISNULL(B.시드,'N')
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   */
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   --1.[당월자료] 당월누적NMC/당월NMC/익월환수성적 설정
   UPDATE AA 
      SET AA.당월누적NMC     = ISNULL(BB.NMC,0)
	     ,AA.성적이월없는NMC = ISNULL(BB.성적이월없는NMC,0)
	 FROM #결과 AA
	      INNER JOIN (SELECT B.사원코드, B.보험사코드, SUM(B.NMC) AS NMC, SUM(B.환수성적) AS 환수성적, SUM(B.성적이월NMC) AS 성적이월없는NMC
		                 FROM #결과 A
	                          INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON B.산출년월 = @업적년월 
		                                             AND A.기여자사원코드 = B.사원코드 AND A.보험사코드 = B.보험사코드
                              INNER JOIN SY_HRCODE C (NOLOCK) ON C.CL_CODE = 'IS01' AND B.보험사코드 = C.CD_CODE AND C.STR_RELATION2 = 'L' --※생보만
	                    GROUP BY B.사원코드, B.보험사코드) BB
						ON AA.기여자사원코드 = BB.사원코드 AND AA.보험사코드 = BB.보험사코드
   
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/

 
   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.수수료코드, A.수수료명,
          A.지급액, A.지급율, 
		  A.기여자사원코드 AS Mentee사원코드,   --Mentee
		  B01.사원명       AS Mentee사원명, 
		  
		  A.구분, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명, A.직책변경일자,
		  A.당월누적NMC, A.성적이월없는NMC,
		  A.성적이월없는NMC AS 당월NMC
		  --(CASE WHEN A.구분 = '환수' THEN A.성적이월없는NMC ELSE A.당월누적NMC END) AS 당월NMC
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)   ON A.사원코드 = B.사원코드        --Mentor
		  LEFT OUTER JOIN 사원마스터 B01 (NOLOCK) ON A.기여자사원코드 = B01.사원코드 --Mentee
		  INNER JOIN SY_HRCODE C (NOLOCK)         ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)    ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK)  ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드,A.구분

END


