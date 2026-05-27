

/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                커미션 부활대체취소 화면 : (PayRevivalCancelPgm.xfdl) 
				(계약상태 = 부활/대체취소) 인 자료만 조회

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_증권번호별항목)
   
     3.커미션 관련 수수료코드
       Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)

-- Drop Proc P_지급수수료_커미션부활대체취소조회

-- EXEC P_지급수수료_커미션부활대체취소조회 '201812','부활','0000000001','','ISR112','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_커미션부활대체취소조회]
  @지급년월         VARCHAR(6)  = '',
  @조회구분  	    VARCHAR(50) = '',   --부활
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '',  
  @보험사코드       VARCHAR(10) = '',  
  @증권번호         VARCHAR(50) = '',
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
   SET @수수료코드 = 'MT00001';  --Commission(MT00001)

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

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
	[기환수액]        [NUMERIC](18, 0) DEFAULT 0,
 	[지급율]          [FLOAT] DEFAULT 0,
	[유지가감율]      [FLOAT] DEFAULT 0,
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
	
    [지급구분]        [VARCHAR] DEFAULT '1',   --1(일반), 2(고액/본인)
    [계약일자]        [VARCHAR](8) NULL,
    [납기코드]        [VARCHAR](10) NULL,  
    [납입주기]        [VARCHAR](20) NULL,   --월납,연납,
    [보종코드]        [VARCHAR](20) NULL,   --생종,생연,생보,....
    [상품명]          [VARCHAR](200) NULL, 
    [본인계약정보]    [INT] DEFAULT 0,
    [초회보험료]      [numeric](18, 0) DEFAULT 0,
    [원보험료]        [numeric](18, 0) DEFAULT 0,
    [실보험료]        [numeric](18, 0) DEFAULT 0,

	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL
 )

CREATE TABLE #부활대체취소자료(	
  [수수료코드] [varchar](10) NULL,
  [사원코드]   [varchar](10) NULL,	
  [보험사코드] [varchar](10) NULL,
  [증권번호]   [varchar](50) NULL,
  [계약상태]   [varchar](50) NULL,
  [회차]       [INT] DEFAULT 0,
  [지급액]     [numeric](18, 0) NULL
)
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장 : 지급화면에서는 (계약상태 = 부활/대체취소)인 자료만 조회
   INSERT #결과(지급년월, 사원코드, 보험사코드, 수수료코드, 수수료명, 증권번호, 계약상태, 회차, 지급액, 지급율, 유지지급율, 쉐어율, 비고,
                본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월, A.사원코드, A.보험사코드, A.수수료코드, A.수수료명, A.증권번호, A.계약상태, A.회차, 
          A.지급액, A.지급율, A.유지지급율, A.쉐어율, A.비고,
		  B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_증권번호별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                               AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 IN ('MT00001','MT00024')  --Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)
	  AND A.보험사코드 = @보험사코드
	  AND A.계약상태 IN ('부활','대체취소')
	  --AND A.비고 = '부활계산'
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
      AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
		  
   --2.사원직급/직책 설정
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))

   --3.해촉일자/해촉차월수 설정   
   UPDATE A
      SET A.위촉일자   = ISNULL(B.위촉일자,'')
	     ,A.해촉일자   = ISNULL(B.해촉일자,'')
		 ,A.위촉차월수 = (CASE WHEN ISNULL(B.위촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_위촉차월수(A.사원코드, @업적년월+'01') END) --※중요 : 업적년월기준으로 위촉차월수 계산함.
		 ,A.해촉차월수 = (CASE WHEN ISNULL(B.해촉일자,'') = '' THEN 0 ELSE dbo.UFN_GET_해촉차월수(A.사원코드, @지급년월+'01') END)
		 ,A.seed구분   = ISNULL(B.시드,'N') 
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      2. 결과 조회 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (시작)
    ******************************************************************************************************/
   --1.계약일자 기준으로 유지가감율 설정
   UPDATE A 
      SET A.본인계약정보 = B.본인계약정보  --1:본인계약
	     ,A.계약일자 = B.계약일자
	     ,A.보종코드 = B.보종코드
		 ,A.납입주기 = B.납입주기
		 ,A.상품명   = B.상품명
		 ,A.납기코드 = B.납기코드
		 ,A.실보험료 = B.실보험료
    FROM #결과 A
	     INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
	
   --2.해지/해약시.. 보험료 = 0이 될 수 있으므로 1회 보험료 재설정
   UPDATE A
      SET A.실보험료 = B.실납입보험료
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
		                                    AND B.회차 = 1 AND B.계약상태 = 'C01'  --'정상'

   --3.[지급구분] 설정 : 1(일반), 2(고액/본인), 분급(4) : 보장성 월납 100만 이상, 본인계약 체크?
   UPDATE A
      SET A.지급구분 = '2'
     FROM #결과 A
	WHERE A.본인계약정보 = 1 
	      OR (A.보종코드 IN ('생보','생종') AND A.실보험료 >= 1000000)
		
   --4.[이전] 실효/대체계약자료 불러오기
   --------------------------------------------------------------------------------------//시작   
   --1.[부활]건에 대한 이전 [실효]자료 저장
   INSERT #부활대체취소자료(사원코드,보험사코드,증권번호,계약상태,회차,지급액)
   SELECT AA.사원코드,AA.보험사코드,AA.증권번호,'부활' AS 계약상태,AA.회차,AA.지급액
     FROM Pay_지급수수료_증권번호별항목 AA (NOLOCK)
          INNER JOIN (SELECT A.사원코드,A.증권번호,A.보험사코드, MAX(A.지급년월) AS 지급년월
		                    --,MAX(A.회차) AS 회차
                        FROM Pay_지급수수료_증권번호별항목 A (NOLOCK)
                             INNER JOIN #결과 B ON A.사원코드 = B.사원코드 
	                                           AND A.증권번호 = B.증권번호 --AND A.회차 = B.회차
											   AND B.계약상태 = '부활'
                        WHERE A.지급년월 < @지급년월
						  AND A.수수료코드 = 'MT00001'  --※Commission(MT00001),Commission적립(MT00023)
						  AND A.보험사코드 = @보험사코드
						  AND A.계약상태 = '실효'
                        GROUP BY A.사원코드,A.증권번호,A.보험사코드
                        ) BB ON AA.사원코드 = BB.사원코드 AND AA.증권번호 = BB.증권번호 AND AA.보험사코드 = BB.보험사코드
						    --AND AA.회차 = BB.회차
    WHERE AA.지급년월 < @지급년월
	  AND AA.수수료코드 = 'MT00001'  --※Commission(MT00001),Commission적립(MT00023)
	  AND AA.계약상태 = '실효'
	  AND AA.지급년월 = BB.지급년월  --※최종지급년월 자료 조회

   --2.[대체취소]건에 대한 이전 [대체계약]자료 저장
   INSERT #부활대체취소자료(사원코드,보험사코드,증권번호,계약상태,회차,지급액)
   SELECT AA.사원코드,AA.보험사코드,AA.증권번호,'대체취소' AS 계약상태,AA.회차,AA.지급액
     FROM Pay_지급수수료_증권번호별항목 AA (NOLOCK)
          INNER JOIN (SELECT A.사원코드,A.증권번호,A.보험사코드, MAX(A.지급년월) AS 지급년월
		                    --,MAX(A.회차) AS 회차
                        FROM Pay_지급수수료_증권번호별항목 A (NOLOCK)
                             INNER JOIN #결과 B ON A.사원코드 = B.사원코드 
	                                           AND A.증권번호 = B.증권번호 --AND A.회차 = B.회차
											   AND B.계약상태 = '대체취소'
                        WHERE A.지급년월 < @지급년월
						  AND A.수수료코드 = 'MT00001'  --※Commission(MT00001),Commission적립(MT00023)
						  AND A.보험사코드 = @보험사코드
						  AND A.계약상태 = '대체계약'
                        GROUP BY A.사원코드,A.증권번호,A.보험사코드
                        ) BB ON AA.사원코드 = BB.사원코드 AND AA.증권번호 = BB.증권번호 AND AA.보험사코드 = BB.보험사코드
						    --AND AA.회차 = BB.회차
    WHERE AA.지급년월 < @지급년월
	  AND AA.수수료코드 = 'MT00001'  --※Commission(MT00001),Commission적립(MT00023)
	  AND AA.계약상태 = '대체계약'
	  AND AA.지급년월 = BB.지급년월  --※최종지급년월 자료 조회

   --3.금액 반영
   UPDATE A
      SET A.기환수액 = ISNULL(B.지급액,0)
     FROM #결과 A
	      INNER JOIN #부활대체취소자료 B ON A.사원코드 = B.사원코드 AND A.증권번호 = B.증권번호
		                                AND A.계약상태 = B.계약상태  --AND A.회차 = B.회차
		                                

   DROP TABLE #부활대체취소자료;
   --------------------------------------------------------------------------------------//끝

   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	
   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액, 
		  CONVERT(VARCHAR(5),(A.지급율 * 100)) AS 지급율, 
		  A.유지지급율, 
		  A.쉐어율, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
          (CASE WHEN A.지급구분 = '1' THEN '일반' ELSE '고액' END) AS 본인고액구분,
		  A.납입주기,A.보종코드,A.상품명,A.납기코드,A.기환수액,
		  SY.NM_CODE AS 보종명
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드

		  LEFT OUTER JOIN SY_HRCODE  SY (NOLOCK) ON A.보종코드 = SY.CD_CODE AND SY.CL_CODE = 'IS22'
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드

END

