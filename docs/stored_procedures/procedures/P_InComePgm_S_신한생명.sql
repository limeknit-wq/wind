
/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	신한생명 수수료 지급내역 레포트 - 조회 

-- 변경이력	: 
-- 참고사항	: 

-- 신 PROC : EXEC [GaSysII]..[P_InComePgm_S_신한생명] '201510', '0000000001', 'ADMIN'

-- Drop Proc P_InComePgm_S_신한생명
***************************************************************/

CREATE PROC [dbo].[P_InComePgm_S_신한생명]  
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
 C01_1006      NUMERIC(18,0) DEFAULT 0,
 C02_1007      NUMERIC(18,0) DEFAULT 0, 
 C02_1008      NUMERIC(18,0) DEFAULT 0,
 C02_1009      NUMERIC(18,0) DEFAULT 0, 
 C02_1010      NUMERIC(18,0) DEFAULT 0,
 C02_1011      NUMERIC(18,0) DEFAULT 0,
 C02_1012      NUMERIC(18,0) DEFAULT 0,
 C02_1013      NUMERIC(18,0) DEFAULT 0,
 C02_1014      NUMERIC(18,0) DEFAULT 0,
 C02_1015      NUMERIC(18,0) DEFAULT 0,
 C02_1016      NUMERIC(18,0) DEFAULT 0,
 C04_1017      NUMERIC(18,0) DEFAULT 0,
 C04_1018      NUMERIC(18,0) DEFAULT 0,
 C04_1019      NUMERIC(18,0) DEFAULT 0,
 총지급액      NUMERIC(18,0) DEFAULT 0,
 세금          NUMERIC(18,0) DEFAULT 0,
 펌뱅킹금액    NUMERIC(18,0) DEFAULT 0,      
 NO_SORT1      INT DEFAULT 0,    --SORT1
 NO_SORT2      INT DEFAULT 0     --SORT2
 ,순서3         numeric(18,0) default 0
)
--************************  임시 테이블 생성 (끝)  ************************

BEGIN  
	SET @보험사코드 = 'ISR111';  
		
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
   	      ISNULL(SUM(PAYTOTAL), 0)	AS PAYTOTAL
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
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적]신계약건수
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적]월초P
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적]초년도환산P
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적]정산P
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적]GA정산P
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006' THEN 금액 ELSE 0 END), 0) AS C01_1006, --[업적]13회통산유지율
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1007' THEN 금액 ELSE 0 END), 0) AS C02_1007, --[수수료]성과수수료/신계약커미션
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1008' THEN 금액 ELSE 0 END), 0) AS C02_1008, --[수수료]계약관리수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1009' THEN 금액 ELSE 0 END), 0) AS C02_1009, --[Promotion]지사
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료]생산성유지율보너스
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[수수료]기타수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[Promotion]본사
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[Promotion]지역
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1014' THEN 금액 ELSE 0 END), 0) AS C02_1014, --[수수료]파트너커미션
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1015' THEN 금액 ELSE 0 END), 0) AS C02_1015, --[수수료]Quality커미션
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[Promotion]FP
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1017' THEN 금액 ELSE 0 END), 0) AS C04_1017, --[공제]수수료공제
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1018' THEN 금액 ELSE 0 END), 0) AS C04_1018, --[공제]기타공제
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1019' THEN 금액 ELSE 0 END), 0) AS C04_1019, --[수수료]임차지원비+사무추진비
	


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
   /******************************************************************************************************
                0-2. 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(점포별) 작업 (시작)
    ******************************************************************************************************/
 

   /******************************************************************************************************
                                          1. 회사계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C04_1017, C04_1018, C04_1019,
   			   총지급액, 세금,     펌뱅킹금액,
               NO_SORT1, NO_SORT2
              )
   SELECT A.회사      AS 지역코드,       
   	      '회사계'    AS 지역명,   
   	      A.회사      AS 관리지사코드, 
   	      ''          AS 관리지사명, 
   	      A.회사      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL((C01_1001), 0)  AS C01_1001, --[업적]신계약건수
          ISNULL((C01_1002), 0)  AS C01_1002, --[업적]월초P
   	      ISNULL((C01_1003), 0)  AS C01_1003, --[업적]초년도환산P
   	      ISNULL((C01_1004), 0)  AS C01_1004, --[업적]정산P
   	      ISNULL((C01_1005), 0)  AS C01_1005, --[업적]GA정산P
   	      ISNULL((C01_1006), 0)  AS C01_1006, --[업적]13회통산유지율
   	      ISNULL((C02_1007), 0)  AS C02_1007, --[수수료]성과수수료/신계약커미션
   	      ISNULL((C02_1008), 0)  AS C02_1008, --[수수료]계약관리수수료
   	      ISNULL((C02_1009), 0)  AS C02_1009, --[Promotion]지사
   	      ISNULL((C02_1010), 0)  AS C02_1010, --[수수료]생산성유지율보너스
   	      ISNULL((C02_1011), 0)  AS C02_1011, --[수수료]기타수수료
   	      ISNULL((C02_1012), 0)  AS C02_1012, --[Promotion]본사
		  ISNULL((C02_1013), 0)  AS C02_1013, --[Promotion]지역
   	      ISNULL((C02_1014), 0)  AS C02_1014, --[수수료]파트너커미션
   	      ISNULL((C02_1015), 0)  AS C02_1015, --[수수료]Quality커미션
   	      ISNULL((C02_1016), 0)  AS C02_1016, --[Promotion]FP
   	      ISNULL((C04_1017), 0)  AS C04_1017, --[공제]수수료공제
		  ISNULL((C04_1018), 0)  AS C04_1018, --[공제]기타공제
		  ISNULL((C04_1019), 0)  AS C04_1019, --[수수료]임차지원비+사무추진비
   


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
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C04_1017, C04_1018, C04_1019, 
   			   총지급액, 세금,     펌뱅킹금액,	
               NO_SORT1, NO_SORT2
              )
   SELECT 'JISA'      AS 지역코드,       
   	      '지사계'    AS 지역명,   
   	      'JISA'      AS 관리지사코드, 
   	      ''          AS 관리지사명, 
   	      'JISA'      AS 점포코드, 
   	      ''          AS 점포명,
		  ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]신계약건수
		  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]월초P
		  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]초년도환산P
		  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]정산P
		  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]GA정산P
		  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]13회통산유지율
		  ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료]성과수수료/신계약커미션
		  ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료]계약관리수수료
		  ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[Promotion]지사
		  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]생산성유지율보너스
		  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]기타수수료
		  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[Promotion]본사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[Promotion]지역
		  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]파트너커미션
		  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]Quality커미션
		  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[Promotion]FP
		  ISNULL(SUM(C04_1017), 0)  AS C04_1017, --[공제]수수료공제
		  ISNULL(SUM(C04_1018), 0)  AS C02_1018, --[공제]기타공제
		  ISNULL(SUM(C04_1019), 0)  AS C04_1019, --[수수료]임차지원비+사무추진비



   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      2 NO_SORT1,
   	      2 NO_SORT2 
     FROM #기초데이터 A
    WHERE 점포코드 <> '0000000001'  --회사코드 제외
   /******************************************************************************************************
                                          2. 지사계 작업 (끝)
    ******************************************************************************************************/
	

   /******************************************************************************************************
                                          3. 지역본부계 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C04_1017, C04_1018, C04_1019,
   			   총지급액, 세금,     펌뱅킹금액,	
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.본부      AS 관리지사코드, 
   	      A.본부명    AS 관리지사명, 
   	      A.본부      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]신계약건수
		  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]월초P
		  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]초년도환산P
		  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]정산P
		  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]GA정산P
		  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]13회통산유지율
		  ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료]성과수수료/신계약커미션
		  ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료]계약관리수수료
		  ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[Promotion]지사
		  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]생산성유지율보너스
		  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]기타수수료
		  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[Promotion]본사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[Promotion]지역
		  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]파트너커미션
		  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]Quality커미션
		  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[Promotion]FP
		  ISNULL(SUM(C04_1017), 0)  AS C04_1017, --[공제]수수료공제
		  ISNULL(SUM(C04_1018), 0)  AS C04_1018, --[공제]기타공제
		  ISNULL(SUM(C04_1019), 0)  AS C04_1019, --[수수료]임차지원비+사무추진비



   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      3 NO_SORT2 
     FROM #기초데이터 A	      
    WHERE A.점포코드 <> '0000000001'  --회사코드 제외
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
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C04_1017, C04_1018, C04_1019,
   			   총지급액, 세금,     펌뱅킹금액,	
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.지사      AS 관리지사코드, 
   	      A.지사명    AS 관리지사명, 
   	      A.지사      AS 점포코드, 
   	      ''          AS 점포명,
          ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]신계약건수
		  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]월초P
		  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]초년도환산P
		  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]정산P
		  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]GA정산P
		  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]13회통산유지율
		  ISNULL(SUM(C02_1007), 0)  AS C02_1007, --[수수료]성과수수료/신계약커미션
		  ISNULL(SUM(C02_1008), 0)  AS C02_1008, --[수수료]계약관리수수료
		  ISNULL(SUM(C02_1009), 0)  AS C02_1009, --[Promotion]지사
		  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]생산성유지율보너스
		  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]기타수수료
		  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[Promotion]본사
		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[Promotion]지역
		  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]파트너커미션
		  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]Quality커미션
		  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[Promotion]FP
		  ISNULL(SUM(C04_1017), 0)  AS C04_1017, --[공제]수수료공제
		  ISNULL(SUM(C04_1018), 0)  AS C04_1018, --[공제]기타공제
		  ISNULL(SUM(C04_1019), 0)  AS C04_1019, --[수수료]임차지원비+사무추진비
	
   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      4 NO_SORT2 
     FROM #기초데이터 A
	      INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드 AND (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
    WHERE A.점포코드 <> '0000000001'  --회사코드 제외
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
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C02_1007, C02_1008, C02_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C04_1017, C04_1018, C04_1019,
   			   총지급액, 세금,     펌뱅킹금액,	
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.지사      AS 관리지사코드, 
   	      A.지사명    AS 관리지사명, 
   	      A.점포코드  AS 점포코드, 
   	      A.점포명    AS 점포명,
          ISNULL((C01_1001), 0)  AS C01_1001, --[업적]신계약건수
		  ISNULL((C01_1002), 0)  AS C01_1002, --[업적]월초P
		  ISNULL((C01_1003), 0)  AS C01_1003, --[업적]초년도환산P
		  ISNULL((C01_1004), 0)  AS C01_1004, --[업적]정산P
		  ISNULL((C01_1005), 0)  AS C01_1005, --[업적]GA정산P
		  ISNULL((C01_1006), 0)  AS C01_1006, --[업적]13회통산유지율
		  ISNULL((C02_1007), 0)  AS C02_1007, --[수수료]성과수수료/신계약커미션
		  ISNULL((C02_1008), 0)  AS C02_1008, --[수수료]계약관리수수료
		  ISNULL((C02_1009), 0)  AS C02_1009, --[Promotion]지사
		  ISNULL((C02_1010), 0)  AS C02_1010, --[수수료]생산성유지율보너스
		  ISNULL((C02_1011), 0)  AS C02_1011, --[수수료]기타수수료
		  ISNULL((C02_1012), 0)  AS C02_1012, --[Promotion]본사
		  ISNULL((C02_1013), 0)  AS C02_1013, --[Promotion]지역
		  ISNULL((C02_1014), 0)  AS C02_1014, --[수수료]파트너커미션
		  ISNULL((C02_1015), 0)  AS C02_1015, --[수수료]Quality커미션
		  ISNULL((C02_1016), 0)  AS C02_1016, --[Promotion]FP
		  ISNULL((C04_1017), 0)  AS C04_1017, --[공제]수수료공제
		  ISNULL((C04_1018), 0)  AS C02_1018, --[공제]기타공제
		  ISNULL((C04_1019), 0)  AS C04_1019, --[수수료]임차지원비+사무추진비

   	      ISNULL((총지급액),0)   AS 총지급액, 
   	      ISNULL((세금),0)       AS 세금, 
   	      ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      9 NO_SORT2 
     FROM #기초데이터 A
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드 AND (@업적년월 BETWEEN LEFT(B.시작일,6) AND LEFT(B.종료일,6))  --※선택한 조직으로 조회
    WHERE A.점포코드 <> '0000000001'  --회사코드 제외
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
          C01_1001      AS Column10, --[업적]신계약건수
          C01_1002      AS Column11, --[업적]월초P
          C01_1003      AS Column12, --[업적]초년도환산P
          C01_1004      AS Column13, --[업적]정산P
          C01_1005      AS Column14, --[업적]GA정산P
          C01_1006      AS Column15, --[업적]13회통산유지율
          C02_1007      AS Column16, --[수수료]성과수수료/신계약커미션
          C02_1008      AS Column17, --[수수료]계약관리수수료
          C02_1009      AS Column18, --[Promotion]지사
          C02_1010      AS Column19, --[수수료]생산성유지율보너스
          C02_1011      AS Column20, --[수수료]기타수수료
          C02_1012      AS Column21, --[Promotion]본사
		  C02_1013		AS Column22, --[Promotion]지역
          C02_1014      AS Column23, --[수수료]파트너커미션
          C02_1015      AS Column24, --[수수료]Quality커미션
          C02_1016      AS Column25, --[Promotion]FP
          C04_1017      AS Column27, --[공제]수수료공제
		  C04_1018      AS Column28, --[공제]기타공제
          C04_1019      AS Column29, --[수수료]임차지원비+사무추진비

		  ''			AS Column30, --[업적]종신GA정산P
		  ''			AS Column31, --[업적]해지차감정산P
		  ''			AS Column32, --[업적]효율가산정산P
		  ''			AS Column33, --[업적]승환환산/상품교환/성적변경
		  ''			AS Column34, --[업적]환수환산P(부활환산P)
		  ''			AS Column35, --[업적]당월정산
		  ''			AS Column36, --[수수료]고능율우대
		  ''			AS Column37, --[수수료]분기성과수당수수료
		  ''			AS Column38, --[수수료]지원비+완전판매지원비
		  ''			AS Column39, --[수수료]모집수수료월납
		  ''			AS Column40, --성과수수료(지점단위)(참고용)
		  
		   
		  총지급액      AS Column41,
          세금          AS Column42, 
          펌뱅킹금액    AS Column43,
          ''            AS Column44,  --PROMOTION
          ''            AS Column45,  --DIFAMOUNT
		  NO_SORT1,
   	      NO_SORT2
    FROM #RST	     
    ORDER BY NO_SORT1,순서3, 지역코드, 관리지사코드, 점포코드
   /******************************************************************************************************
                                      6. 결과 조회 (끝)
    ******************************************************************************************************/

END



