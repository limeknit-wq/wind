


/***************************************************************
-- 작성일	:	2019.03.20
-- 작성자	:	B.S.H
-- 설명		:	지급수수료 건별조회 
                SPIN-OFF 일시금 조회 화면 : (PaySpinOffLumpSum.xfdl) 

-- 변경이력	: 
-- 참고사항	: 인당 고정 지급되는 수수료항목 조회
              테이블(Pay_지급수수료_수수료합계)

--수수료코드 매칭작업 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS900' --AND STR_RELATION1 = 'MET'

-- Drop Proc P_지급수수료_SPINOFF일시금조회

-- EXEC P_지급수수료_SPINOFF일시금조회 '201811','0000000001','','ADMIN'
***************************************************************/
CREATE PROC [dbo].[P_지급수수료_SPINOFF일시금조회_백업_20190624]
  @지급년월         VARCHAR(6)  = '',
  @점포코드	        VARCHAR(10) = '',   --본부/지점(선택한 조직코드) : 사용하지 않음 
  @사원코드	        VARCHAR(10) = '', 
  @작업자	        VARCHAR(10)	= '' 
AS  
SET NOCOUNT ON;

DECLARE    
        @수수료코드     VARCHAR(10) = 'MT00015'  --SPIN-OFF 일시금 (MT00015)
	   ,@보험사코드     VARCHAR(10) = 'ISR112'   --메트라이프
	   ,@일시금지급액   NUMERIC(10,0) =  500000  --  500,000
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
	[MP사원코드]      [varchar](10) NULL,  --모지점 MP
 	[사원코드]        [VARCHAR](10) NULL,  --Mentor
 	[점포코드]        [VARCHAR](10) NULL,
 	[기여자사원코드]  [VARCHAR](10) NULL,  --Mentee
	[보험사코드]      [VARCHAR](10) NULL, 	
	[구분]            [VARCHAR](50) NULL, 	
 	[수수료명]        [VARCHAR](50) NULL,
 	[지급액]          [NUMERIC](18, 0) DEFAULT 0,	
 	[지급율]          [FLOAT] DEFAULT 0,
 	[비고]            [VARCHAR](100) NULL,

	[위촉일자]        [VARCHAR](8) NULL,
	[해촉일자]        [VARCHAR](8) NULL,
	[퇴직일자]        [VARCHAR](8) NULL,

	[위촉차월수]      [INT] DEFAULT 0,	
	[해촉차월수]      [INT] DEFAULT 0,
	[직급코드]        [VARCHAR](10) NULL,
	[직책코드]        [VARCHAR](10) NULL,  
    [재직구분]        [VARCHAR](8) NULL,       --001(위촉),002(해촉),003(위촉대기)
    [재직상세]        [VARCHAR](10) NULL,
  	
	[본부코드]        [VARCHAR](10) NULL,
 	[본부명]          [VARCHAR](50) NULL,
	[지사코드]        [VARCHAR](10) NULL,
 	[지사명]          [VARCHAR](50) NULL,
	[지점코드]        [VARCHAR](10) NULL,
 	[지점명]          [VARCHAR](50) NULL,
	[팀코드]          [VARCHAR](10) NULL,
 	[팀명]            [VARCHAR](50) NULL,

	--SP별 추가되는 항목
	[분할시작일자]    [VARCHAR](8) NULL,
	[해촉대상자]      [VARCHAR](1) DEFAULT 'N'
 )
 --**************************** 임시 테이블 생성 (끝) ****************************
BEGIN  
   
   /******************************************************************************************************
                                      1. 결과 조회 (시작)    
    ******************************************************************************************************/
   --1.대상자 임시 저장
   --INSERT #결과(지급년월, 수수료코드, 사원코드, 기여자사원코드, 보험사코드, 수수료명, 지급액, 지급율, 비고, 구분)
   SELECT A.지급년월, A.수수료코드, A.사원코드, A.기여자사원코드, A.보험사코드, A.수수료명, 
          A.지급액, A.지급율, A.비고, A.구분
     INTO #대상자
     FROM Pay_지급수수료_인명별항목 A WITH(NOLOCK)          
          INNER JOIN (SELECT BB.사원코드
	                    FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) AA
	                         INNER JOIN 사원점포변경이력_시점별V BB ON AA.점포코드 = BB.직상점포코드 
	  	                                                          AND @업적년월 BETWEEN LEFT(BB.시작년월,6) AND LEFT(BB.종료년월,6)
                     ) B ON A.사원코드 = B.사원코드
    WHERE A.지급년월   = @지급년월
	  AND A.수수료코드 = @수수료코드
	  AND A.보험사코드 = @보험사코드   
      AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
   	      = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)		  

   --1-1.분할대상자 조회
   --    위촉대기자 FP제외 : 001(위촉),002(해촉),003(위촉대기),100(재직),101(퇴직),107(위촉취소)
   INSERT #결과(MP사원코드,사원코드,위촉일자,퇴직일자,해촉일자,재직구분,재직상세,해촉대상자,지급액)
   SELECT A.분할모지점MP코드, C.사원코드, ISNULL(C.위촉일자,''), ISNULL(C.퇴직일자,''), ISNULL(C.해촉일자,''), ISNULL(C.재직구분,''),ISNULL(C.재직상세,'')
          ,(CASE WHEN (ISNULL(C.해촉일자,'') <> '' AND LEFT(C.해촉일자,6) <= @지급년월) THEN 'Y' ELSE 'N' END) AS 해촉대상자
          ,@일시금지급액 AS 지급액  --DEFAULT VALUE (500,000)
     FROM 사원_상세1 A (NOLOCK)
	      INNER JOIN 사원마스터 C (NOLOCK) ON A.사원코드 = C.사원코드
		  INNER JOIN #대상자 D             ON A.분할모지점MP코드 = D.사원코드
    WHERE ISNULL(A.분할모지점MP코드,'') <> ''
      AND LEFT(REPLACE(A.지점분할적용년월,'-',''),6) = @지급년월
	  AND ISNULL(C.위촉일자,'') <> ''
	  AND ISNULL(C.위촉일자,'') <= @지급년월
	  AND C.재직구분 <> '003'  --위촉대기 제외
	  AND C.재직상세 <> '107'  --위촉취소 제외

   
   --1-3.사원코드의 직급/직책 설정 : 업적년월 기준
   UPDATE A
      SET A.직급코드 = B.직급코드
	     ,A.직책코드 = B.직책코드
	 FROM #결과 A
	      INNER JOIN 사원점포변경이력 B (NOLOCK) ON A.사원코드 = B.사원코드 
		                                 AND (@업적년월 BETWEEN LEFT(B.시작년월,6) AND LEFT(B.종료년월,6))  --※ 업적년월 기준임

   --1-4.직책(FP : Mentor(00023), Mentee(00025),일반(00027),독립(00032)) -> 그외 직책은 부지급
   DELETE FROM #결과 WHERE 직책코드 NOT IN ('00023','00025','00027','00032');
   /******************************************************************************************************
                                      1. 결과 조회 (끝)
    ******************************************************************************************************/

			 
   --9.결과 조회
   SELECT A.지급년월, A.MP사원코드, 
          A.사원코드, C.사원명,
		  A.지급액, A.분할시작일자,
		  
          B.사원명 AS MP사원명
		  ,D.본부 AS 본부코드, D.본부명, D.지사 AS 지사코드, D.지사명, D.지점 AS 지점코드, D.지점명 --업적년월 기준 조직도 조회(※분할지점명 조회해야함)
		  --A.위촉일자, A.해촉일자, A.위촉차월수, A.해촉차월수
     FROM #결과 A
	      INNER JOIN 사원마스터 B (NOLOCK) ON A.MP사원코드 = B.사원코드
		  INNER JOIN 사원마스터 C (NOLOCK) ON A.사원코드 = C.사원코드
		  LEFT OUTER JOIN 사원점포변경이력_시점별V D  ON A.MP사원코드 = D.사원코드 
		                                            AND (@업적년월 BETWEEN LEFT(D.시작년월,6) AND LEFT(D.종료년월,6))
    ORDER BY A.지급년월, A.MP사원코드,D.본부,D.지점,A.사원코드
END



