

/***************************************************************
-- 작성일	:	2019.04.23
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                Risk Management 조회 화면 : (PayRiskManagementPgm_S.xfdl) 

-- 변경이력	: 
-- 참고사항	: PB1 수당 테이블(Pay_지급수수료_인명별항목)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_Risk관리조회

-- EXEC P_지급수수료_Risk관리조회 '201901','0000000001','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_Risk관리조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00002'  --PB I 수당(MT00002)
	   ,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@점포레벨       INT = 0
	   ,@업적년월       VARCHAR(6) = ''
	   ,@이전업적년월   VARCHAR(6) = ''    --업적년월 - 1달
	   ,@업적년월말일자 VARCHAR(8) = '';
	   

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   --업적년월 - 1달
   SELECT @이전업적년월=  CONVERT(VARCHAR(6),DATEADD(MM,-1,@업적년월+'01'),112);

   --IF @구분 IN ('','undefined','A') SET @구분 = '';

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,	
 	[수수료코드]      [VARCHAR](10) NULL,
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
	[기여자사원코드]  [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL, 	
	[구분]            [VARCHAR](50) NULL, 	
	[작업구분]        [VARCHAR](50) NULL, 	--자동/수기
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0, 	
	[지급율]          [FLOAT] DEFAULT 0,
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
	[전월응당6유지율]   [FLOAT] DEFAULT 0,
	[당월응당6유지율]   [FLOAT] DEFAULT 0,
	[전월확정25유지율]  [FLOAT] DEFAULT 0,
	[당월확정25유지율]  [FLOAT] DEFAULT 0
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
	  AND A.구분 IN ('Risk적립','Risk적립지급')
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  
	   
   --2.사원직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                         AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정 (※수당지급하는 년월기준임)  
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')		 
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드,@지급년월+'01') END)
		 --,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.seed구분  = ISNULL(B.시드,'N')
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/
	
		
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
   --2-25회차 확정유지율, 2-6회차 응당유지율
   *******************************************************************************************************/   
   --1.당월 성적 반영(※ 응당/확정은 1달 차이가 발생함으로)
   UPDATE A
      SET A.당월응당6유지율  = B.응당6유지율    --(업적년월 기준값)
	     ,A.당월확정25유지율 = B.확정25유지율   --(업적년월 - 1달 기준값)
     FROM #결과 A
	      INNER JOIN 계약_유지율_보험사별 B (NOLOCK) ON A.사원코드 = B.사원코드
                                                AND B.산출년월   = @업적년월
	                                            AND B.보험사코드 = @보험사코드  --메트라이프생명

   --2.사원별 확정유지율 임시 저장
   SELECT 사원코드, 
          SUM(CASE WHEN (산출년월 = @이전업적년월 AND LTRIM(RTRIM(유지율구분)) = '응당2~6')  THEN 유지율 ELSE 0 END) AS 전월응당6유지율,
		  SUM(CASE WHEN (산출년월 = @이전업적년월 AND LTRIM(RTRIM(유지율구분)) = '확정2~25') THEN 유지율 ELSE 0 END) AS 전월확정25유지율,
          SUM(CASE WHEN (산출년월 = @업적년월     AND LTRIM(RTRIM(유지율구분)) = '응당2~6')  THEN 유지율 ELSE 0 END) AS 당월응당6유지율,
		  SUM(CASE WHEN (산출년월 = @업적년월     AND LTRIM(RTRIM(유지율구분)) = '확정2~25') THEN 유지율 ELSE 0 END) AS 당월확정25유지율
     INTO #임시_사원성적		 
     FROM 계약_유지율_보험사항목별 (NOLOCK) 
	WHERE 산출년월 BETWEEN @이전업적년월 AND @업적년월
	  AND 보험사코드 = @보험사코드  --메트라이프생명
	  AND LTRIM(RTRIM(유지율구분)) IN ('응당2~6','확정2~25')
    GROUP BY 사원코드	   

   --3.전월 성적 반영(※ 응당/확정은 1달 차이가 발생함으로)
   UPDATE A
      SET A.전월응당6유지율  = B.전월응당6유지율    --(업적년월 - 1달 기준값)
	     ,A.전월확정25유지율 = B.당월확정25유지율   --(업적년월 - 1달 기준값)
     FROM #결과 A
	      INNER JOIN #임시_사원성적 B (NOLOCK) ON A.사원코드 = B.사원코드

   DROP TABLE #임시_사원성적;
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	
   --9.결과 조회
   SELECT A.지급년월, A.사원코드, B.사원명, A.지급액, 
		  A.위촉일자, A.해촉일자, A.위촉차월수, A.직책차월수, 
          A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  A.구분,A.작업구분,		  
		  A.직책코드, E.권한명 AS 직책명
		  --A.직급코드, D.NM_CODE AS 직급명 
		  ,A.전월응당6유지율,A.당월응당6유지율,A.전월확정25유지율,A.당월확정25유지율
     FROM #결과 A
	      LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  --LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.구분 DESC,A.본부코드,A.지점코드, A.팀코드,A.사원코드
	    
END


