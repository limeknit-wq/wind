

/***************************************************************
-- 작성일	:	2016.06.27
-- 작성자	:	B.S.H
-- 설명		:	지사수수료 총괄내역 시점별 레포트 - 생성

-- 변경이력	:   2016.12.06 비례, 자동차 수수료 항목 추가 BSPARK
-- 참고사항	: 

-- 신 PROC : EXEC [GaSysII]..[P_JisaPayListMasterViewPoint_수수료내역총괄_지사계_팀포함] '201701', 'ALL', 'ADMIN' 


-- Drop Proc P_JisaPayListMasterViewPoint_수수료내역총괄_지사계_팀포함
***************************************************************/

CREATE PROC [dbo].[P_JisaPayListMasterViewPoint_수수료내역총괄_지사계_팀포함]  
 @업적년월		AS VARCHAR(6),		--기준년월
 @보험사코드	AS VARCHAR(10),		--보험사코드
 @사용자		AS VARCHAR(10)		--로그인 사용자
AS
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 

--************************  임시 테이블 생성 (시작)  ************************
CREATE TABLE #임시(
점포코드         VARCHAR(10),
보험사코드       VARCHAR(10),
항목구분코드     VARCHAR(10), 
레포트총괄코드   VARCHAR(10), 
레포트총괄명     VARCHAR(50), 
금액             NUMERIC(26,8) DEFAULT 0,
총지급액         NUMERIC(18,0) DEFAULT 0
)

CREATE TABLE #RST(
 점포코드        VARCHAR(10) DEFAULT '', 
 보험사코드      VARCHAR(10) DEFAULT '', 
 장단자동차구분  VARCHAR(10) DEFAULT '', 

 C01_1001      NUMERIC(18,0) DEFAULT 0, --[업적] 신계약건수
 C01_1002      NUMERIC(18,0) DEFAULT 0, --[업적] 신계약월P
 C01_1003      NUMERIC(18,0) DEFAULT 0, --[업적] 환수(수정)P
 C01_1004      NUMERIC(18,0) DEFAULT 0, --[업적] 정산P
 C01_1005      NUMERIC(18,0) DEFAULT 0, --[업적] 유지율
 C01_1006      NUMERIC(18,0) DEFAULT 0, --[업적] 일반건수
 C01_1007      NUMERIC(18,0) DEFAULT 0, --[업적] 일반보험료 

 C02_1008      NUMERIC(18,0) DEFAULT 0, --[수수료] 성과
 C02_1009      NUMERIC(18,0) DEFAULT 0, --[수수료] 모집+유지 
 C02_1010      NUMERIC(18,0) DEFAULT 0, --[수수료] 기타
 C02_1011      NUMERIC(18,0) DEFAULT 0, --[수수료] 일반
 C02_1012      NUMERIC(18,0) DEFAULT 0, --[수수료] 환수
 C02_1016      NUMERIC(18,0) DEFAULT 0, --[수수료] 임차환수	
  
 C02_1013      NUMERIC(18,0) DEFAULT 0, --[시상] 지사
 C02_1014      NUMERIC(18,0) DEFAULT 0, --[시상] FP
 C02_1015      NUMERIC(18,0) DEFAULT 0, --[시상] 지역

 총지급액      NUMERIC(18,0) DEFAULT 0,
 단위구분      VARCHAR(10) DEFAULT ''    --JIJUM : 지점단위, TEAM : 팀단위
)

--공제
CREATE TABLE #BRDEDUCT(
 CD_COMPANY        VARCHAR(10),
 ISRCORPCD         VARCHAR(10),
 DEDUCT_AMT01      NUMERIC(18,0) DEFAULT 0, 
 DEDUCT_AMT02      NUMERIC(18,0) DEFAULT 0, 
 DEDUCT_AMT03      NUMERIC(18,0) DEFAULT 0, 
 DEDUCT_AMT04      NUMERIC(18,0) DEFAULT 0, 
 DEDUCT_AMT05      NUMERIC(18,0) DEFAULT 0, 
 DEDUCT_TAX        NUMERIC(18,0) DEFAULT 0, 
 SEND_AMOUNT       NUMERIC(18,0) DEFAULT 0
)
--************************  임시 테이블 생성 (끝)  ************************

IF (@보험사코드 = '' OR @보험사코드 = '전체')  SET @보험사코드 = 'ALL'

BEGIN  
			
   /******************************************************************************************************
                             1. 항목코드 = 레포트 코드 매칭 작업 (시작)
    -- IS302(지사정산총괄내역)
    ******************************************************************************************************/
    --항목코드 = 레포트 코드 매칭	
    SELECT A.ISRCORPCD, A.INITEMGBCD, A.INITEMCD, A.RPT_INITEMCD_TOT, A.INITEMNM, A.SORTNUM, B.NM_CODE AS 항목명
      INTO #기준코드
      FROM IS_INCOMEITEMCODE A (NOLOCK)
           INNER JOIN SY_HRCODE B (NOLOCK) ON A.RPT_INITEMCD_TOT = B.CD_CODE AND B.CL_CODE = 'IS302' AND B.CD_CODE <> '*' AND B.YN_USE = 'T'
     WHERE (@보험사코드 = 'ALL' OR A.ISRCORPCD = @보험사코드)	   	 
       AND ISNULL(A.RPT_INITEMCD_TOT,'') <> ''
   /******************************************************************************************************
                             1. 항목코드 = 레포트 코드 매칭 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                             2. 수수료 기초데이터(점포별) 작업 (시작)
    ******************************************************************************************************/
   --1.총지급액
   INSERT #임시(점포코드, 보험사코드, 총지급액)
   SELECT CD_COMPANY, 
          ISRCORPCD,
   	      ISNULL(SUM(PAYTOTAL), 0) AS PAYTOTAL
     FROM IS_INCOMETOTAL (NOLOCK)
    WHERE ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR ISRCORPCD = @보험사코드)
	  AND CD_COMPANY <> '0000000001'
    GROUP BY CD_COMPANY, ISRCORPCD
   HAVING ISNULL(SUM(PAYTOTAL), 0) <> 0
	  
   --2.실적(C01)
   INSERT #임시(점포코드, 보험사코드, 항목구분코드, 레포트총괄코드, 레포트총괄명, 금액)
   SELECT A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명,
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR A.ISRCORPCD = @보험사코드)
	  AND A.CD_COMPANY <> '0000000001'
      AND A.INITEMGBCD = 'C01'
    GROUP BY A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명
   
   --3.소득(C02), 공제(C04)
   INSERT #임시(점포코드, 보험사코드, 항목구분코드, 레포트총괄코드, 레포트총괄명, 금액)
   SELECT A.CD_COMPANY,A.ISRCORPCD,  A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명,
   	      ISNULL(SUM(A.INCOMEAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMEDETAIL A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR A.ISRCORPCD = @보험사코드)
	  AND A.CD_COMPANY <> '0000000001'
      AND A.INITEMGBCD <> 'C01'
    GROUP BY A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명
    

   --4.점포별 금액합(기초 DATA)
   INSERT #RST (
                점포코드, 보험사코드, 장단자동차구분,
                C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C01_1006, C01_1007,
                C02_1008, C02_1009, C02_1010, C02_1011, C02_1012, C02_1016,
				C02_1013, C02_1014, C02_1015, 총지급액, 단위구분
               )
   SELECT 점포코드, 
          보험사코드,
          LEFT(보험사코드, 3) AS 장단자동차구분,
          ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적] 신계약월P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적] 환수(수정)P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적] 정산P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적] 유지율
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1006' THEN 금액 ELSE 0 END), 0) AS C01_1006, --[업적] 일반건수
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1007' THEN 금액 ELSE 0 END), 0) AS C01_1007, --[업적] 일반보험료

   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1008' THEN 금액 ELSE 0 END), 0) AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1009' THEN 금액 ELSE 0 END), 0) AS C02_1009, --[수수료] 모집+유지
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료] 기타
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[수수료] 일반
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[수수료] 환수
		  ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[수수료] 임차환수		
		  
		  ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[시상] 지사
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1014' THEN 금액 ELSE 0 END), 0) AS C02_1014, --[시상] FP
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1015' THEN 금액 ELSE 0 END), 0) AS C02_1015, --[시상] 지역
		  
   	      ISNULL(SUM(총지급액),0)   AS 총지급액,
		  'JIJUM' AS 단위구분    --JIJUM : 지점단위, TEAM : 팀단위
     FROM #임시
    GROUP BY 점포코드, 보험사코드, LEFT(보험사코드, 3)
   /******************************************************************************************************
                             2. 수수료 기초데이터(점포별) 작업 (끝)
    ******************************************************************************************************/
 

   /******************************************************************************************************
                             3. 수수료 기초데이터(팀별) 작업 (시작)
    ******************************************************************************************************/
   TRUNCATE TABLE #임시;

   --1.총지급액
   INSERT #임시(점포코드, 보험사코드, 총지급액)
   SELECT CD_COMPANY, 
          ISRCORPCD,
   	      ISNULL(SUM(PAYTOTAL), 0) AS PAYTOTAL
     FROM IS_INCOMETOTAL (NOLOCK)   --IS_INCOMETOTAL_팀 (NOLOCK)
    WHERE ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR ISRCORPCD = @보험사코드)
	  AND CD_COMPANY <> '0000000001'
    GROUP BY CD_COMPANY, ISRCORPCD
   HAVING ISNULL(SUM(PAYTOTAL), 0) <> 0
	  
   --2.실적(C01) : 실적(IS_INCOMERESULT : C01)/소득(IS_INCOMEDETAIL : C02,C04) -> 통합테이블(IS_INCOMERESULT_XXX)
   INSERT #임시(점포코드, 보험사코드, 항목구분코드, 레포트총괄코드, 레포트총괄명, 금액)
   SELECT A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명,
   	      ISNULL(SUM(A.CONTACTAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)  --IS_INCOMERESULT_팀 A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR A.ISRCORPCD = @보험사코드)
	  AND A.CD_COMPANY <> '0000000001'
      --AND A.INITEMGBCD = 'C01'
    GROUP BY A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명
   
   /*
   --3.소득(C02), 공제(C04) : 실적(IS_INCOMERESULT : C01)/소득(IS_INCOMEDETAIL : C02,C04) -> 통합테이블(IS_INCOMERESULT_XXX)
   INSERT #임시(점포코드, 보험사코드, 항목구분코드, 레포트총괄코드, 레포트총괄명, 금액)
   SELECT A.CD_COMPANY,A.ISRCORPCD,  A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명,
   	      ISNULL(SUM(A.INCOMEAMT), 0)	AS CONTACTAMT	   
     FROM IS_INCOMERESULT A (NOLOCK)  --S_INCOMERESULT_팀 A (NOLOCK)
          INNER JOIN #기준코드 B (NOLOCK) ON A.ISRCORPCD = B.ISRCORPCD AND A.INITEMGBCD = B.INITEMGBCD AND A.INITEMCD = B.INITEMCD
    WHERE A.ACCYYMM = @업적년월
      AND (@보험사코드 = 'ALL' OR A.ISRCORPCD = @보험사코드)
	  AND A.CD_COMPANY <> '0000000001'
      AND A.INITEMGBCD <> 'C01'
    GROUP BY A.CD_COMPANY, A.ISRCORPCD, A.INITEMGBCD, B.RPT_INITEMCD_TOT, B.항목명
    */

   --4.점포별 금액합(기초 DATA)
   INSERT #RST (
                점포코드, 보험사코드, 장단자동차구분,
                C01_1001, C01_1002, C01_1003, C01_1004, C01_1005, C01_1006, C01_1007,
                C02_1008, C02_1009, C02_1010, C02_1011, C02_1012, C02_1016,
				C02_1013, C02_1014, C02_1015, 총지급액, 단위구분
               )
   SELECT 점포코드, 
          보험사코드,
          LEFT(보험사코드, 3) AS 장단자동차구분,
          ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1001' THEN 금액 ELSE 0 END), 0) AS C01_1001, --[업적] 신계약건수
          ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1002' THEN 금액 ELSE 0 END), 0) AS C01_1002, --[업적] 신계약월P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1003' THEN 금액 ELSE 0 END), 0) AS C01_1003, --[업적] 환수(수정)P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1004' THEN 금액 ELSE 0 END), 0) AS C01_1004, --[업적] 정산P
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1005' THEN 금액 ELSE 0 END), 0) AS C01_1005, --[업적] 유지율
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1006' THEN 금액 ELSE 0 END), 0) AS C01_1006, --[업적] 일반건수
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1007' THEN 금액 ELSE 0 END), 0) AS C01_1007, --[업적] 일반보험료

   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1008' THEN 금액 ELSE 0 END), 0) AS C02_1008, --[수수료] 성과
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1009' THEN 금액 ELSE 0 END), 0) AS C02_1009, --[수수료] 모집+유지
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1010' THEN 금액 ELSE 0 END), 0) AS C02_1010, --[수수료] 기타
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1011' THEN 금액 ELSE 0 END), 0) AS C02_1011, --[수수료] 일반
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1012' THEN 금액 ELSE 0 END), 0) AS C02_1012, --[수수료] 환수
		  ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1016' THEN 금액 ELSE 0 END), 0) AS C02_1016, --[수수료] 임차환수		
		  
		  ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1013' THEN 금액 ELSE 0 END), 0) AS C02_1013, --[시상] 지사
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1014' THEN 금액 ELSE 0 END), 0) AS C02_1014, --[시상] FP
   	      ISNULL(SUM(CASE WHEN 레포트총괄코드 = 'S1015' THEN 금액 ELSE 0 END), 0) AS C02_1015, --[시상] 지역
		  
   	      ISNULL(SUM(총지급액),0)   AS 총지급액,
		  'TEAM' AS 단위구분    --JIJUM : 지점단위, TEAM : 팀단위
     FROM #임시
    GROUP BY 점포코드, 보험사코드, LEFT(보험사코드, 3)
   /******************************************************************************************************
                             3. 수수료 기초데이터(팀별) 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                             4. 공제 기초데이터(점포별) 작업 (시작)
    --사용하지 않는 로직
    ******************************************************************************************************/
--    INSERT #BRDEDUCT(CD_COMPANY, ISRCORPCD, DEDUCT_AMT01, DEDUCT_AMT02, DEDUCT_AMT03, DEDUCT_AMT04, DEDUCT_AMT05, DEDUCT_TAX, SEND_AMOUNT)
--	SELECT	PT.CD_COMPANY
--	,		PT.ISRCORPCD
--			--기본경비
--	,		DEDUCT_AMT01 =	ISNULL(SUM(PO.D_01), 0)
--			--운영경비(비례)
--	,		DEDUCT_AMT02 =	CASE WHEN MAX(BR.점포레벨) = '5'--'4'
--							THEN FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.015)
--							ELSE ISNULL(SUM(PO.D_02), 0)
--							END
--			--지사경비이체
--	,		DEDUCT_AMT03 =	ISNULL(SUM(PO.D_08), 0)
--			--자본적립_위험충당금액
--	,		DEDUCT_AMT04 =	CASE WHEN MAX(BR.점포레벨) = '5'--'4'
--							THEN FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.005)
--							ELSE ISNULL(SUM(PO.D_04), 0)
--							END
--			--기타공제
--	,		DEDUCT_AMT05 =	ISNULL(SUM(PO.D_07), 0)
--			--세금;(3.3%)
--	,		DEDUCT_TAX =	CASE WHEN MAX(BR.점포레벨) = '5'--'4'
--							THEN FLOOR((ISNULL(SUM(PT.PAYTOTAL), 0)
--										- ISNULL(SUM(PO.D_01), 0)
--										- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.015)
--										- ISNULL(SUM(PO.D_08), 0)
--										- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.005)) * 0.033)
--							ELSE ISNULL(SUM(PO.D_03), 0)
--							END
--			--송금액
--	,		SEND_AMOUNT =	CASE WHEN MAX(BR.점포레벨) = '5'--'4'
--							THEN ISNULL(SUM(PT.PAYTOTAL), 0)
--								- FLOOR(ISNULL(SUM(PO.D_01), 0))
--								- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.015)
--								- FLOOR(ISNULL(SUM(PO.D_08), 0))
--								- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.005)
--								- FLOOR((ISNULL(SUM(PT.PAYTOTAL), 0)
--										- ISNULL(SUM(PO.D_01), 0)
--										- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.015)
--										- ISNULL(SUM(PO.D_08), 0)
--										- FLOOR(ISNULL(SUM(PT.PAYTOTAL), 0) * 0.005)) * 0.033)
--								- FLOOR(ISNULL(SUM(PO.D_07), 0))
--							ELSE ISNULL(SUM(PO.D_05), 0)
--							END
--
--	FROM	(
--			SELECT	CD_COMPANY
--			,		ISRCORPCD
--			,		PAYTOTAL = ISNULL(SUM(PAYTOTAL), 0)
--			FROM	IS_INCOMETOTAL WITH(NOLOCK)
--			WHERE	1=1
--			AND		ACCYYMM = @업적년월
--			AND		CD_COMPANY <> '0000000001'
--			GROUP BY CD_COMPANY, ISRCORPCD
--			HAVING ISNULL(SUM(PAYTOTAL), 0) <> 0
--			)	PT
--			LEFT OUTER JOIN	(
--							SELECT	CD_COMPANY
--							,		ISRCORPCD
--							
--							,		D_01 = ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE OPEREXPENSE		END), 0) 
--										 + ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE SYSTEMEXPENSE	END), 0)
--							,		D_02 = ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE CAPITALAMOUNT	END), 0) 
--										 + ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE PROPORAMOUNT	END), 0)
--										 + ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE LOANAMOUNT		END), 0)
--							,		D_03 = ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE TAXAMOUNT		END), 0)
--							,		D_04 = ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE EXPENSEAMOUNT	END), 0) 
--										 + ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE RESERVEAMOUNT	END), 0)
--										 + ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE RESERVEAMOUNT1	END), 0)
--							,		D_05 = ISNULL(SUM(CASE WHEN WIL_PAYMENT < 0 THEN 0 ELSE WAS_PAYMENT		END), 0)
--
--							,		D_07 = ISNULL(SUM(ETC_DEMP1) + SUM(ETC_DEMP2), 0)
--							,		D_08 = ISNULL(SUM(BRANCHEXPENSE),0)
--
--							FROM	IS_PAYINGOUT	WITH(NOLOCK)
--							WHERE	1=1
--							AND		ACCYYMM = @업적년월
--							AND		CD_COMPANY <> '0000000001'
--							GROUP BY CD_COMPANY, ISRCORPCD
--							)				PO	ON	PT.CD_COMPANY = PO.CD_COMPANY AND PT.ISRCORPCD = PO.ISRCORPCD
--            
--			LEFT OUTER JOIN 점포마스터	BR	(NOLOCK) ON	PT.CD_COMPANY = BR.점포코드
--			--LEFT OUTER JOIN IS_ACCCOMPANY	AC	ON	PT.CD_COMPANY = AC.CD_COMPANY
--			--LEFT OUTER JOIN OG_DEPT			BR	ON	AC.CD_DEPT = BR.CD_DEPT
--	WHERE	1=1
--	GROUP BY PT.CD_COMPANY, PT.ISRCORPCD
   /******************************************************************************************************
                             4. 공제 기초데이터(점포별) 작업 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                              6. 지사수수료 총괄 지점단위 저장 (시작)
   --BR_DIVISION_PREMIUM_ACCOUNT
    ******************************************************************************************************/
   --6-1.기존 자료 삭제
   IF (@보험사코드 = 'ALL') 
      BEGIN
           DELETE FROM BR_DIVISION_PREMIUM_ACCOUNT      WHERE ACCYYMM = @업적년월 AND CD_COMPANY <> '0000000001';		   
      END
   ELSE 
      BEGIN
		   --2.지점 데이터 삭제
           DELETE FROM BR_DIVISION_PREMIUM_ACCOUNT 
            WHERE ACCYYMM = @업적년월 
			  AND CD_COMPANY <> '0000000001'
              AND LONGSHORT_GB = LEFT(@보험사코드, 3)	  
              AND (  CASE @보험사코드 WHEN 'CAR' THEN '1' ELSE ISRCORPCD   END
              	   = CASE @보험사코드 WHEN 'CAR' THEN '1' ELSE @보험사코드 END );
      END


	--6-2.지사수수료 내역 등록 (지점단위)
	--*****************************************************************************************//시작
	INSERT INTO BR_DIVISION_PREMIUM_ACCOUNT
	(	ACCYYMM          --업적년월
	,	CD_REGION	     --소속본부코드
	,	CD_DIVISION	     --소속지사코드
	,	CD_BRANCH	     --소속지점코드
	,	CD_COMPANY	     --정산단위소속코드(지점/팀코드)
					     
	,	LONGSHORT_GB     --장기일반_자동차_구분
	,	ISRCORPCD	     --원수사코드
					     
	,	NEWREC_CNT	     --신계약건수
	,	NEWREC_MNP	     --신계약월P
	,	CONVERTP	     --환산_수정P
	,	ACCP_CAR	     --정산P_자동차
	,	LIFE213_GNR	     --생2_13유지율_일반
	,	GNRREC_CNT	     --일반건수
	,   GNRREC_INSURANCE --일반보험료 (추가항목)

	,	S_AMOUNT	     --성과수수료
	,	M_AMOUNT	     --모집수수료
	,	U_AMOUNT	     --유지수수료
	,	E_AMOUNT	     --기타수수료
    ,	GNR_AMOUNT	     --일반수수료
	,	RETURN_AMT	     --수수료환수
	,	LEASERETURN_AMT	 --임차환수
						     
	,	DV_PROMOTION1    --본사_지사_프로모션1
	,	DV_PROMOTION2    --본사_지사_프로모션2
	,	BR_PROMOTION1    --지역_프로모션
	,	FP_PROMOTION1    --FP_프로모션
					     
	,	PREMIUM_TOTAL    --수수료합계
					     
--	,	DEDUCT_AMT01     --기본경비금액
--	,	DEDUCT_AMT02     --운영경비금액
--	,	DEDUCT_AMT03     --지사경비이체금액
--	,	DEDUCT_AMT04     --자본적립_위험충당금액
--	,	DEDUCT_AMT05     --기타공제
--	,   DEDUCT_AMT06     --본사공제_리쿠르팅
--	,	DEDUCT_TAX	     --세금
--	,	SEND_AMOUNT	     --송금액
	,	NO_REGIST	     --등록자ID
	,	DT_REGIST	     --등록일자
	,	NO_MODIFY	     --수정자ID
	,	DT_MODIFY	     --수정일자
	)

   SELECT 
          @업적년월, 
          (CASE WHEN (B.점포코드 = '0000000001' AND B.본부 = '') THEN B.점포코드 ELSE ISNULL(B.본부,'') END) AS CD_REGION,  --소속본부코드
 		  ISNULL(B.지사,'') AS 지사,   --소속지사코드
 		  ISNULL(B.지점,'') AS 지점,   --소속지점코드
 		  A.점포코드,           --정산단위소속코드(점포코드)
 		  A.장단자동차구분,     --장기일반_자동차_구분
		  A.보험사코드,	        
							    
          C01_1001,             --[업적] 신계약건수 
          C01_1002,             --[업적] 신계약월P  
          C01_1003,             --[업적] 환수(수정)P
          C01_1004,             --[업적] 정산P      
          C01_1005,             --[업적] 유지율     
          C01_1006,             --[업적] 일반건수   
          C01_1007,             --[업적] 일반보험료 (추가항목)
							    
          C02_1008,             --[수수료] 성과     
          C02_1009,             --[수수료] 모집+유지
		  0  AS U_AMOUNT,       --유지수수료 (위 칼럼에 유지 포함)

          C02_1010,             --[수수료] 기타     
          C02_1011,             --[수수료] 일반 (추가항목)
          C02_1012,             --[수수료] 환수     
		  C02_1016,             --[수수료] 임차환수 (추가항목)
          
		  C02_1013,             --[시상] 지사 (본사_지사_프로모션1+본사_지사_프로모션2)
		  0  AS DV_PROMOTION2,  --본사_지사_프로모션2 (위 칼럼에 본사_지사_프로모션2 포함)
		  C02_1015,             --[시상] 지역
		  C02_1014,             --[시상] FP  
		 
		  총지급액,             --수수료합계

--	      ISNULL(D.DEDUCT_AMT01, 0) AS DEDUCT_AMT01,    --기본경비금액
--	      ISNULL(D.DEDUCT_AMT02, 0) AS DEDUCT_AMT02,    --운영경비금액
--	      ISNULL(D.DEDUCT_AMT03, 0) AS DEDUCT_AMT03,    --지사경비이체금액
--	      ISNULL(D.DEDUCT_AMT04, 0) AS DEDUCT_AMT04,    --자본적립_위험충당금액
--	      ISNULL(D.DEDUCT_AMT05, 0) AS DEDUCT_AMT05,    --기타공제
--	      0                         AS DEDUCT_AMT06,    --본사공제_리쿠르팅
--	      ISNULL(D.DEDUCT_TAX,  0)  AS DEDUCT_TAX,	    --세금
--	      ISNULL(D.SEND_AMOUNT, 0)  AS SEND_AMOUNT,	    --송금액
					  
	      @사용자,	  --등록자ID
	      GETDATE(),  --등록일자
	      @사용자,	  --수정자ID
	      GETDATE()	  --수정일자
     FROM #RST A
	      --LEFT OUTER JOIN #BRDEDUCT	D	ON	A.점포코드 = D.CD_COMPANY AND A.보험사코드 = D.ISRCORPCD
          INNER JOIN F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.점포코드 = B.점포코드--※회사전체 조직으로 조회
    WHERE A.단위구분 = 'JIJUM'  --JIJUM : 지점단위, TEAM : 팀단위
	--*****************************************************************************************//끝



	--6-3.지사수수료 내역 등록 (팀단위)
	--*****************************************************************************************//시작
	INSERT INTO BR_DIVISION_PREMIUM_ACCOUNT
	(	ACCYYMM          --업적년월
	,	CD_REGION	     --소속본부코드
	,	CD_DIVISION	     --소속지사코드
	,	CD_BRANCH	     --소속지점코드
	,	CD_COMPANY	     --정산단위소속코드(지점/팀코드)
							     
	,	LONGSHORT_GB     --장기일반_자동차_구분
	,	ISRCORPCD	     --원수사코드
					     
	,	NEWREC_CNT	     --신계약건수
	,	NEWREC_MNP	     --신계약월P
	,	CONVERTP	     --환산_수정P
	,	ACCP_CAR	     --정산P_자동차
	,	LIFE213_GNR	     --생2_13유지율_일반
	,	GNRREC_CNT	     --일반건수
	,   GNRREC_INSURANCE --일반보험료 (추가항목)

	,	S_AMOUNT	     --성과수수료
	,	M_AMOUNT	     --모집수수료
	,	U_AMOUNT	     --유지수수료
	,	E_AMOUNT	     --기타수수료
    ,	GNR_AMOUNT	     --일반수수료
	,	RETURN_AMT	     --수수료환수
	,	LEASERETURN_AMT	 --임차환수
						     
	,	DV_PROMOTION1    --본사_지사_프로모션1
	,	DV_PROMOTION2    --본사_지사_프로모션2
	,	BR_PROMOTION1    --지역_프로모션
	,	FP_PROMOTION1    --FP_프로모션
					     
	,	PREMIUM_TOTAL    --수수료합계

	,	NO_REGIST	     --등록자ID
	,	DT_REGIST	     --등록일자
	,	NO_MODIFY	     --수정자ID
	,	DT_MODIFY	     --수정일자
	)

   SELECT 
          @업적년월, 
          (CASE WHEN (B.점포코드 = '0000000001' AND B.본부 = '') THEN B.점포코드 ELSE ISNULL(B.본부,'') END) AS CD_REGION,  --소속본부코드
 		  ISNULL(B.지사,'') AS 지사,   --소속지사코드
 		  ISNULL(B.지점,'') AS 지점,   --소속지점코드		  
 		  A.점포코드,           --정산단위소속코드(팀코드)

 		  A.장단자동차구분,     --장기일반_자동차_구분
		  A.보험사코드,	        
							    
          C01_1001,             --[업적] 신계약건수 
          C01_1002,             --[업적] 신계약월P  
          C01_1003,             --[업적] 환수(수정)P
          C01_1004,             --[업적] 정산P      
          C01_1005,             --[업적] 유지율     
          C01_1006,             --[업적] 일반건수   
          C01_1007,             --[업적] 일반보험료 (추가항목)
							    
          C02_1008,             --[수수료] 성과     
          C02_1009,             --[수수료] 모집+유지
		  0  AS U_AMOUNT,       --유지수수료 (위 칼럼에 유지 포함)

          C02_1010,             --[수수료] 기타     
          C02_1011,             --[수수료] 일반 (추가항목)
          C02_1012,             --[수수료] 환수     
		  C02_1016,             --[수수료] 임차환수 (추가항목)
          
		  C02_1013,             --[시상] 지사 (본사_지사_프로모션1+본사_지사_프로모션2)
		  0  AS DV_PROMOTION2,  --본사_지사_프로모션2 (위 칼럼에 본사_지사_프로모션2 포함)
		  C02_1015,             --[시상] 지역
		  C02_1014,             --[시상] FP  
		 
		  총지급액,             --수수료합계
	      @사용자,	  --등록자ID
	      GETDATE(),  --등록일자
	      @사용자,	  --수정자ID
	      GETDATE()	  --수정일자
     FROM #RST A
	      --LEFT OUTER JOIN #BRDEDUCT	D	ON	A.점포코드 = D.CD_COMPANY AND A.보험사코드 = D.ISRCORPCD
          INNER JOIN F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.점포코드 = B.점포코드--※회사전체 조직으로 조회
    WHERE A.단위구분 = 'TEAM'  --JIJUM : 지점단위, TEAM : 팀단위
	--*****************************************************************************************//끝
   /******************************************************************************************************
                              6. 지사수수료 총괄 지점단위 저장 (끝)
    ******************************************************************************************************/


   /******************************************************************************************************
                              7. 지사수수료 내역 총괄 중 지사단위별 공제내역 저장 (시작)
   --BR_DIVISION_DEDUCT_ACCOUNT
    ******************************************************************************************************/
	--7-1.임시 공제 테이블 삭제
	TRUNCATE TABLE #BRDEDUCT;

	--7-2.자료 저장
	INSERT #BRDEDUCT(CD_COMPANY, ISRCORPCD, DEDUCT_AMT01, DEDUCT_AMT02, DEDUCT_AMT03, DEDUCT_AMT04, DEDUCT_AMT05, DEDUCT_TAX, SEND_AMOUNT)
	SELECT	PO.CD_COMPANY,	
	        PO.ISRCORPCD,
			--기본경비
			DEDUCT_AMT01	= ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.OPEREXPENSE	END), 0) 
							+ ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.SYSTEMEXPENSE	END), 0),

			--운영경비(비례)
			DEDUCT_AMT02	= ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.CAPITALAMOUNT	END), 0) 
							+ ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.PROPORAMOUNT	END), 0)
							+ ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.LOANAMOUNT		END), 0),

			--지사경비이체
			DEDUCT_AMT03	= ISNULL(SUM(PO.BRANCHEXPENSE),0),
			--자본적립_위험충당금액
	    	DEDUCT_AMT04	= ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.EXPENSEAMOUNT	END), 0) 
	    				    + ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.RESERVEAMOUNT	END), 0)
	    				    + ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.RESERVEAMOUNT1	END), 0),

	        --기타공제
	        DEDUCT_AMT05	= ISNULL(SUM(PO.ETC_DEMP1) + SUM(PO.ETC_DEMP2), 0),
	        
			--세금;(3.3%)
	        DEDUCT_TAX		= ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.TAXAMOUNT		END), 0),
	        
			--송금액
	        SEND_AMOUNT		= ISNULL(SUM(CASE WHEN PO.WIL_PAYMENT < 0 THEN 0 ELSE PO.WAS_PAYMENT	END), 0)
	FROM	IS_PAYINGOUT					PO	WITH(NOLOCK)
	WHERE	PO.ACCYYMM = @업적년월	
	AND     (@보험사코드 = 'ALL' OR PO.ISRCORPCD = @보험사코드)
	AND     PO.CD_COMPANY <> '0000000001'
	GROUP BY PO.CD_COMPANY,	PO.ISRCORPCD

	
   --7-3.기존 자료 삭제
   -------------------------------------------------------------------------------//START
   IF (@보험사코드 = 'ALL') 
      BEGIN
           DELETE FROM BR_DIVISION_DEDUCT_ACCOUNT WHERE ACCYYMM = @업적년월 AND CD_COMPANY <> '0000000001';
      END
   ELSE 
      BEGIN
           DELETE FROM BR_DIVISION_DEDUCT_ACCOUNT 
            WHERE ACCYYMM   = @업적년월
			  AND CD_COMPANY <> '0000000001'
              AND ISRCORPCD = @보험사코드;
      END
   -------------------------------------------------------------------------------//END

	--지사수수료 공제 내역 등록
	INSERT INTO BR_DIVISION_DEDUCT_ACCOUNT
	(	ACCYYMM
	,	CD_DIVISION
	,	CD_COMPANY
	,	LONGSHORT_GB
	,	ISRCORPCD
	
	,	DEDUCT_AMT01
	,	DEDUCT_AMT02
	,	DEDUCT_AMT03
	,	DEDUCT_AMT04
	,	DEDUCT_AMT05
	,	DEDUCT_TAX
	,	SEND_AMOUNT
	
	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	@업적년월,
	        B.지사,               --소속지사코드
	        A.CD_COMPANY,         --정산단위소속코드(점포코드)
	        LEFT(A.ISRCORPCD, 3) AS 장단자동차구분,
	        A.ISRCORPCD,

	        ISNULL(A.DEDUCT_AMT01, 0),
	        ISNULL(A.DEDUCT_AMT02, 0),
	        ISNULL(A.DEDUCT_AMT03, 0),
	        ISNULL(A.DEDUCT_AMT04, 0),
	        ISNULL(A.DEDUCT_AMT05, 0),
	        ISNULL(A.DEDUCT_TAX,   0),
	        ISNULL(A.SEND_AMOUNT,  0),
	
	        @사용자,
	        GETDATE(),
	        @사용자,
	        GETDATE()
	FROM	#BRDEDUCT A
	        LEFT OUTER JOIN F_ORG_TopDown_과거시점조직연동('0000000001',@업적년월) B ON A.CD_COMPANY = B.점포코드  --※회사전체 조직으로 조회  
   /******************************************************************************************************
                              7. 지사수수료 내역 총괄 중 지사단위별 공제내역 저장 (끝)
    ******************************************************************************************************/
END




