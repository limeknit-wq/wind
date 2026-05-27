
/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                Commission 지급 화면 : (PayCommissionGive.xfdl) 

-- 변경이력	: 
-- 참고사항	: 인명별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_인명별항목)

-- Drop Proc P_지급수수료_PB2조회

-- EXEC P_지급수수료_PB2조회 '201811','PB2','0000000001','','ISR112','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_PB2조회]
  @지급년월         VARCHAR(6)  = '',
  @조회구분  	    VARCHAR(50) = '',   --PBII(MT00003), Mentoring Bonus(MT00005), MP Override(MT00009),...
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '',  
  @보험사코드       VARCHAR(10) = '',  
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
   SET @수수료코드 = 'MT00003';  --PBII(MT00003)

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,	
 	[수수료코드]      [VARCHAR](10) NULL,
 	[사원코드]        [VARCHAR](10) NULL,
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,
	[보험사코드]      [VARCHAR](10) NULL,
 	[증권번호]        [VARCHAR](50) NULL,
 	[계약상태]        [VARCHAR](50) NULL,
 	[회차]            [INT] DEFAULT 0,	
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,	
 	[지급율]          [FLOAT] DEFAULT 0, 	
	[유지고13회]      [NUMERIC](18, 0) DEFAULT 0,
 	[mlk지급액]       [NUMERIC](18, 0) DEFAULT 0,
 	[비고]            [VARCHAR](100) NULL,

	[직급코드]        [VARCHAR](10) NULL,
	[직책코드]        [VARCHAR](10) NULL,
	
	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  

   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   INSERT #결과(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 지급액, 지급율, 유지고13회, 비고,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.기여자사원코드, A.보험사코드, A.수수료명, 
          A.지급액, A.지급율, ROUND(CASE WHEN A.지급율 = 0 THEN 0 ELSE (A.지급액 / A.지급율) END,0,1) AS 유지고13회,
		  A.비고,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월 = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드      
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)

   --2.사원직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   /*
   IF @업적년월 < '201810'
   BEGIN
	    UPDATE #결과 SET 유지고13회 = ROUND(지급액 / 지급율,0,1)
   END
   ELSE
   BEGIN
	    --1.MLK 이관 자료 참조
        SELECT SPACE(10) AS 사원코드, LEFT(모집설계사코드,8) AS 모집설계사코드,SUM(신계약시점SC금액) AS 신계약시점SC금액, SUM(SC금액) AS SC금액
	      INTO #이관자료
          FROM 이관_MLK_증권번호별수수료내역 (NOLOCK) 
	     WHERE 마감년월 = @업적년월
	       AND FSR지급커미션 > 0
	       AND 계약커미션구분코드 = 'A'  -- PBII (13회차만 지급)
         GROUP BY LEFT(모집설계사코드,8)
	
        --2.사용인정보에 매칭되는 사원코드 설정 작업            
        UPDATE A
           SET A.사원코드 = ISNULL(B.사원코드,'')
          FROM #이관자료 A
	           INNER JOIN 사원_사용인코드 B (NOLOCK) ON A.모집설계사코드 = B.사용인코드 AND B.보험사코드 = @보험사코드
         WHERE ISNULL(A.사원코드,'') = ''

	    --3.13회유지고 설정
	    UPDATE A 
		   SET A.유지고13회 = B.SC금액
	      FROM #결과 A
	           INNER JOIN #이관자료 B ON A.사원코드 = B.사원코드

        DROP TABLE #이관자료;
   END
   */
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/

   --9.결과 조회
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료명, 
          A.지급액, (A.지급율 * 100) AS 지급율, A.비고,
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명 --업적년월 기준 조직도 조회
		  ,C.NM_CODE AS 보험사명
		  ,A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명

		  ,A.유지고13회   --PB II 조회 화면 사용
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드

END

