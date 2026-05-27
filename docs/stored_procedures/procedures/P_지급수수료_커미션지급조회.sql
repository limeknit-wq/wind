

/***************************************************************
-- 작성일	:	2019.02.13
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                커미션 지급 화면 : (PayCommissionGivePgm.xfdl) 
                (계약상태 =정상)인 자료만 조회

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_증권번호별항목)
   
     3.커미션 관련 수수료코드
       Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)

-- Drop Proc P_지급수수료_커미션지급조회

-- EXEC P_지급수수료_커미션지급조회 '201901','지급','0000000001','','ISR112','0012479498','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_커미션지급조회]
  @지급년월         VARCHAR(6)  = '',
  @조회구분  	    VARCHAR(50) = '',   --지급
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '',  
  @보험사코드       VARCHAR(10) = '',  
  @증권번호         VARCHAR(50) = '',
  @지급구분         VARCHAR(10) = '',  --전체(A), 지급+적립지급(10), 적립(20), 적립지급(30)
  @상이자료조회     VARCHAR(1)  = '',  --Y:mlk와 mfs 지급액 상이건 조회, N : 모두 조회
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드      VARCHAR(10) = ''
	   ,@업적년월        VARCHAR(6) = ''
	   ,@업적년월말일자  VARCHAR(8) = '' ;

   --수수료코드 매칭작업
   --참고: SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' AND STR_RELATION1 = 'MET'
   SET @수수료코드 = 'MT00001';  --Commission(MT00001)

   --업적년월 말일자
   SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,@지급년월+'01'),112);
   SET @업적년월 = LEFT(@업적년월말일자,6);

   IF @지급구분 IN ('','undefined','A') SET @지급구분 = '';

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
	[해촉대상자]      [VARCHAR](1) DEFAULT 'N',

    [지급구분]        [VARCHAR] DEFAULT '1',   --1(일반), 2(고액/본인)
    [계약일자]        [VARCHAR](8) NULL,
    [납기코드]        [VARCHAR](10) NULL,  
    [납입주기]        [VARCHAR](20) NULL,   --월납,연납,
    [보종코드]        [VARCHAR](20) NULL,   --생종,생연,생보,....
    [상품명]          [VARCHAR](200) NULL, 
    [본인계약정보]    [INT] DEFAULT 0,
    [초회보험료]      [numeric](18, 0) DEFAULT 0,
    [원보험료]        [numeric](18, 0) DEFAULT 0,
    [신계약보험료]    [numeric](18, 0) DEFAULT 0,
	[신계약MC]        [numeric](18, 0) DEFAULT 0,
	[유지MC]          [numeric](18, 0) DEFAULT 0,

	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,

    [MLK지급커미션]   [numeric](18, 0) DEFAULT 0,  --MLK값
    [MLK커미션지급율] [numeric](10, 4) DEFAULT 0,
    [MLK당월납입횟수] [int] DEFAULT 0
 )

CREATE TABLE #MLK_수수료내역(
  [사원코드]              [varchar](10) NULL,
  [증권번호]              [varchar](50) NULL,  
  [모집설계사코드]        [varchar](50) NULL,
  [FSR산출커미션]         [numeric](18, 0) DEFAULT 0,
  [FSR지급커미션]         [numeric](18, 0) DEFAULT 0,
  [FSR커미션지급율]       [numeric](10, 4) DEFAULT 0,  --지급율 합계값임
  [최종납입횟수]          [int] DEFAULT 0,
  [당월납입횟수]          [int] DEFAULT 0
  )

 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      2. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장 : 지급화면에서는 (계약상태 =정상)인 자료만 조회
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
	  AND A.수수료코드 IN ('MT00001','MT00023','MT00024')  --Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)
	  AND A.보험사코드 = @보험사코드
	  AND A.계약상태 = '정상'
	  --AND A.비고 = '지급계산'
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
      AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)
		  
   --구분 : 전체(A), 지급+적립지급(10), 적립(20), 적립지급(30) 에 따른 조건값만 추출
   IF @지급구분 = '10'  DELETE FROM #결과 WHERE 수수료코드 = 'MT00023';  --적립금 자료 삭제
   IF @지급구분 = '20'  DELETE FROM #결과 WHERE 수수료코드 IN ('MT00001','MT00024');  --지급, 적립지급 자료 삭제
   IF @지급구분 = '30'  DELETE FROM #결과 WHERE 수수료코드 IN ('MT00001','MT00023');  --지급, 적립     자료 삭제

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
		 ,A.해촉대상자 = (CASE WHEN (ISNULL(B.해촉일자,'') <> '' AND LEFT(B.해촉일자,6) <= @지급년월) THEN 'Y' ELSE 'N' END)--수당지급년월기준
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
		 ,A.신계약보험료 = B.실보험료
    FROM #결과 A
	     INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
	
   --2.[신계약 보험료/MC] 설정 : 해지/해약시.. 보험료 = 0이 될 수 있으므로 1회 보험료 재설정
   UPDATE A
      SET A.신계약보험료 = B.실납입보험료
	     ,A.신계약MC     = B.MC_1차년도
		 ,A.유지MC       = B.MC_1차년도
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND B.보험사코드 = @보험사코드
		                                    AND B.회차 = 1 AND B.계약상태 = 'C01'  --'정상'

   --3.[지급구분] 설정 : 1(일반), 2(고액/본인), 분급(4) : 보장성 월납 100만 이상, 본인계약 체크?
   UPDATE A
      SET A.지급구분 = '2'
     FROM #결과 A
	WHERE A.본인계약정보 = 1 
	      OR (A.보종코드 IN ('생보','생종') AND A.신계약보험료 >= 1000000)


   --4.[유지MC] 설정
   ------------------------------------------------------------------------------//시작
   --유지MC 재계산
   UPDATE A
      --SET A.유지MC = (SELECT 유지MC FROM dbo.UFN_커미션계산_유지MC(A.보험사코드,A.증권번호,@업적년월))  --업적년월
	  SET A.유지MC = (SELECT 유지MC FROM dbo.UFN_커미션계산_유지MC(A.보험사코드,A.증권번호,@업적년월,A.해촉대상자))  --업적년월
     FROM #결과 A
	WHERE A.회차 <> 1

   --유지MC/공유율 계산
   UPDATE A
      SET A.유지MC = ROUND((A.유지MC * (A.쉐어율/100.0)),0,1)
     FROM #결과 A
	WHERE (A.쉐어율 <> 100 OR A.쉐어율 <> 0)
   ------------------------------------------------------------------------------//끝
   /******************************************************************************************************
                                      3.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                                      4.MLK 원장 자료 항목 추가 (시작)
    ******************************************************************************************************/
	--1.MLK 원장자료 저장 : 사용인정보에 매칭되는 사원코드 설정 작업
   INSERT #MLK_수수료내역(사원코드, 증권번호, 모집설계사코드, FSR산출커미션, FSR지급커미션, FSR커미션지급율, 최종납입횟수, 당월납입횟수)
   SELECT ISNULL(C.사원코드,''),
          A.증권번호, A.모집설계사코드, A.FSR산출커미션, A.FSR지급커미션, A.FSR커미션지급율, A.최종납입횟수, A.당월납입횟수
     FROM MLK_증권번호별수수료내역 A (NOLOCK)
          INNER JOIN #결과 B ON A.증권번호 = B.증권번호
		  INNER JOIN 사원_사용인코드 C (NOLOCK) ON A.모집설계사코드 = C.사용인코드 AND C.보험사코드 = @보험사코드
    WHERE A.마감년월 = @업적년월 --지급년월 -1달
      AND A.계약커미션구분코드 <> 'A'   
	  AND A.FSR지급커미션 > 0
	  
   --2.MLK 금액 설정
   UPDATE A
      SET A.MLK지급커미션   = B.FSR지급커미션
	     ,A.MLK커미션지급율 = B.FSR커미션지급율
		 ,A.MLK당월납입횟수 = B.당월납입횟수
     FROM #결과 A
	      INNER JOIN #MLK_수수료내역 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.회차 = B.최종납입횟수 AND A.사원코드 = B.사원코드
    WHERE A.수수료코드 <> 'MT00024'  --적립지급은 제외
   
   DROP TABLE #MLK_수수료내역;
   /******************************************************************************************************
                                      4.MLK 원장 자료 항목 추가 (끝)
    ******************************************************************************************************/
			
   --9.결과 조회
   --Commission(MT00001), Commission적립(MT00023), Commission적립지급(MT00024)
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액, 
		  CONVERT(VARCHAR(5),(A.지급율 * 100)) AS 지급율, 
		  A.유지지급율, 
		  A.쉐어율, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명,
          (CASE WHEN A.지급구분 = '1' THEN '일반' ELSE '고액' END) AS 본인고액구분,
		  A.납입주기,A.보종코드,A.상품명,A.납기코드,A.계약일자,
		  SY.NM_CODE AS 보종명,
		  A.신계약보험료,A.신계약MC,A.유지MC,
		  (CASE WHEN A.수수료코드 = 'MT00001' THEN '지급'
		        WHEN A.수수료코드 = 'MT00023' THEN '적립'
		        WHEN A.수수료코드 = 'MT00024' THEN '적립지급'
				ELSE '' END) AS 지급구분,

          A.MLK지급커미션, A.MLK커미션지급율,A.MLK당월납입횟수
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드

		  LEFT OUTER JOIN SY_HRCODE  SY (NOLOCK) ON A.보종코드 = SY.CD_CODE AND SY.CL_CODE = 'IS22'
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드,A.수수료코드

END
