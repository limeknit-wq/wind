


/******************************************************
-- 작성일	:	2019.05.07
-- 작성자	:	B.S.H
-- 설명		:	총지급수수료계산 화면 (PayTotalCalcPgm.xfdl) 

-- 변경이력	: 
-- 참고사항	: 
     
-- Drop Proc P_총지급수수료상세조회

-- EXEC P_총지급수수료상세조회 '201906','201906','0000000001',''
*******************************************************/
CREATE PROCEDURE [dbo].[P_총지급수수료상세조회_백업_20190825](
  @시작지급년월  VARCHAR(6)	 = ''
 ,@종료지급년월  VARCHAR(6)	 = ''
 ,@점포코드		 VARCHAR(10) = ''
 ,@사원코드		 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE   @필드_생성명       VARCHAR(100) = ''
	         ,@필드명            VARCHAR(100) = ''
			 ,@지급공제항목      VARCHAR(50)  = ''
			 ,@구분코드          VARCHAR(50)  = ''
			 ,@합산필드명        VARCHAR(100) = ''
			 ,@실제칼럼명        VARCHAR(100) = ''
			 ,@정렬순서1         INT = 0
			 ,@정렬순서2         INT = 0
			 ,@정렬순서3         INT = 0
			 ,@수수료명          VARCHAR(100) = ''
			 ,@필드_수수료코드   VARCHAR(10)  = ''
			 ,@필드_보험사코드   VARCHAR(10)  = ''
			 ,@구분              VARCHAR(50)  = ''  --지급/환수
			 ,@칼럼합산생성쿼리  VARCHAR(MAX) = ''
			 ,@칼럼생성쿼리      VARCHAR(MAX) = ''
			 ,@계산쿼리          VARCHAR(MAX) = ''
			 ,@합계쿼리          VARCHAR(MAX) = ''
			            
 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #대상자(
  [사원코드]        [VARCHAR](10) NULL,
  [점포코드]        [VARCHAR](10) NULL,
  [직급코드]        [VARCHAR](10) NULL,
  [직책코드]        [VARCHAR](10) NULL,
  [위촉일자]        [VARCHAR](8) NULL,
  [해촉일자]        [VARCHAR](8) NULL,
  [직책명]          [VARCHAR](50) NULL,
  [직급명]          [VARCHAR](50) NULL,
  [MetCode]         [VARCHAR](10) NULL,  --메트사용인코드

  [본부코드]        [VARCHAR](10) NULL,	
  [본부명]          [VARCHAR](50) NULL,
  [지점코드]        [VARCHAR](10) NULL,	
  [지점명]          [VARCHAR](50) NULL,
  [팀코드]          [VARCHAR](10) NULL,	
  [팀명]            [VARCHAR](50) NULL,
  
  [분급대상자]      [VARCHAR](1) NULL,
  [갱신불가자]      [VARCHAR](1) NULL,
  [증액불가자]      [VARCHAR](1) NULL,
  [갱신거부자]      [VARCHAR](1) NULL,
  [증액거부자]      [VARCHAR](1) NULL,
  [SS대상자]        [VARCHAR](1) NULL,
  [SSPLUS대상자]    [VARCHAR](1) NULL,
  [분급대상자_기간] [VARCHAR](50) NULL,
  [갱신불가자_기간] [VARCHAR](50) NULL,
  [증액불가자_기간] [VARCHAR](50) NULL,
  [갱신거부자_기간] [VARCHAR](50) NULL,
  [증액거부자_기간] [VARCHAR](50) NULL,
  [정착지원액]      [NUMERIC](18,0) DEFAULT 0
  )
  CREATE TABLE #임시칼럼(
  [필드_생성명]           [VARCHAR](100) NULL,
  [필드명]                [VARCHAR](100) NULL,
  [수수료명]              [VARCHAR](100) NULL,
  [실제칼럼명]            [VARCHAR](100) NULL,
  [필드_수수료코드]       [VARCHAR](10) NULL,
  [필드_보험사코드]       [VARCHAR](10) NULL,
  [구분]                  [VARCHAR](50) NULL,
  [구분코드]              [VARCHAR](50) NULL,  
  [정렬순서1]             [INT],
  [정렬순서2]             [INT],
  [정렬순서3]             [INT],
  [합산필드명]            [VARCHAR](100) NULL,
  [지급공제항목]          [VARCHAR](50) NULL
  )

  CREATE TABLE #임시합계(
  [지급년월]           [VARCHAR](6) NULL,
  [사원코드]           [VARCHAR](10) NULL,
  [수수료코드]         [VARCHAR](10) NULL,
  [지급구분]           [VARCHAR](100) NULL,
  [구분]               [VARCHAR](100) NULL,
  [지급액]             [NUMERIC](18,0) DEFAULT 0
  )
  CREATE TABLE #지급공제합(
  [지급년월]           [VARCHAR](6) NULL,
  [구분코드]           [VARCHAR](10) NULL,
  [사원코드]           [VARCHAR](10) NULL,
  [구분명]             [VARCHAR](100) NULL,
  [지급공제항목]       [VARCHAR](100) NULL,
  [지급공제액]         [NUMERIC](18,0) DEFAULT 0
  )
 --**************************** 임시 테이블 생성 (끝) ****************************
    	
	SELECT @사원코드  = ISNULL(@사원코드, '');

   /******************************************************************************************************
                                      1. 대상자 조회 (시작)
   --조직 및 직책 기준년월 : 지급년월(종료년월) 기준
   *******************************************************************************************************/	
   --1.대상자 임시 저장(지급
   INSERT #대상자(사원코드)
   SELECT A.사원코드
     FROM 수수료집계_사원 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@종료지급년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                           AND (@종료지급년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6))
                     ) B ON A.사원코드 = B.사원코드
	WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
	  AND (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)

   --2.사원코드의 직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직급명   = ISNULL(F.NM_CODE,'')
	     ,A.직책코드 = B.직책코드
		 ,A.직책명   = ISNULL(E.권한명,'')
		 --,A.MetCode  = ISNULL(SS.사용인코드,'')
		 ,A.본부코드 = B.본부
		 ,A.본부명   = ISNULL(JB.점포명,'')
		 ,A.지점코드 = B.지점
		 ,A.지점명   = ISNULL(JJ.점포명,'')
		 ,A.팀코드   = B.팀
		 ,A.팀명     = ISNULL(JT.점포명,'')
	 FROM #대상자 A
	      INNER JOIN 사원점포변경이력 B  (NOLOCK) ON A.사원코드 = B.사원코드 
		                                             AND (@종료지급년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
          LEFT OUTER JOIN SY_권한관리 E  (NOLOCK) ON B.직책코드 = E.권한코드
		  LEFT OUTER JOIN SY_HRCODE F    (NOLOCK) ON B.직급코드 = F.CD_CODE AND F.CL_CODE = 'IS10'		  
		  LEFT OUTER JOIN 점포마스터  JB (NOLOCK) ON ISNULL(B.본부,'') <> '' AND B.본부 = JB.점포코드   --LVL = 2(본부)		  
	      LEFT OUTER JOIN 점포마스터  JJ (NOLOCK) ON isnull(B.지점,'') <> '' AND B.지점 = JJ.점포코드   --Lvl = 5(지점)
	      LEFT OUTER JOIN 점포마스터  JT (NOLOCK) ON isnull(B.팀,'')   <> '' AND B.팀   = JT.점포코드   --Lvl = 6(팀)
		  --LEFT OUTER JOIN 사원_사용인코드 SS (NOLOCK) ON A.사원코드 = SS.사원코드 AND SS.보험사코드 ='ISR112'
   
   --2-1.metcode 중복자료 존재하여 최근자료 사용
   ---------------------------------------------------------------------------------//시작
   UPDATE A
      SET A.MetCode  = ISNULL(B.사용인코드,'')
	 FROM #대상자 A
		  INNER JOIN 사원_사용인코드 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                     AND B.보험사코드 ='ISR112'
		                                     AND B.위촉일자 = (SELECT MAX(위촉일자)
						                                         FROM 사원_사용인코드 AS C
						                                        WHERE C.보험사코드 = B.보험사코드
						                                          AND C.사원코드   = B.사원코드						
						                                        )
   ---------------------------------------------------------------------------------//끝

   --3.분급대상자 적용
   UPDATE A
      SET A.분급대상자 = 'Y'
	     ,A.분급대상자_기간 = LEFT(B.계약시작일,6) + ' - ' + LEFT(ISNULL(B.계약종료일,'999912'),6)
     FROM #대상자 A
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'R'   --분급대상
		                                    AND (@종료지급년월 BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))

   --4.갱신불가자 적용
   UPDATE A
      SET A.갱신불가자 = 'Y'
	     ,A.갱신불가자_기간 = LEFT(B.계약시작일,6) + ' - ' + LEFT(ISNULL(B.계약종료일,'999912'),6)
     FROM #대상자 A
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'J'   --갱신불가
		                                    AND (@종료지급년월 BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))

   --5.증액불가자 적용
   UPDATE A
      SET A.증액불가자 = 'Y'
	     ,A.갱신불가자_기간 = LEFT(B.계약시작일,6) + ' - ' + LEFT(ISNULL(B.계약종료일,'999912'),6)
     FROM #대상자 A
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'L'   --증액불가
		                                    AND (@종료지급년월 BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))
											  
   --6.갱신거부자 적용
   UPDATE A
      SET A.갱신거부자 = 'Y'
	     ,A.갱신거부자_기간 = LEFT(B.계약시작일,6) + ' - ' + LEFT(ISNULL(B.계약종료일,'999912'),6)
     FROM #대상자 A
	      INNER JOIN 사원_FP입보관리 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.가입방식 = 'K'   --갱신거부
		                                    AND (@종료지급년월 BETWEEN LEFT(B.계약시작일,6) AND LEFT(ISNULL(B.계약종료일,'999912'),6))
											
   --7.증액거부자 적용  : ?

   --8.SS대상자 
   UPDATE A
      SET A.SS대상자 = 'Y'
	     ,A.정착지원액 = (CASE WHEN ISNULL(B.FACT1,'') = '' THEN 0
		                       ELSE CONVERT(NUMERIC(18,0),REPLACE(REPLACE(REPLACE(B.FACT1,'','0'),',',''),'/',''))
				               END)
     FROM #대상자 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.구분코드 = '04'  --SpecialSubsidy(SpecialSubsidyAmount)

   --8.SSPLUS대상자 
   UPDATE A
      SET A.SSPLUS대상자 = 'Y'
     FROM #대상자 A
	      INNER JOIN 사원_수수료계산요소 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                    AND B.Fact1 = 'Y' AND B.구분코드 = '07'  --'SSPlusPromotion'
   /******************************************************************************************************
                                      1. 대상자 조회 (끝)    
   *******************************************************************************************************/	

   /******************************************************************************************************
                            2. 대상자의 총지급수수료 내역 조회 (시작)
   *******************************************************************************************************/	
	--2-1.수수료 결과값 임시 저장
	SELECT	  A.지급년월,A.사원코드,B.MetCode,C.사원명             
			 ,B.본부명,B.지점명,B.팀명
			 ,B.직급명,B.직책명
			 ,C.위촉일자			 
			 ,(CASE WHEN (ISNULL(C.해촉일자,'') <> '' AND LEFT(C.해촉일자,6) <= A.지급년월) THEN C.해촉일자 ELSE '' END) AS 해촉일자  --지급년월기준으로 보여짐
			 ,dbo.UFN_GET_위촉차월수(A.사원코드, LEFT(A.지급년월,6)+'01') AS 위촉차월수
			 ,ISNULL(dbo.UFN_GET_NMCODE('HU202', C.재직구분),'') AS 재직구분명

			 ,B.분급대상자    --, B.분급대상자_기간
			 ,B.갱신불가자    --, B.갱신불가자_기간
			 ,B.증액불가자    --, B.증액불가자_기간
			 			      
			 ,B.갱신거부자    --, B.갱신거부자_기간
			 ,B.증액거부자    --, B.증액거부자_기간
			 ,B.SS대상자      --, B.정착지원액
			 ,B.SSPLUS대상자

			 ,A.수수료합계 AS 금월수당계
	         ,A.당월수입금액 AS 금월수입금액
			 ,A.소득금액
			 ,A.세전지급액 AS 과세표준금액
			 ,A.소득세 AS 사업소득세
			 ,A.주민세 AS 지방소득세,
			 (A.소득세+A.주민세) AS 세금계
			 ,A.기타공제합계   AS 공제금액합계
			 ,A.전월미환수합계 AS 전월미환수
			 ,A.당월환수금액 AS 당월미환수
			 ,A.실지급액
    INTO    #수수료결과
	FROM	수수료집계_사원 AS A (NOLOCK)
	        INNER JOIN #대상자 B ON A.사원코드 = B.사원코드	
			INNER JOIN 사원마스터 C ON A.사원코드 = C.사원코드			
	WHERE	A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월

	DROP TABLE #대상자;
   /******************************************************************************************************
                            2. 대상자의 총지급수수료 내역 조회 (끝)
   *******************************************************************************************************/	
     
   /******************************************************************************************************
                               10. 생보/손보지급 자료생성 (시작)
   *******************************************************************************************************/	
   SELECT @칼럼생성쿼리 = '', @계산쿼리 = '', @칼럼합산생성쿼리 = '';
   TRUNCATE TABLE #임시칼럼;
      
   --1.[생보 : 지급/환수]대상자료 조회
   -------------------------------------------------------------------//시작 		
   --1.메트라이프+타생보 생명 
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT DISTINCT '['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+']' AS 필드명
     				,A.수수료명,'' AS 실제칼럼명,A.수수료코드 AS 필드_수수료코드,A.보험사코드 AS 필드_보험사코드,A.구분,'' AS 구분코드
                
				,(CASE WHEN A.구분 = '지급' THEN 1 ELSE 5 END) AS 정렬순서1
				,(CASE WHEN A.보험사코드 = 'ISR112'  THEN 10 ELSE B.NO_SORT END) AS 정렬순서2
   				,(CASE WHEN A.수수료코드 = 'MT00001' THEN 90 ELSE B.NO_SORT END) AS 정렬순서3  --커미션수수료를 제일 먼저 보여주기 위하여
   				,'ISNULL(['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+'],0)' AS 합산필드명
     FROM Pay_지급수수료_수수료합계 A (NOLOCK)
          INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.STR_RELATION2 = 'L'  --생보
    WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND A.구분 IN ('지급','환수')
   
   --2.생보(지급)합계 자료 조회 : 칼럼만 순서대로 생성하기 위함 (고정값임)
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT '[생보지급합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[생보지급합계]' AS 필드명
     	 ,'' AS 수수료명
		 ,'' AS 실제칼럼명
		 ,'' AS 필드_수수료코드
		 ,'' AS 필드_보험사코드
		 ,'지급' AS 구분
		 ,'합계' AS 구분코드
         ,1 AS 정렬순서1
         ,799  AS 정렬순서2
         ,799 AS 정렬순서3
         ,''  AS 합산필드명

   --3.생보(환수)급합계 자료 조회 : 칼럼만 순서대로 생성하기 위함 (고정값임)
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT '[생보환수합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[생보환수합계]' AS 필드명
     	 ,'' AS 수수료명
		 ,'' AS 실제칼럼명
		 ,'' AS 필드_수수료코드
		 ,'' AS 필드_보험사코드
		 ,'환수' AS 구분
		 ,'합계' AS 구분코드
         ,5   AS 정렬순서1
         ,899 AS 정렬순서2
         ,899 AS 정렬순서3
         ,''  AS 합산필드명     
   -------------------------------------------------------------------//끝

   --2.[손보 : 지급/환수]대상자료 조회
   -------------------------------------------------------------------//시작 	
   --1.타손보 생명 
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT DISTINCT '['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+']' AS 필드명
     				,A.수수료명,'' AS 실제칼럼명,A.수수료코드 AS 필드_수수료코드,A.보험사코드 AS 필드_보험사코드,A.구분,'' AS 구분코드
                
				,(CASE WHEN A.구분 = '지급' THEN 10 ELSE 50 END) AS 정렬순서1
				,(CASE WHEN A.보험사코드 = 'ISR112'  THEN 50 ELSE B.NO_SORT END) AS 정렬순서2
   				,(CASE WHEN A.수수료코드 = 'MT00001' THEN 90 ELSE B.NO_SORT END) AS 정렬순서3  --커미션수수료를 제일 먼저 보여주기 위하여
   				,'ISNULL(['+B.NM_CODE+'_'+A.수수료명+'_'+A.구분+'],0)' AS 합산필드명
     FROM Pay_지급수수료_수수료합계 A (NOLOCK)
          INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01' AND B.STR_RELATION2 = 'N'  --손보
    WHERE A.지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND A.구분 IN ('지급','환수')
   
   --2.손보(지급)합계 자료 조회 : 칼럼만 순서대로 생성하기 위함 (고정값임)
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT '[손보지급합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[손보지급합계]' AS 필드명
     	 ,'' AS 수수료명
		 ,'' AS 실제칼럼명
		 ,'' AS 필드_수수료코드
		 ,'' AS 필드_보험사코드
		 ,'지급' AS 구분
		 ,'합계' AS 구분코드
         ,10     AS 정렬순서1
         ,799    AS 정렬순서2
         ,799    AS 정렬순서3
         ,''     AS 합산필드명

   --3.손보(환수)급합계 자료 조회 : 칼럼만 순서대로 생성하기 위함 (고정값임)
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT '[손보환수합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[손보환수합계]' AS 필드명
     	 ,'' AS 수수료명
		 ,'' AS 실제칼럼명
		 ,'' AS 필드_수수료코드
		 ,'' AS 필드_보험사코드
		 ,'환수' AS 구분
		 ,'합계' AS 구분코드
         ,50     AS 정렬순서1
         ,899    AS 정렬순서2
         ,899    AS 정렬순서3
         ,''     AS 합산필드명 
   -------------------------------------------------------------------//끝

   DECLARE JIGUB CURSOR FOR

        --대상자 조회
        SELECT 필드_생성명,필드명,수수료명,실제칼럼명,필드_수수료코드,필드_보험사코드,구분,구분코드,합산필드명,정렬순서1,정렬순서2,정렬순서3
		  FROM #임시칼럼
		 ORDER BY 정렬순서1,정렬순서2,정렬순서3,필드_수수료코드 DESC
		  		    
        OPEN JIGUB; 
		FETCH JIGUB INTO  @필드_생성명,@필드명,@수수료명,@실제칼럼명,@필드_수수료코드,@필드_보험사코드,@구분,@구분코드,@합산필드명,@정렬순서1,@정렬순서2,@정렬순서3
       	     
		WHILE(@@fetch_status <> -1)
		BEGIN           
			 --1.칼럼 생성
			 SET @칼럼생성쿼리 = @칼럼생성쿼리 + ' ALTER TABLE #수수료결과 ADD '+@필드_생성명

			 --2.자료 UPDATE
			 IF @구분코드 <> '합계'
			 BEGIN
			      IF @칼럼합산생성쿼리 = '' SET @칼럼합산생성쿼리 = @합산필드명
				  ELSE SET @칼럼합산생성쿼리 = @칼럼합산생성쿼리 +'+'+ @합산필드명;

			      SET @계산쿼리 = @계산쿼리
			                     +' UPDATE A SET '+@필드명+' = B.지급액 '
		                         +' FROM #수수료결과 A '
			      	             +' INNER JOIN Pay_지급수수료_수수료합계 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '									   
			      	             +' AND B.보험사코드 ='''+@필드_보험사코드+''''
								 +' AND B.수수료코드 ='''+@필드_수수료코드+''''
								 +' AND B.수수료명 ='''+@수수료명+''''
			      	             +' AND B.구분 = '''+@구분+''''
								 +' ; '
			 END
			 ELSE IF @구분코드 = '합계'
			 BEGIN
			      IF @칼럼합산생성쿼리 <> ''
				  BEGIN
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = '+@칼럼합산생성쿼리
		                              +' FROM #수수료결과 A ; '
                  END
                  --초기화 시켜야 함
				  SET @칼럼합산생성쿼리 = '';
			 END
			 FETCH JIGUB INTO  @필드_생성명,@필드명,@수수료명,@실제칼럼명,@필드_수수료코드,@필드_보험사코드,@구분,@구분코드,@합산필드명,@정렬순서1,@정렬순서2,@정렬순서3
		END
       	     
		CLOSE JIGUB;
		DEALLOCATE JIGUB;  
	   
	   EXEC(@칼럼생성쿼리);
	   EXEC(@계산쿼리);
   /******************************************************************************************************
                               10. 생보/손보지급 자료생성 (끝)
   *******************************************************************************************************/	

   /******************************************************************************************************
                            20. 기타공제,조서상선지급(생보/손보) 자료생성 (시작)
   10001:기타공제,10002:조서상선지급(생보),10003:조서상선지급(손보)
   *******************************************************************************************************/	
   SELECT @칼럼생성쿼리 = '', @계산쿼리 = '';
   TRUNCATE TABLE #임시칼럼;
   TRUNCATE TABLE #지급공제합;

   --0.대상자료 조회
   -------------------------------------------------------------------//시작
   --0.중복값 존재함으로 SUM 처리
   INSERT #지급공제합(지급년월, 구분코드, 사원코드, 구분명, 지급공제항목, 지급공제액)
   SELECT 지급년월, 구분코드, 사원코드, 구분명, 지급공제항목, SUM(지급공제액) AS 지급공제액
     FROM Pay_지급수수료_예외처리_지급공제 (NOLOCK)
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
    GROUP BY 지급년월, 구분코드, 사원코드, 구분명, 지급공제항목

   --1-1.조서상선지급(생보) 자료 조회
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT DISTINCT '['+구분명+'_'+지급공제항목+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+구분명+'_'+지급공제항목+']' AS 필드명		                
   				,지급공제항목,구분코드,'' AS 실제칼럼명
				,1 AS 정렬순서1   --,'ISNULL(['+구분명+'_'+지급공제항목+'],0)' AS 합산필드명
     FROM Pay_지급수수료_예외처리_지급공제 (NOLOCK)
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND 구분코드 = '10002'
   
   --1-2.조서상선지급(생보) 합계 자료 조회 : 칼럼만 순서대로 생성하기 위함 : 데이터가 없어도 해당 칼럼은 존재해야 함.
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT  '[조서상선지급(생보)합계] NUMERIC(18,0) NULL;' AS 필드_생성명
          ,'[조서상선지급(생보)합계]' AS 필드명
          ,'합계' AS 지급공제항목
		  ,'합계' AS 구분코드
		  ,'조서상선지급_생보' AS 실제칼럼명  --※명칭 수정금지   
		  ,2 AS 정렬순서1 --,'ISNULL(['+구분명+'합계],0)' AS 합산필드명
      
   --1-3.조서상선지급(손보) 자료 조회
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT DISTINCT '['+구분명+'_'+지급공제항목+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+구분명+'_'+지급공제항목+']' AS 필드명
                   ,지급공제항목,구분코드,'' AS 실제칼럼명   
				   ,3 AS 정렬순서1 --,'ISNULL(['+구분명+'_'+지급공제항목+'],0)' AS 합산필드명
     FROM Pay_지급수수료_예외처리_지급공제 (NOLOCK)
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND 구분코드 = '10003'
   
   --1-4.조서상선지급(손보) 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 데이터가 없어도 해당 칼럼은 존재해야 함.
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT '[조서상선지급(손보)합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[조서상선지급(손보)합계]' AS 필드명
         ,'합계' AS 지급공제항목
		 ,'합계' AS 구분코드
		 ,'조서상선지급_손보' AS 실제칼럼명  --※명칭 수정금지   
		 ,4 AS 정렬순서1 --,'ISNULL(['+구분명+'합계],0)' AS 합산필드명

      --1-5.조서상선지급(생보+손보) 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 데이터가 없어도 해당 칼럼은 존재해야 함.
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT '[조서상선지급] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[조서상선지급]' AS 필드명
         ,'합계' AS 지급공제항목
		 ,'합계' AS 구분코드
		 ,'조서상선지급합계' AS 실제칼럼명   --※명칭 수정금지
		 ,5 AS 정렬순서1 --,'ISNULL(['+구분명+'합계],0)' AS 합산필드명
     
   
   --1-6.기타공제 자료 조회
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT DISTINCT '['+구분명+'_'+지급공제항목+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+구분명+'_'+지급공제항목+']' AS 필드명
                   ,지급공제항목,구분코드,'' AS 실제칼럼명  
				   ,6 AS 정렬순서1 --,'ISNULL(['+구분명+'_'+지급공제항목+'],0)' AS 합산필드명
     FROM Pay_지급수수료_예외처리_지급공제 (NOLOCK)
    WHERE 지급년월 BETWEEN @시작지급년월 AND @종료지급년월
      AND 구분코드 = '10001'
   
   --1-7.기타공제 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 데이터가 없어도 해당 칼럼은 존재해야 함.
   INSERT #임시칼럼(필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1)
   SELECT '[기타공제합계] NUMERIC(18,0) NULL;' AS 필드_생성명
         ,'[기타공제합계]' AS 필드명
         ,'합계' AS 지급공제항목
		 ,'합계' AS 구분코드
		 ,'기타공제합계' AS 실제칼럼명    --※명칭 수정금지
	     ,7 AS 정렬순서1 --,'ISNULL(['+구분명+'합계],0)' AS 합산필드명
   -------------------------------------------------------------------//끝

   DECLARE ETC_GONGJE CURSOR FOR

        --대상자 조회
        SELECT 필드_생성명,필드명,지급공제항목,구분코드,실제칼럼명,정렬순서1
		  FROM #임시칼럼
		 ORDER BY 정렬순서1
				    
        OPEN ETC_GONGJE; 
		FETCH ETC_GONGJE INTO  @필드_생성명,@필드명,@지급공제항목,@구분코드,@실제칼럼명,@정렬순서1
       	     
		WHILE(@@fetch_status <> -1)
		BEGIN           
			 --1.칼럼 생성
			 SET @칼럼생성쿼리 = @칼럼생성쿼리 + ' ALTER TABLE #수수료결과 ADD '+@필드_생성명

			 --2.자료 UPDATE
			 IF @구분코드 <> '합계'
			 BEGIN
			      --IF @칼럼합산생성쿼리 = '' SET @칼럼합산생성쿼리 = @합산필드명
				  --ELSE SET @칼럼합산생성쿼리 = @칼럼합산생성쿼리 +'+'+ @합산필드명;

			      SET @계산쿼리 = @계산쿼리
			                     +' UPDATE A SET '+@필드명+' = B.지급공제액 '
		                         +' FROM #수수료결과 A '
								 +' INNER JOIN #지급공제합 B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 ' --중복값 존해함으로 대체
			      	             --+' INNER JOIN Pay_지급수수료_예외처리_지급공제 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
			      	             +' AND B.구분코드 ='''+@구분코드+''''
			      	             +' AND B.지급공제항목 = '''+@지급공제항목+''''
			      	             +' AND ISNULL(B.지급공제액,0) <> 0 ;'  -- 금액 <> 0 인 가져오기...
			 END	
			 ELSE IF @구분코드 = '합계'
			 BEGIN
			      SET @계산쿼리 = @계산쿼리
			                     +' UPDATE A SET '+@필드명+' = ISNULL(B.'+@실제칼럼명+',0)'
		                         +' FROM #수수료결과 A '
			      	             +' INNER JOIN 수수료집계_사원 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
			      	             +' AND ISNULL(B.'+@실제칼럼명+',0) <> 0 ;'
			 END
			 FETCH ETC_GONGJE INTO  @필드_생성명,@필드명,@지급공제항목,@구분코드,@실제칼럼명,@정렬순서1
		END
       	     
		CLOSE ETC_GONGJE;
		DEALLOCATE ETC_GONGJE;  
	   
	   EXEC(@칼럼생성쿼리);
	   EXEC(@계산쿼리);
   /******************************************************************************************************
                            20. 기타공제,조서상선지급(생보/손보) 자료생성 (끝)
   *******************************************************************************************************/	

   TRUNCATE TABLE #지급공제합;
   /******************************************************************************************************
                               30. 적립/적립지급 자료생성 (시작)
   --1.[증권번호별 TABLE] 신인정착수당TA(MT00025),타생보TA 분급적립(MT00027) 적립
   --2.[인명별 TABLE] 적립자료 추출
   *******************************************************************************************************/	
   SELECT @칼럼생성쿼리 = '', @계산쿼리 = '', @칼럼합산생성쿼리 = '';
   TRUNCATE TABLE #임시칼럼;
      
   --1.[적립]대상자료 조회
   -------------------------------------------------------------------//시작 		
   --1.Commission적립,PB적립,신인성과적립,Risk적립,Allowance적립,타원수사적립
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT DISTINCT '['+LTRIM(RTRIM(A.NM_CODE))+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+LTRIM(RTRIM(A.NM_CODE))+']' AS 필드명
     			  ,LTRIM(RTRIM(A.NM_CODE)) AS 수수료명, LTRIM(RTRIM(ISNULL(A.STR_RELATION3,''))) AS 필드_수수료코드
				  ,(CASE WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB적립'     THEN '적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB적립지급' THEN '적립지급' 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB갱신적립'     THEN '갱신적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB갱신적립지급' THEN '갱신적립지급'
				         ELSE LTRIM(RTRIM(A.NM_CODE)) 
						 END) AS 구분
                  ,'' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,A.NO_SORT AS 정렬순서2
   				  ,90        AS 정렬순서3
   				  ,'ISNULL(['+LTRIM(RTRIM(A.NM_CODE))+'],0)' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
      AND LTRIM(RTRIM(A.STR_RELATION1)) IN ('적립','적립지급')
	  
   --2.당월적립 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 명칭 표현때문에.
  INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
  SELECT DISTINCT '[당월'+LTRIM(RTRIM(A.STR_RELATION1))+'] NUMERIC(18,0) NULL;' AS 필드_생성명
                  ,'[당월'+LTRIM(RTRIM(A.STR_RELATION1))+']' AS 필드명
     			  ,LTRIM(RTRIM(A.STR_RELATION1)) AS 수수료명
				  ,'합계' AS 필드_수수료코드
				  ,''     AS 구분
                  ,'합계' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,999 AS 정렬순서2
   				  ,999 AS 정렬순서3
   				  ,'' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
      AND LTRIM(RTRIM(A.STR_RELATION1)) = '적립'

  --3.당월적립 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 명칭 표현때문에.
  INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
  SELECT DISTINCT '['+LTRIM(RTRIM(A.STR_RELATION1))+'] NUMERIC(18,0) NULL;' AS 필드_생성명
                  ,'['+LTRIM(RTRIM(A.STR_RELATION1))+']' AS 필드명
     			  ,LTRIM(RTRIM(A.STR_RELATION1)) AS 수수료명
				  ,'합계' AS 필드_수수료코드
				  ,''     AS 구분
                  ,'합계' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,999 AS 정렬순서2
   				  ,999 AS 정렬순서3
   				  ,'' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
      AND LTRIM(RTRIM(A.STR_RELATION1)) = '적립지급'
   -------------------------------------------------------------------//끝

   --1.Commission적립/타원수사적립 금액 임시 저장
   -------------------------------------------------------------------//시작
   --1-1.Commission적립 : 사원별 SUM값 임시 저장
   --    Commission적립 : MT00023, Commission적립지급 : MT00024
   INSERT #임시합계(지급년월,사원코드,수수료코드,지급구분,지급액)
   SELECT B.지급년월,B.사원코드,B.수수료코드,B.수수료명,SUM(B.지급액) AS 지급액
     FROM #수수료결과 A
         INNER JOIN Pay_지급수수료_증권번호별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드
                       AND B.수수료코드 IN ('MT00023','MT00024') AND B.수수료명 IN ('Commission적립','Commission적립지급')
   GROUP BY B.지급년월,B.사원코드,B.수수료코드,B.수수료명

   --1-2.타원수사적립 : 사원별 SUM값 임시 저장
   INSERT #임시합계(지급년월,사원코드,수수료코드,지급구분,지급액)
   SELECT B.지급년월,B.사원코드,B.수수료코드,B.지급구분,SUM(B.적립액) AS 지급액
     FROM #수수료결과 A
         INNER JOIN Pay_수입수수료_수수료적립 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드
                       AND B.지급구분 IN ('타원수사적립','타원수사적립지급')
   GROUP BY B.지급년월,B.사원코드,B.수수료코드,B.지급구분
   -------------------------------------------------------------------//끝

   DECLARE SAVING CURSOR FOR

        --대상자 조회
        SELECT 필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명
		  FROM #임시칼럼
		 ORDER BY 정렬순서1,정렬순서2,정렬순서3 
		  		    
        OPEN SAVING; 
		FETCH SAVING INTO  @필드_생성명,@필드명,@수수료명,@필드_수수료코드,@구분,@구분코드,@정렬순서1,@정렬순서2,@정렬순서3,@합산필드명
       	     
		WHILE(@@fetch_status <> -1)
		BEGIN           
			 --1.칼럼 생성
			 SET @칼럼생성쿼리 = @칼럼생성쿼리 + ' ALTER TABLE #수수료결과 ADD '+@필드_생성명

			 --2.자료 UPDATE
			 IF @구분코드 <> '합계'
			 BEGIN
			      IF @칼럼합산생성쿼리 = '' SET @칼럼합산생성쿼리 = @합산필드명
				  ELSE SET @칼럼합산생성쿼리 = @칼럼합산생성쿼리 +'+'+ @합산필드명;
				  
			      IF @수수료명 IN ('Commission적립','Commission적립지급')
				  BEGIN
					   --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN #임시합계 B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.지급구분 ='''+@구분+''''
									  +' ; '
				  END
			      ELSE IF @수수료명 NOT IN ('Commission적립','Commission적립지급','타원수사적립','타원수사적립지급')
				  BEGIN
				      --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN Pay_지급수수료_인명별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.수수료코드 ='''+@필드_수수료코드+''''
				       			      +' AND B.구분 ='''+@구분+''''
									  +' ; '
				  END
			      ELSE IF @수수료명 IN ('타원수사적립','타원수사적립지급')
				  BEGIN
				      --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN #임시합계 B  ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.지급구분 ='''+@구분+''''
									  +' ; '
				  END
			 END
			 ELSE IF @구분코드 = '합계'
			 BEGIN
			      IF @수수료명 = '적립' --당월적립 합계인 경우(이희동 : 실지급액에서 150만 적립제외 이므로)
				  BEGIN
                       SET @계산쿼리 =  @계산쿼리 
					                   +' UPDATE A '
	                                   --+' SET A.총적립 = ISNULL(B.당월적립액,0) '
									   +' SET '+@필드명+' = ISNULL(B.당월적립액,0) '
                                       +' FROM #수수료결과 A '
                                       +' INNER JOIN 수수료집계_사원 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
	                                   +'       AND ISNULL(B.당월적립액,0) <> 0 ;  '
				  END
				  ELSE --적립지급합계인 경우
				  BEGIN
			            SET @계산쿼리 = @계산쿼리
			                           +' UPDATE A SET '+@필드명+' = '+@칼럼합산생성쿼리
		                               +' FROM #수수료결과 A ; '
				  END
                  --초기화 시켜야 함
				  SET @칼럼합산생성쿼리 = '';
			 END
			 FETCH SAVING INTO  @필드_생성명,@필드명,@수수료명,@필드_수수료코드,@구분,@구분코드,@정렬순서1,@정렬순서2,@정렬순서3,@합산필드명
		END
       	     
		CLOSE SAVING;
		DEALLOCATE SAVING;  
	   
	   EXEC(@칼럼생성쿼리);
	   EXEC(@계산쿼리);
	   

   TRUNCATE TABLE #임시합계;

    --[총적립] 칼럼 생성 및 자료 설정
    --------------------------------------------------------------------------//시작
	SET @칼럼생성쿼리 = ' ALTER TABLE #수수료결과 ADD [총 적립] NUMERIC(18,0) NULL; '

	--자료 설정
    SET @계산쿼리 =  ' UPDATE A '
	                +' SET [총 적립] = ISNULL(B.당월적립합계,0) '
                    +' FROM #수수료결과 A '
                    +' INNER JOIN 수수료집계_사원 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
	                +'       AND ISNULL(B.당월적립합계,0) <> 0 ;  '

    EXEC(@칼럼생성쿼리);
    EXEC(@계산쿼리);
    --------------------------------------------------------------------------//끝
   /******************************************************************************************************
                               30. 적립/적립지급 자료생성 (끝)
   *******************************************************************************************************/	

   
   /******************************************************************************************************
                               40. 분급적립/분급적립지급 자료생성 (시작)
   --1.[증권번호별 TABLE] 신인정착수당TA(MT00025),타생보TA 분급적립(MT00027) 적립
   --2.[인명별 TABLE] 적립자료 추출
   *******************************************************************************************************/	
   SELECT @칼럼생성쿼리 = '', @계산쿼리 = '', @칼럼합산생성쿼리 = '';
   TRUNCATE TABLE #임시칼럼;
      
   --1.[분급적립]대상자료 조회
   -------------------------------------------------------------------//시작 		
   --1.분급적립/분급적립지급
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
   SELECT DISTINCT '['+LTRIM(RTRIM(A.NM_CODE))+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+LTRIM(RTRIM(A.NM_CODE))+']' AS 필드명
     			  ,LTRIM(RTRIM(A.NM_CODE)) AS 수수료명, LTRIM(RTRIM(ISNULL(A.STR_RELATION3,''))) AS 필드_수수료코드
				  ,(CASE WHEN LTRIM(RTRIM(A.NM_CODE)) = 'TA분급적립'     THEN '신인정착지원수당 I분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'TA분급적립지급' THEN '신인정착지원수당 I분급적립지급' 	                     
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = '타생보TA분급적립'                 THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = '타생보TA분급적립지급'             THEN '분급적립지급' 						 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) IN ('타생보MB분급적립','타생보M.B분급적립')          THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) IN ('타생보MB분급적립지급','타생보M.B분급적립지급')  THEN '분급적립지급' 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB분급적립'                       THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'PB분급적립지급'                   THEN '분급적립지급' 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = 'Mentoring Bonus분급적립'          THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'Mentoring Bonus분급적립지급'      THEN '분급적립지급' 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = 'MP Override분급적립'              THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = 'MP Override분급적립지급'          THEN '분급적립지급' 
						 WHEN LTRIM(RTRIM(A.NM_CODE)) = '타원수사 MP Override분급적립'     THEN '분급적립' 
				         WHEN LTRIM(RTRIM(A.NM_CODE)) = '타원수사 MP Override분급적립지급' THEN '분급적립지급' 

				         ELSE LTRIM(RTRIM(A.NM_CODE)) 
						 END) AS 구분
                  ,'' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '분급적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,A.NO_SORT AS 정렬순서2
   				  ,90        AS 정렬순서3
   				  ,'ISNULL(['+LTRIM(RTRIM(A.NM_CODE))+'],0)' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
	  AND LTRIM(RTRIM(A.STR_RELATION1)) IN ('분급적립','분급적립지급')
      	  
   --2.당월분급적립 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 명칭때문에 분리
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
  SELECT DISTINCT '[당월'+LTRIM(RTRIM(A.STR_RELATION1))+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'[당월'+LTRIM(RTRIM(A.STR_RELATION1))+']' AS 필드명
     			  ,'합계' AS 수수료명, '합계' AS 필드_수수료코드
				  ,''     AS 구분
                  ,'합계' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '분급적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,999 AS 정렬순서2
   				  ,999 AS 정렬순서3
   				  ,'' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
      AND LTRIM(RTRIM(A.STR_RELATION1)) = '분급적립'

   --3.당월분급적립 합계자료 조회 : 칼럼만 순서대로 생성하기 위함 : 명칭때문에 분리
   INSERT #임시칼럼(필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명)
  SELECT DISTINCT '['+LTRIM(RTRIM(A.STR_RELATION1))+'] NUMERIC(18,0) NULL;' AS 필드_생성명,'['+LTRIM(RTRIM(A.STR_RELATION1))+']' AS 필드명
     			  ,'합계' AS 수수료명, '합계' AS 필드_수수료코드
				  ,''     AS 구분
                  ,'합계' AS 구분코드
				  ,(CASE WHEN LTRIM(RTRIM(A.STR_RELATION1)) = '분급적립' THEN 10 ELSE 20 END) AS 정렬순서1
				  ,999 AS 정렬순서2
   				  ,999 AS 정렬순서3
   				  ,'' AS 합산필드명
     FROM SY_HRCODE A (NOLOCK)
    WHERE A.CL_CODE = 'IS901'
      AND LTRIM(RTRIM(A.STR_RELATION1)) = '분급적립지급'

  --4.명칭 변경작업
  UPDATE A
     SET A.필드_생성명 = REPLACE(필드_생성명,'타생보MB분급적립','타생보M.B분급적립')
	    ,A.필드명      = REPLACE(필드명,'타생보MB분급적립','타생보M.B분급적립')
		,A.수수료명    = REPLACE(수수료명,'타생보MB분급적립','타생보M.B분급적립')
		,A.합산필드명  = REPLACE(합산필드명,'타생보MB분급적립','타생보M.B분급적립')
	FROM #임시칼럼 A
   WHERE 수수료명 IN ('타생보MB분급적립','타생보MB분급적립지급')
   -------------------------------------------------------------------//끝

   --1.분급적립/분급적립지급 금액 임시 저장
   -------------------------------------------------------------------//시작
   --1-1.사원별 SUM값 임시 저장
   --    신인정착지원수당 I(TA)분급적립(MT00025), 신인정착지원수당 I(TA)분급적립지급(MT00026)
   --    타생보TA분급적립(MT00027), 타생보TA분급적립지급(MT00028)
   INSERT #임시합계(지급년월,사원코드,수수료코드,지급구분,지급액)
   SELECT B.지급년월,B.사원코드,B.수수료코드,B.수수료명,SUM(B.지급액) AS 지급액
     FROM #수수료결과 A
         INNER JOIN Pay_지급수수료_증권번호별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드
                       AND B.수수료코드 IN ('MT00025','MT00026','MT00027','MT00028')
   GROUP BY B.지급년월,B.사원코드,B.수수료코드,B.수수료명

   --1-2.MP Override(생보) :MT00010,MP Override(손보) :MT00011 제외
   INSERT #임시합계(지급년월,사원코드,수수료코드,지급구분,구분,지급액)
   SELECT B.지급년월,B.사원코드,B.수수료코드,B.수수료명,B.구분,SUM(B.지급액) AS 지급액
     FROM #수수료결과 A
         INNER JOIN Pay_지급수수료_인명별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드
                       AND B.구분 IN ('분급적립','분급적립지급')
					   AND B.수수료코드 NOT IN ('MT00010','MT00011')
   GROUP BY B.지급년월,B.사원코드,B.수수료코드,B.수수료명,B.구분

   --1-3.MP Override(생보) :MT00010,MP Override(손보):MT00011  -> 하나로 표시 함으로
   INSERT #임시합계(지급년월,사원코드,수수료코드,지급구분,구분,지급액)
   SELECT B.지급년월,B.사원코드,'' AS 수수료코드
          ,(CASE WHEN B.구분 = '분급적립' 
		         THEN '타원수사 MP Override분급적립' 
				 ELSE '타원수사 MP Override분급적립지급' 
				 END) AS 수수료명
          ,B.구분
		  ,SUM(B.지급액) AS 지급액
     FROM #수수료결과 A
         INNER JOIN Pay_지급수수료_인명별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드
                       AND B.구분 IN ('분급적립','분급적립지급')
					   AND B.수수료코드 IN ('MT00010','MT00011')
   GROUP BY B.지급년월,B.사원코드,B.구분
   -------------------------------------------------------------------//끝

   DECLARE DISTRIB CURSOR FOR

        --대상자 조회
        SELECT 필드_생성명,필드명,수수료명,필드_수수료코드,구분,구분코드,정렬순서1,정렬순서2,정렬순서3,합산필드명
		  FROM #임시칼럼
		 ORDER BY 정렬순서1,정렬순서2,정렬순서3 
		  		    
        OPEN DISTRIB; 
		FETCH DISTRIB INTO  @필드_생성명,@필드명,@수수료명,@필드_수수료코드,@구분,@구분코드,@정렬순서1,@정렬순서2,@정렬순서3,@합산필드명
       	     
		WHILE(@@fetch_status <> -1)
		BEGIN           
			 --1.칼럼 생성
			 SET @칼럼생성쿼리 = @칼럼생성쿼리 + ' ALTER TABLE #수수료결과 ADD '+@필드_생성명

			 --2.자료 UPDATE
			 IF @구분코드 <> '합계'
			 BEGIN
			      IF @칼럼합산생성쿼리 = '' SET @칼럼합산생성쿼리 = @합산필드명
				  ELSE SET @칼럼합산생성쿼리 = @칼럼합산생성쿼리 +'+'+ @합산필드명;
				  
			      --IF @수수료명 IN ('신인정착지원수당 I분급적립','신인정착지원수당 I분급적립지급','타생보TA분급적립','타생보TA분급적립지급')
				  IF @필드_수수료코드 IN ('MT00025','MT00026','MT00027','MT00028')
				  BEGIN
					   --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN #임시합계 B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.수수료코드 ='''+@필드_수수료코드+''''
									  +' ; '
				  END
			      ELSE IF @필드_수수료코드 NOT IN ('MT00025','MT00026','MT00027','MT00028','')
				  BEGIN
					   --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN #임시합계 B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.수수료코드 ='''+@필드_수수료코드+''''
									  +' AND B.구분 ='''+@구분+''''
									  +' ; '
				       /*
				       --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN Pay_지급수수료_인명별항목 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.수수료코드 ='''+@필드_수수료코드+''''
				       			      +' AND B.구분 ='''+@구분+''''
									  +' ; '
                      */
				  END
			      ELSE IF @필드_수수료코드 = '' --타원수사 MP Override분급적립/타원수사 MP Override분급적립지급
				  BEGIN
					   --2.변수 저장
			           SET @계산쿼리 = @계산쿼리
			                          +' UPDATE A SET '+@필드명+' = B.지급액 '
		                              +' FROM #수수료결과 A '
			           	              +' INNER JOIN #임시합계 B ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
				       			      +' AND B.수수료코드 ='''+@필드_수수료코드+''''
									  +' AND B.구분 ='''+@구분+''''
									  +' ; '
				  END
			 END
			 ELSE IF @구분코드 = '합계'
			 BEGIN
			      SET @계산쿼리 = @계산쿼리
			                     +' UPDATE A SET '+@필드명+' = '+@칼럼합산생성쿼리
		                         +' FROM #수수료결과 A ; '

                  --초기화 시켜야 함
				  SET @칼럼합산생성쿼리 = '';
			 END
			 FETCH DISTRIB INTO  @필드_생성명,@필드명,@수수료명,@필드_수수료코드,@구분,@구분코드,@정렬순서1,@정렬순서2,@정렬순서3,@합산필드명
		END
       	     
		CLOSE DISTRIB;
		DEALLOCATE DISTRIB;  
	   
	   EXEC(@칼럼생성쿼리);
	   EXEC(@계산쿼리);

    --[총분급적립] 칼럼 생성 및 자료 설정
    --------------------------------------------------------------------------//시작
	SET @칼럼생성쿼리 = ' ALTER TABLE #수수료결과 ADD [총 분급적립] NUMERIC(18,0) NULL; '

	--자료 설정
    SET @계산쿼리 =  ' UPDATE A '
	                +' SET [총 분급적립] = ISNULL(B.당월분급적립합계,0) '
                    +' FROM #수수료결과 A '
                    +' INNER JOIN 수수료집계_사원 B (NOLOCK) ON A.지급년월 = B.지급년월 AND A.사원코드 = B.사원코드 '
	                +'       AND ISNULL(B.당월분급적립합계,0) <> 0 ;  '
    
	EXEC(@칼럼생성쿼리);
    EXEC(@계산쿼리);
    --------------------------------------------------------------------------//끝
   /******************************************************************************************************
                               40. 분급적립/분급적립지급 자료생성 (끝)
   *******************************************************************************************************/	
      
   DROP TABLE #임시칼럼;
   DROP TABLE #임시합계;
   /******************************************************************************************************
                            90. 최종 결과조회 (시작)
   *******************************************************************************************************/	
	--9.최종 결과조회
	SELECT A.*
	  FROM #수수료결과 AS A
	 ORDER BY A.지급년월 DESC,A.본부명,A.지점명,A.팀명,A.사원코드
   /******************************************************************************************************
                            90. 최종 결과조회 (끝)
   *******************************************************************************************************/
END
