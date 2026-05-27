




/***************************************************************
-- 작성일	:	2019.03.29
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                타생보TA 조회 화면 : (PayOtherLifeTA.xfdl) 

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_증권번호별항목)

   1.수수료코드 
       타생보TA          (MT00013)      --> 증권번호별 지급
	   타생보TA 분급적립 (MT00027)      --> 증권번호별 분급적립
	   타생보TA 분급적립지급  (MT00028) --> 증권번호별 분급적립지급

-- Drop Proc P_지급수수료_타생보TA조회

-- EXEC P_지급수수료_타생보TA조회 '201811','0000000001','','10','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_타생보TA조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @구분	            VARCHAR(10) = '',   --10(지급,환수,적립지급포함),20(분급적립),30(분급적립지급)
  @증권번호	        VARCHAR(50) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00013'  --신인정착지원수당 I(MT00012)
	   --,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@평가시작년월   VARCHAR(6) = ''
	   ,@평가종료년월   VARCHAR(6) = ''
	   ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''
	   ,@업적년월말일자 VARCHAR(8) = '';

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   --평가 시작년월(-2달)/종료년월(-1달)
   SELECT @평가시작년월 = CONVERT(VARCHAR(6),(DATEADD(M, -1, LEFT(@업적년월,6)+'01')),112)
   SELECT @평가종료년월 = @업적년월

   IF @구분 IN ('','undefined','A') SET @구분 = '10';

   IF @구분 = '10' SET @수수료코드 = 'MT00013'  --타생보TA (MT00012)
   IF @구분 = '20' SET @수수료코드 = 'MT00027'  --타생보TA 분급적립 (MT00027)
   IF @구분 = '30' SET @수수료코드 = 'MT00028'  --타생보TA 분급적립지급 (MT00028)

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL, 	
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL,
 	[증권번호]        [VARCHAR](50) NULL,
 	[계약상태]        [VARCHAR](50) NULL,
 	[회차]            [INT] DEFAULT 0,	
	[수수료코드]      [VARCHAR](50) NULL,
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,	
 	[지급율]          [FLOAT] DEFAULT 0,	
	[유지지급율]      [FLOAT] DEFAULT 0,
	[쉐어율]          [FLOAT] DEFAULT 0,
	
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
	[계약일자]        [VARCHAR](8) NULL,
	[직책변경일자]    [VARCHAR](10) NULL,
	[납입주기]        [VARCHAR](50) NULL,
	[환수율24]        [FLOAT] DEFAULT 0,
	[기지급액]        [NUMERIC](18, 0) DEFAULT 0,
    [전월NMC]         [NUMERIC](18, 0) DEFAULT 0, --※성적이월 누적NMC(지급년월 - 1달)
	[전전월NMC]       [NUMERIC](18, 0) DEFAULT 0, --※성적이월 누적NMC(지급년월 - 2달)
	[MC_1차년도]      [NUMERIC](18, 0) DEFAULT 0  --전월MC(지급년월 - 1달)
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      1. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 사원코드, 보험사코드, 수수료코드, 수수료명, 증권번호, 계약상태, 회차, 지급액, 지급율, 유지지급율, 쉐어율, 비고,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.사원코드, A.보험사코드, A.수수료코드, A.수수료명, A.증권번호, A.계약상태, A.회차, 
          A.지급액, A.지급율, A.유지지급율, A.쉐어율, A.비고,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_증권번호별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                           AND (@업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6))
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 <> 'ISR112'  --타생보(메트라이프생명제외)
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
      AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)	  
	  
   --지급+환수+분급적립지급 이므로 (분급적립지급(MT00028) 포함해야 함.
   IF @구분 = '10' 
   BEGIN
        INSERT #결과(지급년월, 사원코드, 보험사코드, 수수료코드, 수수료명, 증권번호, 계약상태, 회차, 지급액, 지급율, 유지지급율, 쉐어율, 비고,
                     본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
        SELECT A.지급년월, A.사원코드, A.보험사코드, A.수수료코드, A.수수료명, A.증권번호, A.계약상태, A.회차, 
               A.지급액, A.지급율, A.유지지급율, A.쉐어율, A.비고,
		       B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
          FROM Pay_지급수수료_증권번호별항목 A WITH(NOLOCK)          
               INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                        FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                             INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND (@업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6))
                          ) B ON A.사원코드 = B.사원코드
         WHERE A.지급년월   = @지급년월
	       AND A.수수료코드 = 'MT00028'  --신인정착지원수당 I 분급적립지급  (MT00028)
	       AND A.보험사코드 <> 'ISR112'  --타생보(메트라이프생명제외)
           AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	           = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
           AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	           = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)	  
   END

   --2.사원코드의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
		 ,A.직책변경일자 = LEFT(B.직책위임월,6)+'01'
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                         AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드,@지급년월+'01') END)		 
		 ,A.seed구분   = ISNULL(B.시드,'N')
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/

	
   /******************************************************************************************************
                                      2.조회구분에 따른 항목 추가 (시작)
   -- MC,NMC(MLK)
    ******************************************************************************************************/ 
   --1.MC_1차년도 설정
   UPDATE A
      SET A.MC_1차년도 = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
          ,A.계약일자 = B.계약일자
     FROM #결과 A
	      INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드
    WHERE A.계약상태 = '정상'
		  
   --2.계약상세내역 설정
   ------------------------------------------------------------------//시작
   --2-1.정상 자료 (정상적인 지급건일때)
   UPDATE A
      SET A.MC_1차년도 = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
		                                    AND ISNULL(B.계약상태,'') = 'C01' AND ISNULL(B.계약상세상태,'') = '001'  --정상건
		                                    AND (@업적년월 BETWEEN LEFT(B.시작일자,6) AND LEFT(B.종료일자,6))
    WHERE A.계약상태 = '정상'
     AND A.수수료코드 <> 'MT00028' 

   --2-2.정상 자료 (분급적립지급) 인 경우 과거 계약건이므로 계약일자  기준으로 조회
   UPDATE A
      SET A.MC_1차년도 = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
		                                    AND ISNULL(B.계약상태,'') = 'C01' AND ISNULL(B.계약상세상태,'') = '001'  --정상건
		                                    AND (LEFT(A.계약일자,6) BETWEEN LEFT(B.시작일자,6) AND LEFT(B.종료일자,6))
    WHERE A.계약상태 = '정상'
	 AND A.수수료코드 = 'MT00028'  --신인정착지원수당 I 분급적립지급  (MT00028)

   --2-2.정상 이외 자료
   UPDATE A
      SET A.MC_1차년도 = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
                                            AND B.시작일자 <= B.종료일자   --당일에 여러번 등록할 수 있으므로(중간자료는 제외함)
		                                    AND @업적년월 = LEFT(B.시작일자,6)
    WHERE A.계약상태 <> '정상'
   ------------------------------------------------------------------//끝


   --3.기지급액 조회
   ------------------------------------------------------------------//시작
   --3-1.정상 자료
   UPDATE AA
      SET AA.기지급액 = BB.지급액
     FROM #결과 AA
          INNER JOIN (SELECT B.사원코드,B.보험사코드, B.증권번호, SUM(B.지급액) AS 지급액, MAX(B.지급율) AS 지급율
                        FROM #결과 A
                             INNER JOIN PAY_지급수수료_증권번호별항목 B ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
				  														    AND B.수수료코드 = 'MT00013'  --DEFAULT VALUE(신인정착지원수당 I) : 'MT00013'
	                                                                        AND B.지급년월 < @지급년월
				  														    AND A.사원코드 = B.사원코드 
                        WHERE A.계약상태 <> '정상'
                        GROUP BY B.사원코드,B.보험사코드, B.증권번호) BB ON AA.사원코드 = BB.사원코드
					                                                AND AA.증권번호 = BB.증권번호 AND AA.보험사코드 = BB.보험사코드 
    WHERE AA.계약상태 <> '정상'
   ------------------------------------------------------------------//끝

   --3.전월 NMC / MC 설정
   -- ※성적이월NMC : 성적이월되지 않는 NMC (당월MC - 환수성적 + 부활성적 +(-) 대체성적)
   UPDATE AA
      SET AA.전월NMC = ISNULL(BB.성적이월NMC,0)
     FROM #결과 AA
	      INNER JOIN (SELECT B.사원코드, SUM(B.성적이월NMC) AS 성적이월NMC
		                FROM (SELECT DISTINCT 사원코드 FROM #결과) A
	                         INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON A.사원코드 = B.사원코드 
							                         AND B.산출년월 = @업적년월    --(지급년월-1달)
		                                             AND B.보험사코드 <> 'ISR112'  --타생보(메트라이프생명제외)
							 INNER JOIN SY_HRCODE C (NOLOCK) ON C.CL_CODE = 'IS01' AND B.보험사코드 = C.CD_CODE AND C.STR_RELATION2 = 'L' --※생보만
                       GROUP BY B.사원코드
                       ) BB ON AA.사원코드 = BB.사원코드
    WHERE AA.계약상태 = '정상'

   --4.전전월 NMC 설정
   UPDATE AA
      SET AA.전전월NMC = ISNULL(BB.성적이월NMC,0)
     FROM #결과 AA
	      INNER JOIN (SELECT B.사원코드, SUM(B.성적이월NMC) AS 성적이월NMC
		                FROM (SELECT DISTINCT 사원코드 FROM #결과) A
	                         INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON A.사원코드 = B.사원코드 
							                         AND B.산출년월 = @평가시작년월 --(지급년월-2달)
		                                             AND B.보험사코드 <> 'ISR112'  --타생보(메트라이프생명제외)
							 INNER JOIN SY_HRCODE C (NOLOCK) ON C.CL_CODE = 'IS01' AND B.보험사코드 = C.CD_CODE AND C.STR_RELATION2 = 'L' --※생보만
                       GROUP BY B.사원코드
                       ) BB ON AA.사원코드 = BB.사원코드
    WHERE AA.계약상태 = '정상'
   /******************************************************************************************************
                                      2.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	 

   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액, (A.지급율 * 100) AS 지급율, A.유지지급율, 
		  A.쉐어율, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
		  A.MC_1차년도 AS 전월MC, 
		  A.전월NMC, A.전전월NMC,
		  F.납입주기 AS 납입방법,
		  
		  (CASE WHEN A.계약상태 NOT IN ('정상','감액')
		        THEN CONVERT(VARCHAR(6),LEFT((ABS(A.지급액/A.기지급액) * 100),6))
				ELSE ''
				END) AS 환수율,

		  (CASE WHEN A.계약상태 NOT IN ('정상','감액')
		        THEN CONVERT(VARCHAR(6),LEFT((A.회차 * 0.0416),6))
				ELSE ''
				END) AS 환수율24
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		  INNER JOIN 계약마스터 F (NOLOCK)       ON A.증권번호 = F.증권번호 AND A.보험사코드 = F.보험사코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드
END




