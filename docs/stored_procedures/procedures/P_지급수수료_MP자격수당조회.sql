


/***************************************************************
-- 작성일	:	2019.03.18
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                MP 자격수당 조회 화면 : (PayMpRecommenddation.xfdl) 

-- 변경이력	: 
-- 참고사항	: MP 자격수당 고정수당이므로 테이블(Pay_지급수수료_수수료합계)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_MP자격수당조회

-- EXEC P_지급수수료_MP자격수당조회 '201811','0000000001','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_MP자격수당조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00008'  --MP 자격수당(MT00008)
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
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL, 	
	[구분]            [VARCHAR](50) NULL, 	
	[작업구분]        [VARCHAR](50) NULL, 	--자동/수기
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0, 	
 	[비고]            [VARCHAR](100) NULL,

	[seed구분]        [VARCHAR](1) DEFAULT 'N',
	[위촉일자]        [VARCHAR](8) NULL,
	[해촉일자]        [VARCHAR](8) NULL,    --사원 해촉일자
	[위촉차월수]      [INT] DEFAULT 0,	
	[해촉차월수]      [INT] DEFAULT 0,
	[직책차월수]      [INT] DEFAULT 0,	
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
	[직책변경일자]    [VARCHAR](10) NULL,
	[초회환산P]       [NUMERIC](18, 0) DEFAULT 0,
	[응당26유지율]    [FLOAT] DEFAULT 0
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      1. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장(지급년월 위촉자도 수당지급함)
   INSERT #결과(지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 지급액, 비고, 구분, 작업구분,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.보험사코드, A.수수료명, 
          A.지급액, A.비고, A.구분, A.작업구분,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_수수료합계 A WITH (NOLOCK)          
          LEFT OUTER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                         FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                           AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                           ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드
	  AND ISNULL(A.작업구분,'') <> '수기'
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
   
   /****************************************************************
            MP 자격수당 미대상자 추가(검증용) (시작)
   ****************************************************************/
   --1.대상자 임시저장
   SELECT A.사원코드, ISNULL(A.위촉일자,'') AS 위촉일자,ISNULL(A.해촉일자,'') AS 해촉일자,ISNULL(A.재직상세,'') AS 재직상세
          ,SPACE(10) AS 직책코드
		  ,SPACE(10) AS 직급코드
     INTO #임시_MP대상자       
     FROM 사원마스터 A (NOLOCK)
	WHERE A.위촉일자 <> ''
	  AND LEFT(A.위촉일자,6) <= @지급년월  --수당지급년월
	  AND A.재직구분 <> '003'  --위촉대기 제외
	  AND (ISNULL(A.해촉일자,'') = '' OR (LEFT(A.해촉일자,6) > @지급년월))   -- 해촉자제외
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)

   --2.[MP/AMP] 권한(직책),직급 : 지급년월 기준 반영
   -- 지급년월 당월 위촉 MP/AMP 자격수당 지급
   UPDATE A
      SET A.직책코드   = ISNULL(B.직책코드,'')
	     ,A.직급코드   = ISNULL(B.직급코드,'')
     FROM #임시_MP대상자 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드
		                                     AND (@지급년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))  --※ 지급년월 기준임

   --3.MP(00021), AMP(00022) 이외 제외
   DELETE FROM #임시_MP대상자 WHERE 직책코드 NOT IN ('00021','00022');

   --4.MP수당 대상자 제외
   DELETE A 
     FROM #임시_MP대상자 A
	      INNER JOIN #결과 B ON A.사원코드 = B.사원코드
	   
   --5.결과저장
   INSERT #결과(지급년월, 수수료코드, 사원코드, 보험사코드, 수수료명, 지급액, 비고, 구분, 작업구분,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT @지급년월, @수수료코드, A.사원코드, @보험사코드, 'MP자격수당' AS 수수료명, 
          0 AS 지급액, '' AS 비고, '' AS 구분, '' AS 작업구분,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM #임시_MP대상자 A WITH (NOLOCK)          
          LEFT OUTER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                         FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                           AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                           ) B ON A.사원코드 = B.사원코드

   DROP TABLE #임시_MP대상자;
   /****************************************************************
            MP 자격수당 미대상자 추가(검증용) (끝)
   ****************************************************************/

   --2.[MP/AMP] 권한(직책),직급 : 지급년월 기준 반영
   -- 지급년월 당월 위촉 [MP/AMP]  자격수당 지급
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
		 ,A.직책변경일자 = LEFT(B.직책위임월,6)+'01'
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                       AND (@지급년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')		 
		 ,A.직책차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_직책차월수(A.사원코드,A.직책코드,@지급년월+'01') END)--수당지급년월기준
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드,@지급년월+'01') END)
		 --,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.seed구분  = ISNULL(B.시드,'N')
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드

   --4.(지급년월 위촉자도 수당지급함) 대상자 조직 설정
   UPDATE A
      SET A.본부코드  = B.본부          
		  ,A.본부명   = B.본부명
		  ,A.지사코드 = B.지사
		  ,A.지사명   = B.지사명
		  ,A.지점코드 = B.지점
		  ,A.지점명   = B.지점명
		  ,A.팀코드   = B.팀
		  ,A.팀명     = B.팀명
     FROM #결과 A 
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@지급년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                         AND @지급년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                      ) B ON A.사원코드 = B.사원코드
    WHERE LEFT(A.위촉일자,6) = @지급년월
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/

	
   /******************************************************************************************************
                                      2.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/   
   --1.사원별 NMC(MLK + 타생보) 자료 임시저장 
   ---------------------------------------------------------//시작  
   SELECT 사원코드, 
          SPACE(10)      AS 지점코드,
          SUM(초회환산P) AS 초회환산P,
		  CONVERT(NUMERIC(18,0),0) AS 응당6모집고,
		  CONVERT(NUMERIC(18,0),0) AS 응당6유지고
     INTO #임시_사원내역
     FROM 계약_유지율_보험사별 A (NOLOCK) 
	      INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
    WHERE A.산출년월 = @업적년월
	GROUP BY 사원코드
   UNION ALL
   SELECT A.사원코드, 
          SPACE(10)     AS 지점코드,
		  CONVERT(NUMERIC(18,0),0) AS 초회환산P,
          SUM(A.모집고) AS 응당6모집고,
		  SUM(A.유지고) AS 응당6유지고
     FROM 계약_유지율_보험사항목별 A (NOLOCK) 
	      INNER JOIN SY_HRCODE B ON B.CL_CODE = 'IS01' AND A.보험사코드 = B.CD_CODE AND B.STR_RELATION2 = 'L'  --※생보만
    WHERE A.산출년월 = @업적년월
	  AND A.유지율구분 = '응당2~6'
	GROUP BY A.사원코드
   ---------------------------------------------------------//끝

   --2.사원에 대한 [지점] 정보
   UPDATE A
      SET A.지점코드 = B.지점
     FROM #임시_사원내역 A
          INNER JOIN 사원점포변경이력 B (NOLOCK)  ON A.사원코드= B.사원코드 
		                                        AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
		  
   --3.하위조직의 초회환산P 설정
   --------------------------------------------------------------//시작
   --3-1.초회환산P 설정
   --※1,000단위로 계산함... 그렇지 않으면 0.8490000 이렇게 나올경우 유지가감율이 상이해짐.
   UPDATE A
      SET A.초회환산P = B.초회환산P	     
	     ,A.응당26유지율 = (CASE WHEN B.응당6모집고  =  0 THEN 0
		                         ELSE ((B.응당6유지고/1000) * 1.0) / ((B.응당6모집고/1000) * 1.0)
								 END)
     FROM #결과 A
	      INNER JOIN (SELECT 지점코드
		                     ,SUM(초회환산P)   AS 초회환산P
							 ,SUM(응당6모집고) AS 응당6모집고
							 ,SUM(응당6유지고) AS 응당6유지고
	                    FROM #임시_사원내역
                       GROUP BY 지점코드) B ON A.지점코드 = B.지점코드

   DROP TABLE #임시_사원내역;
   --------------------------------------------------------------//끝
   /******************************************************************************************************
                                      2.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	 
   --9.결과 조회
   SELECT A.지급년월, A.사원코드, B.사원명, A.지급액, 
		  A.위촉일자, A.위촉차월수, A.직책차월수, 
          A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, --업적년월 기준 조직도 조회
		  A.구분,A.작업구분,
		  A.초회환산P AS 지점월초P, 
		  CONVERT(VARCHAR(5),LEFT(A.응당26유지율 * 100,5)) AS 지점26응당유지율,
		  A.직책코드, E.권한명 AS 직책명
		  --A.직급코드, D.NM_CODE AS 직급명 
     FROM #결과 A
	      LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  --LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.사원코드,A.구분

END


