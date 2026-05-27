




/***************************************************************
-- 작성일	:	2019.03.29
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                동행월납Promotion 조회 화면 : (PayAccompaniedPromotion.xfdl) 

-- 변경이력	: 
-- 참고사항	: 증권번호별 지급수수료 계산되는 수수료항목 조회
              테이블(Pay_지급수수료_증권번호별항목)

   1.수수료코드 
       동행월납Promotion        (MT00018)   --> 증권번호별 지급/환수

-- Drop Proc P_지급수수료_동행월납프로모션조회

-- EXEC P_지급수수료_동행월납프로모션조회 '201907','0000000001','','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_동행월납프로모션조회]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점/팀코드(선택한 조직코드)  
  @사원코드	        VARCHAR(10) = '', 
  @증권번호	        VARCHAR(50) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00018'  --동행월납PromotionI(MT00018)
	   ,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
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

 --**************************** 임시 테이블 생성 (시작) ****************************
 CREATE TABLE #결과(
 	[지급년월]        [VARCHAR](6)  NULL,
	[업적년월]        [VARCHAR](6)  NULL,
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
	[해촉대상자]      [VARCHAR](1) DEFAULT 'N',
		
	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,

	--SP별 추가되는 항목
	[신계약MC]        [numeric](18, 0) DEFAULT 0,
	[유지MC]          [numeric](18, 0) DEFAULT 0,
	[환수MC]          [numeric](18, 0) DEFAULT 0,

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
   INSERT #결과(지급년월,업적년월
                ,사원코드, 보험사코드, 수수료코드, 수수료명, 증권번호, 계약상태, 회차, 지급액, 지급율, 유지지급율, 쉐어율, 비고
                ,본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀코드, 팀명)
   SELECT A.지급년월
          ,CONVERT(VARCHAR(6),DATEADD(DD,-1,A.지급년월+'01'),112) AS 업적년월
          ,A.사원코드, A.보험사코드, A.수수료코드, A.수수료명, A.증권번호, A.계약상태, A.회차
          ,A.지급액, A.지급율, A.유지지급율, A.쉐어율, A.비고
		  ,B.본부 AS 본부코드, B.본부명, B.지사 AS 지사코드, B.지사명, B.지점 AS 지점코드, B.지점명, B.팀 AS 팀코드, B.팀명
     FROM Pay_지급수수료_증권번호별항목 A WITH (NOLOCK)          
          INNER JOIN (SELECT BB.사원코드, BB.본부, BB.본부명, BB.지사, BB.지사명, BB.지점, BB.지점명, BB.팀, BB.팀명 --업적년월 기준 조직도 조회
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                           AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드      
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
      AND   (CASE WHEN @증권번호 = '' THEN '1' ELSE A.증권번호 END)
   	      = (CASE WHEN @증권번호 = '' THEN '1' ELSE @증권번호  END)	  
	  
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
		 ,A.해촉대상자 = (CASE WHEN (ISNULL(B.해촉일자,'') <> '' AND LEFT(B.해촉일자,6) <= @지급년월) THEN 'Y' ELSE 'N' END)--수당지급년월기준
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/

	
   /******************************************************************************************************
                                      2.조회구분에 따른 항목 추가 (시작)
   -- MC,NMC(MLK)
    ******************************************************************************************************/ 
   --1.계약상세내역 설정
   ------------------------------------------------------------------//시작
   --1-1.신계약시점 MC
   UPDATE A
      SET A.신계약MC = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
		                                  AND ISNULL(B.계약상태,'') = 'C01' AND ISNULL(B.계약상세상태,'') = '001'  --정상건
										  AND B.회차 = 1
   ------------------------------------------------------------------//끝
    
	--1-2.지급년월 기준 환수MC
   ------------------------------------------------------------------//시작  
   UPDATE A
      SET A.환수MC = (CASE WHEN ISNULL(A.쉐어율,0) <> 100
						       THEN ROUND(B.MC_1차년도 * (ISNULL(A.쉐어율,0)/100.0),0,1)
							   ELSE ISNULL(B.MC_1차년도,0)
							   END)
     FROM #결과 A
	      INNER JOIN 계약상태이력 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
		                                  AND A.업적년월 = LEFT(B.시작일자,6)
		                                  AND (ISNULL(B.계약상태,'') IN ('C04','C05','C07','C08','C09','C12')
										      OR (ISNULL(B.계약상태,'') = 'C01' AND ISNULL(B.계약상세상태,'') = '002')  --감액건
											  )
   ------------------------------------------------------------------//끝

   --2.[유지MC] 설정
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
                                      2.조회구분에 따른 항목 추가 (끝)
    ******************************************************************************************************/
	 

   --9.결과 조회
   SELECT A.지급년월, A.사원코드, A.점포코드, A.보험사코드, A.증권번호, A.계약상태, A.회차, A.수수료코드, A.수수료명,
          A.지급액
		  ,LEFT(CONVERT(VARCHAR,(A.지급율 * 100)),5) AS 지급율
		  ,A.유지지급율, 
		  A.쉐어율, A.비고, A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수, 
          B.사원명, A.본부코드, A.본부명, A.지사코드, A.지사명, A.지점코드, A.지점명, A.팀코드, A.팀명, --업적년월 기준 조직도 조회
		  C.NM_CODE AS 보험사명,
		  A.직급코드, A.직책코드, D.NM_CODE AS 직급명, E.권한명 AS 직책명		  
		  ,A.신계약MC
		  ,A.유지MC
		  
		  ,F.계약일자
		  ,F.납입주기 AS 납입방법
		  ,F.상품명
		  ,F.보종코드 
		  ,SY.NM_CODE AS 상품구분
		  ,A.환수MC
		  /*
		  ,(CASE WHEN A.계약상태 NOT IN ('정상','감액')
		         THEN A.지급액
			     ELSE 0
				 END) AS 환수MC
          */
		  ,(CASE WHEN A.계약상태 NOT IN ('정상','감액')
		         THEN LEFT(CONVERT(VARCHAR,(A.지급율 * 100)),5)
			     ELSE dbo.UFN_지급_미유지회차별환수율('0000000001',A.보험사코드,A.증권번호,A.회차)
				 END) AS 환수율
     FROM #결과 A	      
          LEFT OUTER JOIN 사원마스터 B (NOLOCK)  ON A.사원코드 = B.사원코드
		  INNER JOIN SY_HRCODE C (NOLOCK)        ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
		  LEFT OUTER JOIN SY_HRCODE D (NOLOCK)   ON A.직급코드 = D.CD_CODE AND D.CL_CODE = 'IS10'
		  LEFT OUTER JOIN SY_권한관리 E (NOLOCK) ON A.직책코드 = E.권한코드
		  INNER JOIN 계약마스터 F (NOLOCK)       ON A.증권번호 = F.증권번호 AND A.보험사코드 = F.보험사코드
		  LEFT OUTER JOIN SY_HRCODE SY (NOLOCK)  ON F.보종코드 = SY.CD_CODE  AND SY.CL_CODE = 'IS22'
    ORDER BY A.지급년월,A.본부코드,A.지점코드,A.팀코드,A.사원코드
END



-- EXEC P_지급수수료_동행월납프로모션조회 '201907','0000000001','','','ADMIN'

