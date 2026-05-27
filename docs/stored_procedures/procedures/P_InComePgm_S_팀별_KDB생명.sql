

/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	KDB생명 수수료 지급내역 레포트 - 조회 

-- 변경이력	: 
-- 참고사항	: 

-- 신 PROC : EXEC [GaSysII]..[P_InComePgm_S_팀별_KDB생명] '201612', '0000000001', '5','', 'ADMIN', '04'

-- Drop Proc P_InComePgm_S_팀별_KDB생명
***************************************************************/

CREATE PROC [dbo].[P_InComePgm_S_팀별_KDB생명]  
 @업적년월		AS VARCHAR(10),		
 @점포코드		AS VARCHAR(10),		--조직(본부,지사,지점,팀)
 @점포레벨		AS VARCHAR(2),		--(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)   
 @사원코드		AS VARCHAR(10),		--조회 사원
 @작업자    	AS VARCHAR(10),		--작업자
 @작업자권한	AS VARCHAR(10)		--작업자 권한
AS  
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 
DECLARE 
  @보험사코드	AS VARCHAR(10),
  @n사원코드	AS VARCHAR(10)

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

--팀/FP코드까지 상세내역
CREATE TABLE #FP임시(
점포코드         VARCHAR(10),
팀코드           VARCHAR(10), 
FP코드           VARCHAR(20), 
레포트상세코드   VARCHAR(10), 
레포트상세명     VARCHAR(50), 
금액             NUMERIC(26,8) DEFAULT 0,
총지급액         NUMERIC(18,0) DEFAULT 0,
세금             NUMERIC(18,0) DEFAULT 0,
펌뱅킹금액       NUMERIC(18,0) DEFAULT 0
)
CREATE NONCLUSTERED INDEX FP코드_IDX ON #FP임시(점포코드, 팀코드, FP코드);

CREATE TABLE #RST(
 지역코드      VARCHAR(10) DEFAULT '',  --1.본부계/지사계/지역본부계
 지역명        VARCHAR(50) DEFAULT '',
 관리지사코드  VARCHAR(10) DEFAULT '',  --2.지사계
 관리지사명    VARCHAR(50) DEFAULT '',
 점포코드      VARCHAR(10) DEFAULT '',  --3.점포계(지점계)
 점포명        VARCHAR(50) DEFAULT '',
 팀코드        VARCHAR(10) DEFAULT '',  --4.팀
 팀명          VARCHAR(50) DEFAULT '',
 FP코드        VARCHAR(10) DEFAULT '',  --5.FP코드
 FP명          VARCHAR(50) DEFAULT '',
 C01_1001      NUMERIC(18,0) DEFAULT 0,
 C01_1002      NUMERIC(18,0) DEFAULT 0,
 C01_1003      NUMERIC(18,0) DEFAULT 0,
 C01_1004      NUMERIC(18,0) DEFAULT 0,
 C01_1005      NUMERIC(18,0) DEFAULT 0,
 C01_1006      NUMERIC(18,0) DEFAULT 0,
 C01_1007      NUMERIC(18,0) DEFAULT 0, 
 C01_1008      NUMERIC(18,0) DEFAULT 0,
 C01_1009      NUMERIC(18,0) DEFAULT 0, 
 C02_1010      NUMERIC(18,0) DEFAULT 0,
 C02_1011      NUMERIC(18,0) DEFAULT 0,
 C02_1012      NUMERIC(18,0) DEFAULT 0,
 C02_1013      NUMERIC(18,0) DEFAULT 0,
 C02_1014      NUMERIC(18,0) DEFAULT 0,
 C02_1015      NUMERIC(18,0) DEFAULT 0,
 C02_1016      NUMERIC(18,0) DEFAULT 0,
 C02_1016_1    NUMERIC(18,0) DEFAULT 0,
 C02_1016_2    NUMERIC(18,0) DEFAULT 0,
 C02_1017      NUMERIC(18,0) DEFAULT 0,
 C02_1018      NUMERIC(18,0) DEFAULT 0,
 C02_1019      NUMERIC(18,0) DEFAULT 0,
 C02_1020      NUMERIC(18,0) DEFAULT 0,
 C02_1021      NUMERIC(18,0) DEFAULT 0,
 C02_1022      NUMERIC(18,0) DEFAULT 0,
 C02_1023      NUMERIC(18,0) DEFAULT 0,
 C02_1024      NUMERIC(18,0) DEFAULT 0,
 C02_1025      NUMERIC(18,0) DEFAULT 0,
 C02_1026      NUMERIC(18,0) DEFAULT 0,
 C02_1028      NUMERIC(18,0) DEFAULT 0,
 C02_1029      NUMERIC(18,0) DEFAULT 0,
 C02_1030      NUMERIC(18,0) DEFAULT 0,
 C04_1031      NUMERIC(18,0) DEFAULT 0,
 C04_1032      NUMERIC(18,0) DEFAULT 0,
 C04_1033      NUMERIC(18,0) DEFAULT 0,
 C04_1034      NUMERIC(18,0) DEFAULT 0,

 총지급액      NUMERIC(18,0) DEFAULT 0,
 세금          NUMERIC(18,0) DEFAULT 0,
 펌뱅킹금액    NUMERIC(18,0) DEFAULT 0,      
 NO_SORT1      INT DEFAULT 0,    --SORT1
 NO_SORT2      INT DEFAULT 0,    --SORT2
 순서3         NUMERIC(18,0) DEFAULT 0
)
--************************  임시 테이블 생성 (끝)  ************************

BEGIN  
	SET @보험사코드 = 'ISR105';  
    SET	@n사원코드	= (CASE WHEN ISNULL(@사원코드,'') = '' THEN '%%' ELSE '%' + @사원코드 + '%' END);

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
	   AND A.USEYN = 'T'			--추가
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

	--유지율계산용
	INSERT #임시(점포코드, 항목구분코드, 레포트상세코드, 레포트상세명, 금액)
   SELECT A.CD_COMPANY, A.INITEMGBCD, '1006_1', '[업적]  유지율_유지환산월초',
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)
    WHERE A.ACCYYMM   = @업적년월
      AND A.ISRCORPCD = @보험사코드
      AND A.INITEMGBCD = 'C01'
	  AND A.INITEMCD = '998'
    GROUP BY A.CD_COMPANY, A.INITEMGBCD

	--유지율계산용
	INSERT #임시(점포코드, 항목구분코드, 레포트상세코드, 레포트상세명, 금액)
   SELECT A.CD_COMPANY, A.INITEMGBCD, '1006_2', '[업적]  유지율_모집환산월초',
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)
    WHERE A.ACCYYMM   = @업적년월
      AND A.ISRCORPCD = @보험사코드
      AND A.INITEMGBCD = 'C01'
	  AND A.INITEMCD = '999'
    GROUP BY A.CD_COMPANY, A.INITEMGBCD
   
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
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적]  신계약건수
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적]  월납초회p
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적]  초년도환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적]  환수환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적]  초년도정산GA
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006' THEN 금액 * 100 ELSE 0 END), 0) AS C01_1006, --[업적]  유지율
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006_1' THEN 금액 ELSE 0 END), 0) AS C01_1006_1, --[업적]  유지율_유지환산월초
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006_2' THEN 금액 ELSE 0 END), 0) AS C01_1006_2, --[업적]  유지율_모집환산월초
   	      ISNULL(MAX(CASE WHEN 레포트상세코드 = '1007' THEN 금액 ELSE 0 END), 0) AS C01_1007, --[업적]  지표적용회차
   	      ISNULL(MAX(CASE WHEN 레포트상세코드 = '1008' THEN 금액 * 100 ELSE 0 END), 0) AS C01_1008, --[업적]  가감율
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1009' THEN 금액 ELSE 0 END), 0) AS C01_1009, --[업적]  부활환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료]  모집수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[수수료]  유지수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[수수료]  모집유지(수금변경)
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[수수료]  모집유지(부활환급)
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1014' THEN 금액 ELSE 0 END), 0) AS C02_1014, --[수수료]  성과수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1015' THEN 금액 ELSE 0 END), 0) AS C02_1015, --[수수료]  관리수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[수수료]  사무실지원비
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1017' THEN 금액 ELSE 0 END), 0) AS C02_1017, --[수수료]  전략상품지원수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1018' THEN 금액 ELSE 0 END), 0) AS C02_1018, --[수수료]  일시납수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1019' THEN 금액 ELSE 0 END), 0) AS C02_1019, --[수수료]  장기유지수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1020' THEN 금액 ELSE 0 END), 0) AS C02_1020, --[수수료]  Override수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1021' THEN 금액 ELSE 0 END), 0) AS C02_1021, --[수수료]  유지율보너스수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1022' THEN 금액 ELSE 0 END), 0) AS C02_1022, --[수수료]  연금전환지원비
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1023' THEN 금액 ELSE 0 END), 0) AS C02_1023, --[수수료]  기타수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1024' THEN 금액 ELSE 0 END), 0) AS C02_1024, --[수수료]  선지원수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1025' THEN 금액 ELSE 0 END), 0) AS C02_1025, --[수수료]  보장성판매수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1026' THEN 금액 ELSE 0 END), 0) AS C02_1026, --[PRO] 본사
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1028' THEN 금액 ELSE 0 END), 0) AS C02_1028, --[PRO] FP
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1029' THEN 금액 ELSE 0 END), 0) AS C02_1029, --[PRO] 지사2
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1030' THEN 금액 ELSE 0 END), 0) AS C02_1030, --[PRO] 지역
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1031' THEN 금액 ELSE 0 END), 0) AS C04_1031, --[공제] 수수료환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1032' THEN 금액 ELSE 0 END), 0) AS C04_1032, --[공제] 기타환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1033' THEN 금액 ELSE 0 END), 0) AS C04_1033, --[공제] 임차환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1034' THEN 금액 ELSE 0 END), 0) AS C04_1034, --[공제] 선지원환수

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
   	      B.점포명,

		  SPACE(50)  AS 팀코드,
		  SPACE(50)  AS 팀명,
		  SPACE(50)  AS FP코드,
		  SPACE(50)  AS FP명,
		  'JIUM'     AS 계산단위  --JIUM:지점단위, TEAM:팀단위
     INTO #기초데이터
     FROM #임시 A 
		  INNER JOIN  F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.점포코드 = B.점포코드 
		--AND CASE WHEN B.점포코드 = '0000000001' THEN 'T'
		--         ELSE ISNULL(B.수수료대상유무,'F')
		--	   END
		--  = 
		--  CASE WHEN B.점포코드 = '0000000001' THEN 'T'
		--	   ELSE 'T'
		--	   END --AND 점포영업유무 ='T'  --※회사전체 조직으로 조회						 
    GROUP BY A.점포코드, B.회사코드,  B.채널, B.채널명, B.본부, B.본부명, B.사업단, B.사업단명, B.지사, B.지사명, B.지점, B.점포명    

	CREATE CLUSTERED INDEX 점포코드_IDX ON #기초데이터(점포코드);

   /******************************************************************************************************
                0-2. 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(점포별) 작업 (시작)
    ******************************************************************************************************/


   /*************************************************************************************************************
      0-3. [FP별] 상세내역에서 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(팀/FP별) 작업 (시작)
    *************************************************************************************************************/
   --1.[FP별] 총지급액 저장
   INSERT #FP임시(점포코드, 팀코드, FP코드, 총지급액)
   SELECT CD_COMPANY, CD_TEAM, FPCD,
   	      ISNULL(SUM(PAYTOTAL), 0)  AS PAYTOTAL
     FROM IS_INCOMETOTAL_FP (NOLOCK)
    WHERE ACCYYMM   = @업적년월
      AND ISRCORPCD = @보험사코드
    GROUP BY CD_COMPANY, CD_TEAM, FPCD
      
   --2.[FP별] 실적(C01), 소득(C02), 공제(C04) 저장
   INSERT #FP임시(점포코드, 팀코드, FP코드, 레포트상세코드, 레포트상세명, 금액)
   SELECT A.CD_COMPANY, A.CD_TEAM, A.FPCD, B.RPT_INITEMCD_DTL, B.항목명,
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT_FP A (NOLOCK)
          INNER JOIN #기준코드 B  ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM   = @업적년월
      AND A.ISRCORPCD = @보험사코드
    GROUP BY A.CD_COMPANY, A.CD_TEAM, A.FPCD, B.RPT_INITEMCD_DTL, B.항목명

      
   --3.[FP별] 금액합(기초 DATA)
   INSERT #기초데이터
   SELECT A.점포코드,       
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적]  신계약건수
          ISNULL(SUM(CASE WHEN 레포트상세코드 = '1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적]  월납초회p
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적]  초년도환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적]  환수환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적]  초년도정산GA
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006' THEN 금액 * 100 ELSE 0 END), 0) AS C01_1006, --[업적]  유지율
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006_1' THEN 금액 ELSE 0 END), 0) AS C01_1006_1, --[업적]  유지율
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1006_2' THEN 금액 ELSE 0 END), 0) AS C01_1006_2, --[업적]  유지율
   	      ISNULL(MAX(CASE WHEN 레포트상세코드 = '1007' THEN 금액 ELSE 0 END), 0) AS C01_1007, --[업적]  지표적용회차
   	      ISNULL(MAX(CASE WHEN 레포트상세코드 = '1008' THEN 금액 * 100 ELSE 0 END), 0) AS C01_1008, --[업적]  가감율
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1009' THEN 금액 ELSE 0 END), 0) AS C01_1009, --[업적]  부활환산월초
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료]  모집수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[수수료]  유지수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[수수료]  모집유지(수금변경)
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[수수료]  모집유지(부활환급)
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1014' THEN 금액 ELSE 0 END), 0) AS C02_1014, --[수수료]  성과수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1015' THEN 금액 ELSE 0 END), 0) AS C02_1015, --[수수료]  관리수수료
   	      ISNULL(SUM(CASE WHEN 레포트상세코드 = '1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[수수료]  사무실지원비
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1017' THEN 금액 ELSE 0 END), 0) AS C02_1017, --[수수료]  전략상품지원수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1018' THEN 금액 ELSE 0 END), 0) AS C02_1018, --[수수료]  일시납수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1019' THEN 금액 ELSE 0 END), 0) AS C02_1019, --[수수료]  장기유지수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1020' THEN 금액 ELSE 0 END), 0) AS C02_1020, --[수수료]  Override수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1021' THEN 금액 ELSE 0 END), 0) AS C02_1021, --[수수료]  유지율보너스수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1022' THEN 금액 ELSE 0 END), 0) AS C02_1022, --[수수료]  연금전환지원비
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1023' THEN 금액 ELSE 0 END), 0) AS C02_1023, --[수수료]  기타수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1024' THEN 금액 ELSE 0 END), 0) AS C02_1024, --[수수료]  선지원수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1025' THEN 금액 ELSE 0 END), 0) AS C02_1025, --[수수료]  보장성판매수수료
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1026' THEN 금액 ELSE 0 END), 0) AS C02_1026, --[PRO] 본사
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1028' THEN 금액 ELSE 0 END), 0) AS C02_1028, --[PRO] FP
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1029' THEN 금액 ELSE 0 END), 0) AS C02_1029, --[PRO] 지사2
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1030' THEN 금액 ELSE 0 END), 0) AS C02_1030, --[PRO] 지역
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1031' THEN 금액 ELSE 0 END), 0) AS C04_1031, --[공제] 수수료환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1032' THEN 금액 ELSE 0 END), 0) AS C04_1032, --[공제] 기타환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1033' THEN 금액 ELSE 0 END), 0) AS C04_1033, --[공제] 임차환수
		  ISNULL(SUM(CASE WHEN 레포트상세코드 = '1034' THEN 금액 ELSE 0 END), 0) AS C04_1034, --[공제] 선지원환수

   	      ISNULL(SUM(총지급액),0)   AS 총지급액, 
   	      ISNULL(SUM(세금),0)       AS 세금, 
   	      ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	      B.회사코드 AS 회사,
   	      ''         AS 회사명,
   	      B.채널,
   	      B.채널명,
   	      B.본부,
   	      B.본부명,
   	      B.사업단,
   	      B.사업단명,
   	      B.지사,
   	      B.지사명,
   	      B.지점,
   	      B.점포명,

		  A.팀코드,
		  SPACE(50)  AS 팀명,
		  A.FP코드,
		  SPACE(50)  AS FP명,		  
		  'TEAM'     AS 계산단위  --JIUM:지점단위, TEAM:팀단위    
     FROM #FP임시 A 
		  INNER JOIN  F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.점포코드 = B.점포코드 
		--AND CASE WHEN B.점포코드 = '0000000001' THEN 'T'
		--         ELSE ISNULL(B.수수료대상유무,'F')
		--	   END
		--  = 
		--  CASE WHEN B.점포코드 = '0000000001' THEN 'T'
		--	   ELSE 'T'
		--	   END --AND 점포영업유무 ='T'  --※회사전체 조직으로 조회		  
    GROUP BY A.FP코드, A.점포코드, B.회사코드, B.채널, B.채널명, B.본부, B.본부명, B.사업단, B.사업단명, B.지사, B.지사명, B.지점, B.점포명, A.팀코드


   --점포마스터에서 팀명 대체함   
   UPDATE A 
      SET 팀명 = B.점포명
	 FROM #기초데이터 A
	      INNER JOIN 점포마스터 B  ON A.팀코드 = B.점포코드
    WHERE ISNULL(A.팀명,'') = ''

   --FP명 대체함   
   UPDATE A 
      SET FP명 = B.사원명
	 FROM #기초데이터 A
	      INNER JOIN 사원마스터 B  ON A.FP코드 = B.사원코드
    WHERE ISNULL(A.FP코드,'') <> ''
   /*************************************************************************************************************
      0-3. [FP별] 상세내역에서 총지급액, 실적(C01), 소득(C02), 공제(C04), 기초데이터(팀/FP별) 작업 (끝)
    *************************************************************************************************************/

 
   /******************************************************************************************************
                                          1. 회사계 작업 (시작)
    ******************************************************************************************************/
   IF @작업자권한 <= '04'  --지사장 권한 까지 보여줌
   BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,
                    NO_SORT1, NO_SORT2
                   )
        SELECT A.회사      AS 지역코드,       
        	   '회사계'    AS 지역명,   
        	   A.회사      AS 관리지사코드, 
        	   ''          AS 관리지사명, 
        	   A.회사      AS 점포코드, 
        	   ''          AS 점포명,
               ISNULL((C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
               ISNULL((C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
        	   ISNULL((C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
        	   ISNULL((C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
        	   ISNULL((C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
        	   ISNULL((C01_1006), 0)  AS C01_1006, --[업적]  유지율
        	   ISNULL((C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
        	   ISNULL((C01_1008), 0)  AS C01_1008, --[업적]  가감율
        	   ISNULL((C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
        	   ISNULL((C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
        	   ISNULL((C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
        	   ISNULL((C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
     		   ISNULL((C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
        	   ISNULL((C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
        	   ISNULL((C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
        	   ISNULL((C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
     		   ISNULL((C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
     		   ISNULL((C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
     		   ISNULL((C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
     		   ISNULL((C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
     		   ISNULL((C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
     		   ISNULL((C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
     		   ISNULL((C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
     		   ISNULL((C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
     		   ISNULL((C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
     		   ISNULL((C02_1026), 0)  AS C02_1026, --[PRO] 본사
     		   ISNULL((C02_1028), 0)  AS C02_1028, --[PRO] FP
     		   ISNULL((C02_1029), 0)  AS C02_1029, --[PRO] 지사2
     		   ISNULL((C02_1030), 0)  AS C02_1030, --[PRO] 지역
     		   ISNULL((C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
     		   ISNULL((C04_1032), 0)  AS C04_1032, --[공제] 기타환수
     		   ISNULL((C04_1033), 0)  AS C04_1033, --[공제] 임차환수
     		   ISNULL((C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          
        	   ISNULL((총지급액),0)   AS 총지급액, 
        	   ISNULL((세금),0)       AS 세금, 
        	   ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	           1 NO_SORT1,
   	           0 NO_SORT2  
          FROM #기초데이터 A
         WHERE A.점포코드 = '0000000001'
     	   AND A.계산단위 = 'JIUM'         --※ 'JIUM':지점단위에 이미 팀자료까지 포함되어 있으므로
   END
   /******************************************************************************************************
                                          1. 회사계 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                          2. 전체 지사계 작업 (시작)
    ******************************************************************************************************/
   IF @작업자권한 <= '04'  --지사장 권한 까지 보여줌
   BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
        SELECT 'JISA'      AS 지역코드,       
        	   '지사계'    AS 지역명,   
        	   'JISA'      AS 관리지사코드, 
        	   ''          AS 관리지사명, 
        	   'JISA'      AS 점포코드, 
        	   ''          AS 점포명,
     		   ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
               ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
        	   ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
        	   ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
        	   ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
			   CASE WHEN SUM(C01_1006_2) = 0 THEN 0
					ELSE ISNULL(SUM(C01_1006_1) / SUM(C01_1006_2) * 100, 0)
					END					 AS C01_1006, --[업적]  유지율
        	   ISNULL(MAX(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
        	   ISNULL(MAX(C01_1008), 0)  AS C01_1008, --[업적]  가감율
        	   ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
        	   ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
        	   ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
        	   ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
     		   ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
        	   ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
        	   ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
        	   ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
     		   ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
     		   ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
     		   ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
     		   ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
     		   ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
     		   ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
     		   ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
     		   ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
     		   ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
     		   ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
     		   ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
     		   ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
     		   ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
     		   ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
     		   ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
     		   ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
     		   ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          
        	   ISNULL(SUM(총지급액),0)   AS 총지급액, 
        	   ISNULL(SUM(세금),0)       AS 세금, 
        	   ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	           2 NO_SORT1,
   	           0 NO_SORT2 
          FROM #기초데이터 A
         WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외,  S&A본부사무국 
     	   AND A.계산단위 = 'JIUM'         --※ 'JIUM':지점단위에 이미 팀자료까지 포함되어 있으므로
   END
   /******************************************************************************************************
                                          2. 전체 지사계 작업 (끝)
    ******************************************************************************************************/
	

   /******************************************************************************************************
                                          3. 본부계 작업 (시작)
    ******************************************************************************************************/
   IF @작업자권한 <= '04'  --지사장 권한 까지 보여줌
   BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
        SELECT A.본부      AS 지역코드,       
        	   A.본부명    AS 지역명,   
        	   A.본부      AS 관리지사코드, 
        	   A.본부명    AS 관리지사명, 
        	   A.본부      AS 점포코드, 
        	   ''          AS 점포명,
               ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
               ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
        	   ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
        	   ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
        	   ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
			   CASE WHEN SUM(C01_1006_2) = 0 THEN 0
					ELSE ISNULL(SUM(C01_1006_1) / SUM(C01_1006_2) * 100, 0)
					END					 AS C01_1006, --[업적]  유지율
        	   ISNULL(MAX(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
        	   ISNULL(MAX(C01_1008), 0)  AS C01_1008, --[업적]  가감율
        	   ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
        	   ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
        	   ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
        	   ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
     		   ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
        	   ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
        	   ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
        	   ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
     		   ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
     		   ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
     		   ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
     		   ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
     		   ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
     		   ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
     		   ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
     		   ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
     		   ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
     		   ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
     		   ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
     		   ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
     		   ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
     		   ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
     		   ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
     		   ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
     		   ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          
        	   ISNULL(SUM(총지급액),0)   AS 총지급액, 
        	   ISNULL(SUM(세금),0)       AS 세금, 
        	   ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	           3 NO_SORT1,
   	           1 NO_SORT2 
          FROM #기초데이터 A	      
         WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외
     	   AND A.계산단위 = 'JIUM'         --※ 'JIUM':지점단위에 이미 팀자료까지 포함되어 있으므로
     	   AND A.본부 IN (SELECT DISTINCT 본부 
                           FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B  --※지점만 선택시 상위 본부 합 구할때(A,B,C 지점중에서 A지점 선택시 -> A지점이 속한 본부 전체합 = 본부합)			  
     					  )
         GROUP BY A.본부, A.본부명
   END
   /******************************************************************************************************
                                          3. 본부계 작업 (끝)
    ******************************************************************************************************/
	

   /******************************************************************************************************
                                          4. 지사계 작업 (시작)
    ******************************************************************************************************/
   IF @작업자권한 <= '04'  --지사장 권한 까지 보여줌
   BEGIN
        --(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)   
        IF @점포레벨 <= '5'
        BEGIN
             INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
                         C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                         C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
          			     C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
          			     C04_1032, C04_1033, C04_1034,
             			 총지급액, 세금,     펌뱅킹금액,	
                         NO_SORT1, NO_SORT2
                        )
             SELECT A.본부      AS 지역코드,       
             	    A.본부명    AS 지역명,   
             	    A.지사      AS 관리지사코드, 
             	    A.지사명    AS 관리지사명, 
             	    A.지사      AS 점포코드, 
             	    ''          AS 점포명,
                    ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
                    ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
             	    ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
             	    ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
             	    ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
					CASE WHEN SUM(C01_1006_2) = 0 THEN 0
					ELSE ISNULL(SUM(C01_1006_1) / SUM(C01_1006_2) * 100, 0)
					END					 AS C01_1006, --[업적]  유지율
             	    ISNULL(MAX(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
             	    ISNULL(MAX(C01_1008), 0)  AS C01_1008, --[업적]  가감율
             	    ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
             	    ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
             	    ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
             	    ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
          		    ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
             	    ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
             	    ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
             	    ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
          		    ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
          		    ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
          		    ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
          		    ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
          		    ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
          		    ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
          		    ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
          		    ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
          		    ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
          		    ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
          		    ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
          		    ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
          		    ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
          		    ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
          		    ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
          		    ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
          		    ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          		 
             	    ISNULL(SUM(총지급액),0)   AS 총지급액, 
             	    ISNULL(SUM(세금),0)       AS 세금, 
             	    ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	                3 NO_SORT1,
   	                2 NO_SORT2 
               FROM #기초데이터 A
          	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드  --※선택한 조직 합 구할때(지점선택시 -> 지점합 = 지사함)
              WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271')  --회사코드 제외
          	    AND A.계산단위 = 'JIUM'         --※ 'JIUM':지점단위에 이미 팀자료까지 포함되어 있으므로	
     /*		   	   
          	    AND A.지사 IN (SELECT DISTINCT 지사 
                                FROM F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B  --※지점만 선택시 상위 지사 합 구할때(A,B,C 지점중에서 A지점 선택시 -> A,B,C 지점 전체합 = 지사합)
          					  )         
     */
               GROUP BY A.본부, A.본부명, A.지사, A.지사명

         END
         ELSE   --팀레벨인 경우 (지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)
         BEGIN
             INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명, 
                         C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                         C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
          			     C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
          			     C04_1032, C04_1033, C04_1034,
             			 총지급액, 세금,     펌뱅킹금액,	
                         NO_SORT1, NO_SORT2
                        )
                SELECT A.본부      AS 지역코드,       
                	   A.본부명    AS 지역명,   
                	   A.지사      AS 관리지사코드, 
                	   A.지사명    AS 관리지사명, 
             	       A.지사      AS 점포코드, 
             	       ''          AS 점포명,
                       ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
                       ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
             	       ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
             	       ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
             	       ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
             	       CASE WHEN SUM(C01_1006_2) = 0 THEN 0
							ELSE ISNULL(SUM(C01_1006_1) / SUM(C01_1006_2) * 100, 0)
							END					 AS C01_1006, --[업적]  유지율
             	       ISNULL(MAX(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
             	       ISNULL(MAX(C01_1008), 0)  AS C01_1008, --[업적]  가감율
             	       ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
             	       ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
             	       ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
             	       ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
          		       ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
             	       ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
             	       ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
             	       ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
          		       ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
          		       ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
          		       ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
          		       ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
          		       ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
          		       ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
          		       ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
          		       ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
          		       ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
          		       ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
          		       ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
          		       ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
          		       ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
          		       ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
          		       ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
          		       ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
          		       ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          		 	   
             	       ISNULL(SUM(총지급액),0)   AS 총지급액, 
             	       ISNULL(SUM(세금),0)       AS 세금, 
             	       ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	                   3 NO_SORT1,
   	                   2 NO_SORT2 
                  FROM #기초데이터 A
                       INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.팀코드 = B.점포코드  --※선택한 조직으로 조회
                 WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
			       AND A.계산단위 = 'TEAM'         --※ TEAM:팀단위
	               AND A.FP코드 LIKE @n사원코드
	               --AND A.총지급액 <> 0
	             GROUP BY A.본부, A.본부명, A.지사, A.지사명
         END
   END
   /******************************************************************************************************
                                          4. 지사계 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      5. 기초데이터(지점) 작업 (시작)
    ******************************************************************************************************/
   --(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)   
   IF @점포레벨 <= '5'
   BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
        SELECT A.본부      AS 지역코드,       
        	   A.본부명    AS 지역명,   
        	   A.지사      AS 관리지사코드, 
        	   A.지사명    AS 관리지사명, 
        	   A.점포코드  AS 점포코드, 
        	   A.점포명    AS 점포명,
               ISNULL((C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
               ISNULL((C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
        	   ISNULL((C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
        	   ISNULL((C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
        	   ISNULL((C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
        	   ISNULL((C01_1006), 0)  AS C01_1006, --[업적]  유지율
        	   ISNULL((C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
        	   ISNULL((C01_1008), 0)  AS C01_1008, --[업적]  가감율
        	   ISNULL((C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
        	   ISNULL((C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
        	   ISNULL((C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
        	   ISNULL((C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
     		   ISNULL((C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
        	   ISNULL((C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
        	   ISNULL((C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
        	   ISNULL((C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
     		   ISNULL((C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
     		   ISNULL((C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
     		   ISNULL((C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
     		   ISNULL((C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
     		   ISNULL((C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
     		   ISNULL((C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
     		   ISNULL((C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
     		   ISNULL((C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
     		   ISNULL((C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
     		   ISNULL((C02_1026), 0)  AS C02_1026, --[PRO] 본사
     		   ISNULL((C02_1028), 0)  AS C02_1028, --[PRO] FP
     		   ISNULL((C02_1029), 0)  AS C02_1029, --[PRO] 지사2
     		   ISNULL((C02_1030), 0)  AS C02_1030, --[PRO] 지역
     		   ISNULL((C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
     		   ISNULL((C04_1032), 0)  AS C04_1032, --[공제] 기타환수
     		   ISNULL((C04_1033), 0)  AS C04_1033, --[공제] 임차환수
     		   ISNULL((C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
     
        	   ISNULL((총지급액),0)   AS 총지급액, 
        	   ISNULL((세금),0)       AS 세금, 
        	   ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	           3 NO_SORT1,
   	           3 NO_SORT2 
          FROM #기초데이터 A
               INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드  --※선택한 조직 합 구할때(지점선택시 -> 지점합 = 지사함)
         WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
		   AND A.계산단위 = 'JIUM'         --※ 'JIUM':지점단위에 이미 팀자료까지 포함되어 있으므로
	       --AND A.총지급액 <> 0
    END
    ELSE   --팀레벨인 경우 (지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)
    BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명, 
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
           SELECT A.본부      AS 지역코드,       
           	      A.본부명    AS 지역명,   
           	      A.지사      AS 관리지사코드, 
           	      A.지사명    AS 관리지사명, 
           	      A.점포코드  AS 점포코드, 
           	      A.점포명    AS 점포명,
                  ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
                  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
             	  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
             	  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
             	  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
             	  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]  유지율
             	  ISNULL(SUM(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
             	  ISNULL(SUM(C01_1008), 0)  AS C01_1008, --[업적]  가감율
             	  ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
             	  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
             	  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
             	  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
          		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
             	  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
             	  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
             	  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
          		  ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
          		  ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
          		  ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
          		  ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
          		  ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
          		  ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
          		  ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
          		  ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
          		  ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
          		  ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
          		  ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
          		  ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
          		  ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
          		  ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
          		  ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
          		  ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
          		  ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          		  
             	  ISNULL(SUM(총지급액),0)   AS 총지급액, 
             	  ISNULL(SUM(세금),0)       AS 세금, 
             	  ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	              3 NO_SORT1,
   	              3 NO_SORT2 
             FROM #기초데이터 A
                  INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.팀코드 = B.점포코드  --※선택한 조직으로 조회
            WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
			  AND A.계산단위 = 'TEAM'         --※ TEAM:팀단위
	          AND A.FP코드 LIKE @n사원코드
	          --AND A.총지급액 <> 0
	        GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.점포코드, A.점포명
    END
   /******************************************************************************************************
                                      5. 기초데이터(지점) 작업 (끝)
    ******************************************************************************************************/
   

   /******************************************************************************************************
                                      6. 기초데이터(팀) 작업 (시작)
    ******************************************************************************************************/
   --(지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)   
   IF @점포레벨 <= '5'
   BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명, 팀코드, 팀명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
           SELECT A.본부      AS 지역코드,       
           	      A.본부명    AS 지역명,   
           	      A.지사      AS 관리지사코드, 
           	      A.지사명    AS 관리지사명, 
           	      A.점포코드  AS 점포코드, 
           	      A.점포명    AS 점포명,
		          A.팀코드    AS 팀코드, 
   	              A.팀명      AS 팀명,
                  ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
                  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
             	  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
             	  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
             	  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
             	  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]  유지율
             	  ISNULL(SUM(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
             	  ISNULL(SUM(C01_1008), 0)  AS C01_1008, --[업적]  가감율
             	  ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
             	  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
             	  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
             	  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
          		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
             	  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
             	  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
             	  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
          		  ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
          		  ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
          		  ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
          		  ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
          		  ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
          		  ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
          		  ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
          		  ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
          		  ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
          		  ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
          		  ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
          		  ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
          		  ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
          		  ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
          		  ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
          		  ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
          		  ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          		  
             	  ISNULL(SUM(총지급액),0)   AS 총지급액, 
             	  ISNULL(SUM(세금),0)       AS 세금, 
             	  ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	              3 NO_SORT1,
   	              4 NO_SORT2 
             FROM #기초데이터 A
                  INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.점포코드 = B.점포코드  --※선택한 조직으로 조회
            WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
			  AND A.계산단위 = 'TEAM'         --※ TEAM:팀단위
	          AND A.FP코드 LIKE @n사원코드
	          --AND A.총지급액 <> 0
	        GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.점포코드, A.점포명, A.팀코드, A.팀명
    END
    ELSE   --팀레벨인 경우 (지점 -> 점포레벨 : 5, 팀 -> 점포레벨 : 6)
    BEGIN
        INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명, 팀코드, 팀명,
                    C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
                    C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     			    C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     			    C04_1032, C04_1033, C04_1034,
        			총지급액, 세금,     펌뱅킹금액,	
                    NO_SORT1, NO_SORT2
                   )
           SELECT A.본부      AS 지역코드,       
           	      A.본부명    AS 지역명,   
           	      A.지사      AS 관리지사코드, 
           	      A.지사명    AS 관리지사명, 
           	      A.점포코드  AS 점포코드, 
           	      A.점포명    AS 점포명,
		          A.팀코드    AS 팀코드, 
   	              A.팀명      AS 팀명,
                  ISNULL(SUM(C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
                  ISNULL(SUM(C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
             	  ISNULL(SUM(C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
             	  ISNULL(SUM(C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
             	  ISNULL(SUM(C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
             	  ISNULL(SUM(C01_1006), 0)  AS C01_1006, --[업적]  유지율
             	  ISNULL(SUM(C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
             	  ISNULL(SUM(C01_1008), 0)  AS C01_1008, --[업적]  가감율
             	  ISNULL(SUM(C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
             	  ISNULL(SUM(C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
             	  ISNULL(SUM(C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
             	  ISNULL(SUM(C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
          		  ISNULL(SUM(C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
             	  ISNULL(SUM(C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
             	  ISNULL(SUM(C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
             	  ISNULL(SUM(C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
          		  ISNULL(SUM(C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
          		  ISNULL(SUM(C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
          		  ISNULL(SUM(C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
          		  ISNULL(SUM(C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
          		  ISNULL(SUM(C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
          		  ISNULL(SUM(C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
          		  ISNULL(SUM(C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
          		  ISNULL(SUM(C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
          		  ISNULL(SUM(C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
          		  ISNULL(SUM(C02_1026), 0)  AS C02_1026, --[PRO] 본사
          		  ISNULL(SUM(C02_1028), 0)  AS C02_1028, --[PRO] FP
          		  ISNULL(SUM(C02_1029), 0)  AS C02_1029, --[PRO] 지사2
          		  ISNULL(SUM(C02_1030), 0)  AS C02_1030, --[PRO] 지역
          		  ISNULL(SUM(C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
          		  ISNULL(SUM(C04_1032), 0)  AS C04_1032, --[공제] 기타환수
          		  ISNULL(SUM(C04_1033), 0)  AS C04_1033, --[공제] 임차환수
          		  ISNULL(SUM(C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
          		  
             	  ISNULL(SUM(총지급액),0)   AS 총지급액, 
             	  ISNULL(SUM(세금),0)       AS 세금, 
             	  ISNULL(SUM(펌뱅킹금액),0) AS 펌뱅킹금액,
   	              3 NO_SORT1,
   	              4 NO_SORT2 
             FROM #기초데이터 A
                  INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.팀코드 = B.점포코드  --※선택한 조직으로 조회
            WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
			  AND A.계산단위 = 'TEAM'         --※ TEAM:팀단위
	          AND A.FP코드 LIKE @n사원코드
	          --AND A.총지급액 <> 0
	        GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.점포코드, A.점포명, A.팀코드, A.팀명
    END
   /******************************************************************************************************
                                      6. 기초데이터(팀) 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                                      7. 기초데이터(FP) 작업 (시작)
    ******************************************************************************************************/
   INSERT #RST(지역코드, 지역명,   관리지사코드, 관리지사명, 점포코드, 점포명, 팀코드, 팀명, FP코드, FP명,
               C01_1001, C01_1002, C01_1003, C01_1004,   C01_1005, C01_1006, C01_1007, C01_1008, C01_1009, C02_1010,
               C02_1011, C02_1012, C02_1013, C02_1014,   C02_1015, C02_1016, C02_1017, C02_1018, C02_1019, C02_1020,
     		   C02_1021, C02_1022, C02_1023, C02_1024,	 C02_1025, C02_1026, C02_1028, C02_1029, C02_1030, C04_1031,
     		   C04_1032, C04_1033, C04_1034,
        	   총지급액, 세금,     펌뱅킹금액,	
               NO_SORT1, NO_SORT2
              )
   SELECT A.본부      AS 지역코드,       
   	      A.본부명    AS 지역명,   
   	      A.지사      AS 관리지사코드, 
   	      A.지사명    AS 관리지사명, 
   	      A.점포코드  AS 점포코드, 
   	      A.점포명    AS 점포명,
		  A.팀코드    AS 팀코드, 
   	      A.팀명      AS 팀명,
		  A.FP코드    AS FP코드,
		  C.사원명    AS FP명,

          ISNULL((C01_1001), 0)  AS C01_1001, --[업적]  신계약건수
          ISNULL((C01_1002), 0)  AS C01_1002, --[업적]  월납초회p
          ISNULL((C01_1003), 0)  AS C01_1003, --[업적]  초년도환산월초
          ISNULL((C01_1004), 0)  AS C01_1004, --[업적]  환수환산월초
          ISNULL((C01_1005), 0)  AS C01_1005, --[업적]  초년도정산GA
          ISNULL((C01_1006), 0)  AS C01_1006, --[업적]  유지율
          ISNULL((C01_1007), 0)  AS C01_1007, --[업적]  지표적용회차
          ISNULL((C01_1008), 0)  AS C01_1008, --[업적]  가감율
          ISNULL((C01_1009), 0)  AS C01_1009, --[업적]  부활환산월초
          ISNULL((C02_1010), 0)  AS C02_1010, --[수수료]  모집수수료
          ISNULL((C02_1011), 0)  AS C02_1011, --[수수료]  유지수수료
          ISNULL((C02_1012), 0)  AS C02_1012, --[수수료]  모집유지(수금변경)
     	  ISNULL((C02_1013), 0)  AS C02_1013, --[수수료]  모집유지(부활환급)
          ISNULL((C02_1014), 0)  AS C02_1014, --[수수료]  성과수수료
          ISNULL((C02_1015), 0)  AS C02_1015, --[수수료]  관리수수료
          ISNULL((C02_1016), 0)  AS C02_1016, --[수수료]  사무실지원비
     	  ISNULL((C02_1017), 0)  AS C02_1017, --[수수료]  전략상품지원수수료
     	  ISNULL((C02_1018), 0)  AS C02_1018, --[수수료]  일시납수수료
     	  ISNULL((C02_1019), 0)  AS C02_1019, --[수수료]  장기유지수수료
     	  ISNULL((C02_1020), 0)  AS C02_1020, --[수수료]  Override수수료
     	  ISNULL((C02_1021), 0)  AS C02_1021, --[수수료]  유지율보너스수수료
     	  ISNULL((C02_1022), 0)  AS C02_1022, --[수수료]  연금전환지원비
     	  ISNULL((C02_1023), 0)  AS C02_1023, --[수수료]  기타수수료
     	  ISNULL((C02_1024), 0)  AS C02_1024, --[수수료]  선지원수수료
     	  ISNULL((C02_1025), 0)  AS C02_1025, --[수수료]  보장성판매수수료
     	  ISNULL((C02_1026), 0)  AS C02_1026, --[PRO] 본사
     	  ISNULL((C02_1028), 0)  AS C02_1028, --[PRO] FP
     	  ISNULL((C02_1029), 0)  AS C02_1029, --[PRO] 지사2
     	  ISNULL((C02_1030), 0)  AS C02_1030, --[PRO] 지역
     	  ISNULL((C04_1031), 0)  AS C04_1031, --[공제] 수수료환수
     	  ISNULL((C04_1032), 0)  AS C04_1032, --[공제] 기타환수
     	  ISNULL((C04_1033), 0)  AS C04_1033, --[공제] 임차환수
     	  ISNULL((C04_1034), 0)  AS C04_1034, --[공제] 선지원환수
     
          ISNULL((총지급액),0)   AS 총지급액, 
          ISNULL((세금),0)       AS 세금, 
          ISNULL((펌뱅킹금액),0) AS 펌뱅킹금액,
   	      3 NO_SORT1,
   	      7 NO_SORT2 
     FROM #기초데이터 A
          INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON A.팀코드 = B.점포코드  --※선택한 조직으로 조회
		  LEFT OUTER JOIN 사원마스터 C ON A.FP코드 = C.사원코드
    WHERE A.점포코드 NOT IN ('0000000001','0000000010','0000000271') --회사코드 제외
	  AND A.계산단위 = 'TEAM'         --※ TEAM:팀단위
	  AND A.FP코드 LIKE @n사원코드
	  --AND A.총지급액 <> 0    (금액 +, - 인 경우 발생)
   /******************************************************************************************************
                                      7. 기초데이터(FP) 작업 (끝)
    ******************************************************************************************************/
	   
   /******************************************************************************************************
                                      8. 순서맞추기 (시작)
    ******************************************************************************************************/
   --1.지점기준
   UPDATE A
	  SET 순서3 = b.순서3
	 FROM #RST A
	      INNER JOIN 점포마스터 B ON A.점포코드 = B.점포코드
   WHERE A.팀코드 = ''

   --2.팀기준
   UPDATE A
	  SET 순서3 = b.순서3
	 FROM #RST A
	      INNER JOIN 점포마스터 B ON A.팀코드 = B.점포코드
   WHERE A.팀코드 <> ''
   /******************************************************************************************************
                                      8. 순서맞추기 (끝)
    ******************************************************************************************************/


	/******************************************************************************************************
                                     가감율 (시작)
    ******************************************************************************************************/
	update #RST
	set C01_1008 = CASE WHEN ( ISNULL(C01_1006, 0)	 = 0 ) THEN 
						CASE WHEN 총지급액 = 0 THEN 0
						     ELSE 100
							 END
						ELSE
						CASE WHEN ( ISNULL(C01_1007, 0) < 7 ) AND ( ISNULL(C01_1006, 0)	 < 90 ) THEN 80 ELSE
							CASE WHEN (ISNULL(C01_1007, 0) < 7 ) AND ( ISNULL(C01_1006, 0)	 >= 90 ) THEN 100 ELSE
								CASE WHEN ( ISNULL(C01_1007, 0) >= 7 ) AND ( ISNULL(C01_1006, 0)	 >= 95 ) THEN 110 ELSE
									CASE WHEN ( ISNULL(C01_1007, 0) >= 7 ) AND ( ISNULL(C01_1006, 0)	 >= 90 ) THEN 105 ELSE
										CASE WHEN ( ISNULL(C01_1007, 0) >= 7 ) AND ( ISNULL(C01_1006, 0)	 >= 85 ) THEN 100 ELSE
											CASE WHEN ( ISNULL(C01_1007, 0) >= 7 ) AND ( ISNULL(C01_1006, 0)	 >= 80 ) THEN 95 ELSE
												CASE WHEN ( ISNULL(C01_1007, 0) >= 7 ) AND ( ISNULL(C01_1006, 0)	 < 80 ) THEN 80 ELSE 0 END
											END
										END
									END
								END
							END
						END
					END


   /******************************************************************************************************
                                      9. 결과 조회 (시작)
    --최종결과 조회 (수입수수료 정산결과화면[IncomePgm_S.xfdl]에서 원수사별 DATA SET을 공통으로 사용하기 위해서)     
    ******************************************************************************************************/
   SELECT @업적년월     AS Column0, 
          지역코드      AS Column1,  --본부코드
 		  지역명        AS Column2,  --본부명
 		  관리지사코드  AS Column3,  --지사코드
 		  관리지사명    AS Column4,  --지사명
 		  점포코드      AS Column5,  --점포코드
          점포명        AS Column6,  --점포명
 		  팀코드        AS Column7,  --팀코드
 		  팀명          AS Column8,  --팀명
 		  FP코드        AS Column90,  --FP사번
		  FP명          AS Column91,  --FP성명

          C01_1001      AS Column10, --[업적]  신계약건수
          C01_1002      AS Column11, --[업적]  월납초회p
          C01_1003      AS Column12, --[업적]  초년도환산월초
          C01_1004      AS Column13, --[업적]  환수환산월초
          C01_1005      AS Column14, --[업적]  초년도정산GA
          C01_1006      AS Column15, --[업적]  유지율
          C01_1007      AS Column16, --[업적]  지표적용회차
          C01_1008      AS Column17, --[업적]  가감율
          C01_1009      AS Column18, --[업적]  부활환산월초
          C02_1010      AS Column19, --[수수료]  모집수수료
          C02_1011      AS Column20, --[수수료]  유지수수료
          C02_1012      AS Column21, --[수수료]  모집유지(수금변경)
		  C02_1013		AS Column22, --[수수료]  모집유지(부활환급)
          C02_1014      AS Column23, --[수수료]  성과수수료
          C02_1015      AS Column24, --[수수료]  관리수수료
          C02_1016      AS Column25, --[수수료]  사무실지원비
		  C02_1017      AS Column26, --[수수료]  전략상품지원수수료
		  C02_1018      AS Column27, --[수수료]  일시납수수료
		  C02_1019      AS Column28, --[수수료]  장기유지수수료
		  C02_1020		AS Column29, --[수수료]  Override수수료
		  C02_1021		AS Column30, --[수수료]  유지율보너스수수료
		  C02_1022		AS Column31, --[수수료]  연금전환지원비
		  C02_1023		AS Column32, --[수수료]  기타수수료
		  C02_1024		AS Column33, --[수수료]  선지원수수료
		  C02_1025		AS Column34, --[수수료]  보장성판매수수료
		  C02_1026		AS Column35, --[PRO] 본사
		  C02_1028		AS Column36, --[PRO] FP
		  C02_1029		AS Column37, --[PRO] 지사2
		  C02_1030		AS Column38, --[PRO] 지역
		  C04_1031		AS Column39, --[공제] 수수료환수
		  C04_1032		AS Column40, --[공제] 기타환수
		  C04_1033		AS Column41, --[공제] 임차환수
		  C04_1034		AS Column42, --[공제] 선지원환수

		  ''			AS Column43, --지사



		  총지급액      AS Column50,
          세금          AS Column51, 
          펌뱅킹금액    AS Column52,
          ''            AS Column53,  --PROMOTION
          ''            AS Column54,  --DIFAMOUNT
		  NO_SORT1,
   	      NO_SORT2
    FROM #RST	     
    ORDER BY NO_SORT1, 순서3, 지역코드, 관리지사코드, 점포코드, 팀코드, NO_SORT2
   /******************************************************************************************************
                                      9. 결과 조회 (끝)
    ******************************************************************************************************/

END




