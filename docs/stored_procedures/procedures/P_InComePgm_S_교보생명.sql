
/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	교보생명 수수료 지급내역 레포트 - 조회 

-- 변경이력	: 
-- 참고사항	: 

-- 신 PROC : EXEC [GaSysII]..[P_InComePgm_S_교보생명] '201510', '0000000001', 'ADMIN'

-- Drop Proc P_InComePgm_S_교보생명
***************************************************************/

CREATE PROC [dbo].[P_InComePgm_S_교보생명]  
 @업적년월		AS VARCHAR(10),		--기준년월
 @점포코드		AS VARCHAR(10),		--조직  
 @사용자		AS VARCHAR(10)		--로그인 사용자
AS  
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 
DECLARE 
  @보험사코드	AS VARCHAR(10)

--************************  임시 테이블 생성 (시작)  ************************
CREATE TABLE #임시(
점포코드         VARCHAR(10),
항목구분코드     VARCHAR(10), 
레포트상세코드   VARCHAR(10), 
레포트상세명     VARCHAR(50), 
금액             NUMERIC(26,8) DEFAULT 0,
총지급액         NUMERIC(18,0) DEFAULT 0,
세금             NUMERIC(18,0) DEFAULT 0,
펌뱅킹금액       NUMERIC(18,0) DEFAULT 0
)

CREATE TABLE #RST(
 지역코드      VARCHAR(10) DEFAULT '',  --1.본부계/지사계/지역본부계
 지역명        VARCHAR(50) DEFAULT '',
 관리지사코드  VARCHAR(10) DEFAULT '',  --2.지사계
 관리지사명    VARCHAR(50) DEFAULT '',
 점포코드      VARCHAR(10) DEFAULT '',  --3.점포계
 점포명        VARCHAR(50) DEFAULT '',
 C01_1001      NUMERIC(18,0) DEFAULT 0,
 C01_1002      NUMERIC(18,0) DEFAULT 0,
 C01_1003      NUMERIC(18,0) DEFAULT 0,
 C01_1004      NUMERIC(18,0) DEFAULT 0,
 C01_1005      NUMERIC(18,0) DEFAULT 0,
 C02_1006      NUMERIC(18,0) DEFAULT 0,
 C02_1007      NUMERIC(18,0) DEFAULT 0, 
 C02_1008      NUMERIC(18,0) DEFAULT 0,
 C02_1009      NUMERIC(18,0) DEFAULT 0, 
 C02_1010      NUMERIC(18,0) DEFAULT 0,
 C02_1011      NUMERIC(18,0) DEFAULT 0,
 C02_1012      NUMERIC(18,0) DEFAULT 0,
 C02_1013      NUMERIC(18,0) DEFAULT 0,
  
 C02_1016      NUMERIC(18,0) DEFAULT 0, --[수수료] KyoboFamily
 C02_1017      NUMERIC(18,0) DEFAULT 0, --[수수료] Loyal Office
 C02_1018      NUMERIC(18,0) DEFAULT 0, --[수수료] OA
 C02_1019      NUMERIC(18,0) DEFAULT 0, --[수수료] 기타수수료
 C02_1020      NUMERIC(18,0) DEFAULT 0, --[수수료] 미지급수수료 지급
 
 C04_1014      NUMERIC(18,0) DEFAULT 0,
 C04_1015      NUMERIC(18,0) DEFAULT 0,
 C04_1021      NUMERIC(18,0) DEFAULT 0, --[공제] 미지급수수료

 총지급액      NUMERIC(18,0) DEFAULT 0,
 세금          NUMERIC(18,0) DEFAULT 0,
 펌뱅킹금액    NUMERIC(18,0) DEFAULT 0,      
 NO_SORT1      INT DEFAULT 0,    --SORT1
 NO_SORT2      INT DEFAULT 0,    --SORT2
 순서3         numeric(18,0) default 0
)
--************************  임시 테이블 생성 (끝)  ************************

BEGIN  
	SET @보험사코드 = 'ISR101';  
		
   /******************************************************************************************************
                             0-1. 항목코드 = 레포트 코드 매칭 작업 (시작)
    ******************************************************************************************************/
    --항목코드 = 레포트 코드 매칭	
    SELECT A.ISRCORPCD, A.INITEMGBCD, A.INITEMCD, A.RPT_INITEMCD_DTL, A.INITEMNM, A.SORTNUM, B.NM_CODE AS 항목명
      INTO #기준코드
      FROM IS_INCOMEITEMCODE A (NOLOCK)
           INNER JOIN SY_HRCODE B (NOLOCK) ON A.ISRCORPCD = B.STR_RELATION1 AND A.RPT_INITEMCD_DTL = B.CD_CODE AND B.CL_CODE LIKE 'IS300%' AND B.CD_CODE <> '*' AND B.YN_USE = 'T'
     WHERE A.ISRCORPCD = @보험사코드
       AND isnull(A.RPT_INITEMCD_DTL,'') <> ''
   /******************************************************************************************************
                             0-1. 항목코드 = 레포트 코드 매칭 작업 (시작)
    ******************************************************************************************************/


   /******************************************************************************************************
                0-2. 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(점포별) 작업 (시작)
    ******************************************************************************************************/
   --1.총지급액
   INSERT #임시(점포코드, 총지급액)
   SELECT CD_COMPANY,
   	      ISNULL(SUM(PAYTOTAL), 0)	    AS PAYTOTAL
     FROM IS_INCOMETOTAL (NOLOCK)
    WHERE ACCYYMM   = @업적년월
      AND ISRCORPCD = @보험사코드
    GROUP BY CD_COMPANY
      
   --2.실적(C01)
   INSERT #임시(점포코드, 항목구분코드, 레포트상세코드, 레포트상세명, 금액)
   SELECT A.CD_COMPANY, A.INITEMGBCD, B.RPT_INITEMCD_DTL, B.항목명,
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM   = @업적년월
      AND A.ISRCORPCD = @보험사코드
      AND A.INITEMGBCD = 'C01'
    GROUP BY A.CD_COMPANY, A.INITEMGBCD, B.RPT_INITEMCD_DTL, B.항목명
   
   --3.소득(C02), 공제(C04)
   INSERT #임시(점포코드, 항목구분코드, 레포트상세코드, 레포트상세명, 금액)
   SELECT A.CD_COMPANY, A.INITEMGBCD, B.RPT_INITEMCD_DTL, B.항목명,
   	      ISNULL(SUM(A.INCOMEAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMEDETAIL A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM   = @업적년월
      AND A.ISRCORPCD = @보험사코드
      AND A.INITEMGBCD <> 'C01'
    GROUP BY A.CD_COMPANY, A.INITEMGBCD, B.RPT_INITEMCD_DTL, B.항목명
    

   --4.점포별 금액합(기초 DATA)
   SELECT A.점포코드,       
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적] 신계약보험료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적] GAP
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006' THEN 금액 ELSE 0 END), 0) AS C02_1006, --[수수료] 고객설계
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1007' THEN 금액 ELSE 0 END), 0) AS C02_1007, --[수수료] 계약유지
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1008' THEN 금액 ELSE 0 END), 0) AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1009' THEN 금액 ELSE 0 END), 0) AS C02_1009, --[수수료] 퀄리티
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료] 오버라이딩

		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[수수료] KyoboFamily
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1017' THEN 금액 ELSE 0 END), 0) AS C02_1017, --[수수료] Loyal Office
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1018' THEN 금액 ELSE 0 END), 0) AS C02_1018, --[수수료] OA
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1019' THEN 금액 ELSE 0 END), 0) AS C02_1019, --[수수료] 기타수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1020' THEN 금액 ELSE 0 END), 0) AS C02_1020, --[수수료] 미지급수수료 지급
		  
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[프로모션] 본사
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[프로모션] 지사
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[프로모션] 지역
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1014' THEN 금액 ELSE 0 END), 0) AS C04_1014, --[공제] 수수료환수
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1015' THEN 금액 ELSE 0 END), 0) AS C04_1015, --[공제] 기타공제
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1021' THEN 금액 ELSE 0 END), 0) AS C04_1021, --[공제] 미지급수수료

   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      B.회사코드 AS 회사,
   	      ''   AS 회사명,
   	      B.채널,
   	      B.채널명,
   	      B.본부,
   	      B.본부명,
   	      B.사업단,
   	      B.사업단명,
   	      B.지사,
   	      B.지사명,
   	      B.지점,
   	      B.점포명
     INTO #기초데이터
     FROM #임시 A 
		  inner join  F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.점포코드 = B.점포코드 --AND 점포영업유무 ='T' --AND (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※회사전체 조직으로 조회						 
		 GROUP BY A.점포코드, B.회사코드,  B.채널, B.채널명, B.본부, B.본부명, B.사업단, B.사업단명, B.지사, B.지사명, B.지점, B.점포명
    -- GROUP BY A.점포코드, B.회사코드, C.점포명, B.채널, D.점포명, B.본부, E.점포명, B.사업단, F.점포명, B.지사, G.점포명, B.지점, H.점포명
   /******************************************************************************************************
                0-2. 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(점포별) 작업 (시작)
    ******************************************************************************************************/
 

   /******************************************************************************************************
                                          1. 회사계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C02_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
			   C02_1011, C02_1012, C02_1013, 
			   C04_1014, C04_1015, C04_1021,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT A.회사      AS 지역코드,       
   	      '회사계'    AS 지역명,   
   	      A.회사      AS 관리지사코드, 
   	      ''          AS 관리지사명, 
   	      A.회사      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL((C01_1001), 0)  AS C01_1001, --[업적] 신계약건수
          ISNULL((C01_1002), 0)  AS C01_1002, --[업적] 신계약보험료
   	      ISNULL((C01_1003), 0)  AS C01_1003, --[업적] GAP
   	      ISNULL((C01_1004), 0)  AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL((C01_1005), 0)  AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL((C02_1006), 0)  AS C02_1006, --[수수료] 고객설계
   	      ISNULL((C02_1007), 0)  AS C02_1007, --[수수료] 계약유지
   	      ISNULL((C02_1008), 0)  AS C02_1008, --[수수료] 성과
   	      ISNULL((C02_1009), 0)  AS C02_1009, --[수수료] 퀄리티
   	      ISNULL((C02_1010), 0)  AS C02_1010, --[수수료] 오버라이딩

   	      ISNULL((C02_1016), 0)  AS C02_1016, --[수수료] KyoboFamily
   	      ISNULL((C02_1017), 0)  AS C02_1017, --[수수료] Loyal Office
   	      ISNULL((C02_1018), 0)  AS C02_1018, --[수수료] OA
   	      ISNULL((C02_1019), 0)  AS C02_1019, --[수수료] 기타수수료
   	      ISNULL((C02_1020), 0)  AS C02_1020, --[수수료] 미지급수수료 지급

   	      ISNULL((C02_1011), 0)  AS C02_1011, --[프로모션] 본사
   	      ISNULL((C02_1012), 0)  AS C02_1012, --[프로모션] 지사
		  ISNULL((C02_1013), 0)  AS C02_1013, --[프로모션] 지역

   	      ISNULL((C04_1014), 0)  AS C04_1014, --[공제] 수수료환수
   	      ISNULL((C04_1015), 0)  AS C04_1015, --[공제] 기타공제
   	      ISNULL((C04_1021), 0)  AS C04_1021, --[공제] 미지급수수료

   	      ISNULL((총지급액),0)   AS 총지급액, 
   	      ISNULL((세금),0)       AS 세금, 
   	      ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	      1 NO_SORT1,
   	      1 NO_SORT2  
     FROM #기초데이터 A
    WHERE 점포코드 = '0000000001'
   /******************************************************************************************************
                                          1. 회사계 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                          2. 지사계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C02_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
			   C02_1011, C02_1012, C02_1013, 
			   C04_1014, C04_1015, C04_1021,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT 'JISA'      AS 지역코드,       
   	      '지사계'    AS 지역명,   
   	      'JISA'      AS 관리지사코드, 
   	      ''          AS 관리지사명, 
   	      'JISA'      AS 점포코드, 
   	      ''          AS 점포명,
		  ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적] 신계약보험료
   	      ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적] GAP
   	      ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL(SUM(C02_1006), 0)  AS C02_1006, --[수수료] 고객설계
   	      ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료] 계약유지
   	      ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[수수료] 퀄리티
   	      ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료] 오버라이딩

   	      ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료] KyoboFamily
   	      ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료] Loyal Office
   	      ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료] OA
   	      ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료] 기타수수료
   	      ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료] 미지급수수료 지급

   	      ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[프로모션] 본사
   	      ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[프로모션] 지사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[프로모션] 지역

   	      ISNULL(SUM(C04_1014), 0)  AS C04_1014, --[공제] 수수료환수
   	      ISNULL(SUM(C04_1015), 0)  AS C04_1015, --[공제] 기타공제
		  ISNULL(SUM(C04_1021), 0)  AS C04_1021, --[공제] 미지급수수료

   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      2 NO_SORT1,
   	      2 NO_SORT2 
     FROM #기초데이터 A
    WHERE 점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외,  S&A본부사무국 
 
   /******************************************************************************************************
                                          2. 지사계 작업 (끝)
    ******************************************************************************************************/
	

   /******************************************************************************************************
                                          3. 지역본부계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C02_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
			   C02_1011, C02_1012, C02_1013, 
			   C04_1014, C04_1015, C04_1021,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.본부      AS 관리지사코드, 
   	      A.본부명    AS 관리지사명, 
   	      A.본부      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적] 신계약보험료
   	      ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적] GAP
   	      ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL(SUM(C02_1006), 0)  AS C02_1006, --[수수료] 고객설계
   	      ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료] 계약유지
   	      ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[수수료] 퀄리티
   	      ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료] 오버라이딩

   	      ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료] KyoboFamily
   	      ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료] Loyal Office
   	      ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료] OA
   	      ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료] 기타수수료
   	      ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료] 미지급수수료 지급

   	      ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[프로모션] 본사
   	      ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[프로모션] 지사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[프로모션] 지역

   	      ISNULL(SUM(C04_1014), 0)  AS C04_1014, --[공제] 수수료환수
   	      ISNULL(SUM(C04_1015), 0)  AS C04_1015, --[공제] 기타공제
		  ISNULL(SUM(C04_1021), 0)  AS C04_1021, --[공제] 미지급수수료

   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      3 NO_SORT2 
     FROM #기초데이터 A	      
    WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외
	  AND A.본부 IN (SELECT DISTINCT 본부 
                      FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B
					  WHERE (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
					  )
    GROUP BY A.본부, A.본부명
   /******************************************************************************************************
                                          3. 지역본부계 작업 (끝)
    ******************************************************************************************************/
	

   /******************************************************************************************************
                                          4. 관리지사계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C02_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
			   C02_1011, C02_1012, C02_1013, 
			   C04_1014, C04_1015, C04_1021,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.지사      AS 관리지사코드, 
   	      A.지사명    AS 관리지사명, 
   	      A.지사      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적] 신계약보험료
   	      ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적] GAP
   	      ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL(SUM(C02_1006), 0)  AS C02_1006, --[수수료] 고객설계
   	      ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료] 계약유지
   	      ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[수수료] 퀄리티
   	      ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료] 오버라이딩

   	      ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료] KyoboFamily
   	      ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료] Loyal Office
   	      ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료] OA
   	      ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료] 기타수수료
   	      ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료] 미지급수수료 지급

   	      ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[프로모션] 본사
   	      ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[프로모션] 지사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[프로모션] 지역

   	      ISNULL(SUM(C04_1014), 0)  AS C04_1014, --[공제] 수수료환수
   	      ISNULL(SUM(C04_1015), 0)  AS C04_1015, --[공제] 기타공제
		  ISNULL(SUM(C04_1021), 0)  AS C04_1021, --[공제] 미지급수수료

   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      4 NO_SORT2 
     FROM #기초데이터 A
	      INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드 AND (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
    WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외
/*
	  AND A.지사 IN (SELECT DISTINCT 지사 
                      FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B
					  WHERE (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
					  )
*/
    GROUP BY A.본부, A.본부명, A.지사, A.지사명
   /******************************************************************************************************
                                          4. 관리지사계 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      5. 기초데이터(지점) 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C02_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
			   C02_1011, C02_1012, C02_1013, 
			   C04_1014, C04_1015, C04_1021,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.지사      AS 관리지사코드, 
   	      A.지사명    AS 관리지사명, 
   	      A.점포코드  AS 점포코드, 
   	      A.점포명    AS 점포명,
          ISNULL((C01_1001), 0)  AS C01_1001, --[업적] 신계약건수
          ISNULL((C01_1002), 0)  AS C01_1002, --[업적] 신계약보험료
   	      ISNULL((C01_1003), 0)  AS C01_1003, --[업적] GAP
   	      ISNULL((C01_1004), 0)  AS C01_1004, --[업적] 신계약CGAP
   	      ISNULL((C01_1005), 0)  AS C01_1005, --[업적] 당월 NGAP
   	      ISNULL((C02_1006), 0)  AS C02_1006, --[수수료] 고객설계
   	      ISNULL((C02_1007), 0)  AS C02_1007, --[수수료] 계약유지
   	      ISNULL((C02_1008), 0)  AS C02_1008, --[수수료] 성과
   	      ISNULL((C02_1009), 0)  AS C02_1009, --[수수료] 퀄리티
   	      ISNULL((C02_1010), 0)  AS C02_1010, --[수수료] 오버라이딩

   	      ISNULL((C02_1016), 0)  AS C02_1016, --[수수료] KyoboFamily
   	      ISNULL((C02_1017), 0)  AS C02_1017, --[수수료] Loyal Office
   	      ISNULL((C02_1018), 0)  AS C02_1018, --[수수료] OA
   	      ISNULL((C02_1019), 0)  AS C02_1019, --[수수료] 기타수수료
   	      ISNULL((C02_1020), 0)  AS C02_1020, --[수수료] 미지급수수료 지급

   	      ISNULL((C02_1011), 0)  AS C02_1011, --[프로모션] 본사
   	      ISNULL((C02_1012), 0)  AS C02_1012, --[프로모션] 지사
		  ISNULL((C02_1013), 0)  AS C02_1013, --[프로모션] 지역

   	      ISNULL((C04_1014), 0)  AS C04_1014, --[공제] 수수료환수
   	      ISNULL((C04_1015), 0)  AS C04_1015, --[공제] 기타공제
		  ISNULL((C04_1021), 0)  AS C04_1021, --[공제] 미지급수수료

   	      ISNULL((총지급액),0)   AS 총지급액, 
   	      ISNULL((세금),0)       AS 세금, 
   	      ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      9 NO_SORT2 
     FROM #기초데이터 A
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드 AND (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
    WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
	  AND A.총지급액 <> 0
   /******************************************************************************************************
                                      5. 기초데이터(지점) 작업 (끝)
    ******************************************************************************************************/
   
   
   -- 순서맞추기   
      update a
	    set 순서3 = b.순서3
	  FROM #RST a, 점포마스터 b 
	  where a.점포코드 = b.점포코드
   /******************************************************************************************************
                                      6. 결과 조회 (시작)
    --최종결과 조회 (수입수수료 정산결과화면[IncomePgm_S.xfdl]에서 원수사별 DATA SET을 공통으로 사용하기 위해서)   
    ******************************************************************************************************/
   SELECT @업적년월      AS Column0, 
          지역코드      AS Column1,  
 		  지역명        AS Column2,  
 		  관리지사코드  AS Column3,  
 		  관리지사명    AS Column4,  
 		  점포코드      AS Column5, 
          점포명        AS Column6,  
 		  ''            AS Column7,  
 		  ''            AS Column8,  
 		  ''            AS Column9,
          C01_1001      AS Column10, --[업적] 신계약건수
          C01_1002      AS Column11, --[업적] 신계약보험료
          C01_1003      AS Column12, --[업적] GAP
          C01_1004      AS Column13, --[업적] 신계약CGAP
          C01_1005      AS Column14, --[업적] 당월 NGAP
          C02_1006      AS Column15, --[수수료] 고객설계
          C02_1007      AS Column16, --[수수료] 계약유지
          C02_1008      AS Column17, --[수수료] 성과
          C02_1009      AS Column18, --[수수료] 퀄리티
          C02_1010      AS Column19, --[수수료] 오버라이딩
          C02_1011      AS Column20, --[프로모션] 본사
          C02_1012      AS Column21, --[프로모션] 지사
		  C02_1013		AS Column22, --[프로모션] 지역
          C04_1014      AS Column23, --[공제] 수수료환수
          C04_1015      AS Column24, --[공제] 기타공제

		  C02_1016	    AS Column25, --[수수료]Kyobo Family
		  C02_1017		AS Column26, --[수수료]Loyal Office
		  C02_1018		AS Column27, --[수수료]Office Allowance
		  C02_1019   	AS Column28, --[수수료]기타수수료
		  C02_1020		AS Column29, --[수수료]미지급수수료지급
		  C04_1021		AS Column30, --[공제]미지급수수료
          
		 
		  총지급액      AS Column34,
          세금          AS Column35, 
          펌뱅킹금액    AS Column36,
          ''            AS Column37,  --PROMOTION
          ''            AS Column38,  --DIFAMOUNT
		  NO_SORT1,
   	      NO_SORT2
    FROM #RST	     
    ORDER BY NO_SORT1, 순서3 , 지역코드, 관리지사코드, 점포코드
   /******************************************************************************************************
                                      6. 결과 조회 (끝)
    ******************************************************************************************************/

END



