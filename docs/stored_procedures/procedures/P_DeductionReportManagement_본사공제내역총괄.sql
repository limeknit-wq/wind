-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.11
-- Description:	본사 공제내역 총괄

-- EXEC P_DeductionReportManagement_본사공제내역총괄 'ISR101','2015','201510','201510','9'
-- =============================================
CREATE PROCEDURE [dbo].[P_DeductionReportManagement_본사공제내역총괄]
 @ISRCORPCD             AS  NVARCHAR(10)
,@ACCYYYY               AS  NVARCHAR(4)
,@ACCYYMM_S             AS  NVARCHAR(6)
,@ACCYYMM_E             AS  NVARCHAR(6)
,@TABINDEX              AS  NVARCHAR(2)
AS

DECLARE @MON_01     AS  NVARCHAR(6)
,       @MON_02     AS  NVARCHAR(6)
,       @MON_03     AS  NVARCHAR(6)
,       @MON_04     AS  NVARCHAR(6)
,       @MON_05     AS  NVARCHAR(6)
,       @MON_06     AS  NVARCHAR(6)
,       @MON_07     AS  NVARCHAR(6)
,       @MON_08     AS  NVARCHAR(6)
,       @MON_09     AS  NVARCHAR(6)
,       @MON_10     AS  NVARCHAR(6)
,       @MON_11     AS  NVARCHAR(6)
,       @MON_12     AS  NVARCHAR(6)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

SET @MON_01 = CAST(@ACCYYYY - 1 AS CHAR(4)) + '12';
SET @MON_02 = @ACCYYYY + '01';
SET @MON_03 = @ACCYYYY + '02';
SET @MON_04 = @ACCYYYY + '03';
SET @MON_05 = @ACCYYYY + '04';
SET @MON_06 = @ACCYYYY + '05';
SET @MON_07 = @ACCYYYY + '06';
SET @MON_08 = @ACCYYYY + '07';
SET @MON_09 = @ACCYYYY + '08';
SET @MON_10 = @ACCYYYY + '09';
SET @MON_11 = @ACCYYYY + '10';
SET @MON_12 = @ACCYYYY + '11';

	IF @TABINDEX = '0'
    BEGIN
        --수수료입금내역
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       GR_COMPANY  =   MAX(AC.지사등급) --AC.GR_COMPANY 
        ,       GB_COMPANY  =   MAX(S1.NM_CODE)
        ,       AC.협회등록지점장명	AS NM_CHIEF   -- =   MAX(AC.NM_CHIEF) + '(' + MAX(AC.SOCENT_CHIEF) + ')' --대표자, 협회등록지점장
        ,       SALES_YYMM  =   MAX(AC.ov개시년월)
        ,       SALES_MON   =   CASE WHEN ISDATE(MAX(AC.설립승인일)) = 1
                                THEN DATEDIFF(MONTH , CONVERT(DATETIME, SUBSTRING(MAX(AC.ov개시년월), 1, 4) + '-' + SUBSTRING(MAX(AC.ov개시년월), 5, 2) + '-01', 120)
                                                    , CONVERT(DATETIME, SUBSTRING(@ACCYYMM_E, 1, 4) + '-' + SUBSTRING(@ACCYYMM_E, 5, 2) + '-01', 120)
                                                    ) + 1
                                ELSE 0
                                END

        ,       RT_F01      = ISNULL(SUM(PO.WIL_PAYMENT), 0)    --총수수료

        ,       RT_F17      = ISNULL(SUM(PO.DIVIDEAMOUNT), 0)   --분할차감및지급액
        ,       RT_F02      = ISNULL(SUM(PO.RETURNAMOUNT), 0)   --환수수수료

        ,       RT_F03      = ISNULL(SUM(PO.OPEREXPENSE), 0)    --기본경비
        ,       RT_F04      = ISNULL(SUM(PO.CAPITALAMOUNT), 0)  --비례경비
        ,       RT_F16      = ISNULL(SUM(PO.EVAL_DOWNAMOUNT), 0)--점포평가공제금액

        ,       RT_F05      = ISNULL(SUM(PO.RESERVEAMOUNT), 0)  --위험충당금
        ,       RT_F06      = ISNULL(SUM(PO.PROPORAMOUNT), 0)   --비례경비II
        ,       RT_F07      = ISNULL(SUM(PO.RECRUITAMOUNT), 0)  --리쿠르팅
        ,       RT_F08      = ISNULL(SUM(PO.RESERVEAMOUNT1), 0) --위험충당금II
        ,       RT_F09      = ISNULL(SUM(PO.BRANCHEXPENSE), 0)  --지사경비이체
        ,       RT_F10      = ISNULL(SUM(PO.ETC_DEMP1), 0)      --기타공제1
        ,       RT_F11      = ISNULL(SUM(PO.TAXAMOUNT), 0)      --원천징수
        ,       RT_F12      = ISNULL(SUM(PO.ETC_DEMP2), 0)      --기타공제2

        ,       RT_F13      = ISNULL(SUM(PO.INTRODUCTION), 0)   --도입
        ,       RT_F14      = ISNULL(SUM(PO.DISCHARGE), 0)      --배출

        --,     ISNULL(SUM(PO.WIL_PAYMENT), 0)
        --  -   ISNULL(SUM(PO.OPEREXPENSE), 0)
        --  -   ISNULL(SUM(PO.CAPITALAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RESERVEAMOUNT), 0)
        --  -   ISNULL(SUM(PO.PROPORAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RECRUITAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RESERVEAMOUNT1), 0)
        --  -   ISNULL(SUM(PO.BRANCHEXPENSE), 0)
        --  -   ISNULL(SUM(PO.ETC_DEMP1), 0)
        --  -   ISNULL(SUM(PO.TAXAMOUNT), 0)
        --  -   ISNULL(SUM(PO.ETC_DEMP2), 0)
        --  +   ISNULL(SUM(PO.INTRODUCTION), 0)
        --  +   ISNULL(SUM(PO.DISCHARGE), 0)            AS RT_F15
        ,       RT_F15      = ISNULL(SUM(PO.WAS_PAYMENT), 0)    --실지급액

        FROM    IS_PAYINGOUT                    PO
				LEFT OUTER JOIN	점포마스터V		AC ON	PO.CD_COMPANY = AC.점포코드
               -- LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PO.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT         --지점
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT     --지사
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT     --지역

                LEFT OUTER JOIN SY_HRCODE       S1  ON  S1.CL_CODE = 'IS21' AND AC.점포구분 = S1.CD_CODE
				 

        WHERE   PO.ACCYYMM BETWEEN @ACCYYMM_S AND @ACCYYMM_E
        AND     PO.CD_COMPANY <> '0000000001'
        AND     AC.점포코드 <> '0000000001'
       -- AND      isnull(AC.화면표시여부,'') = 'T' --   BR.YN_VIEW = 'T'

        AND     (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE PO.ISRCORPCD END)
            =   (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)

        GROUP BY AC.본부명, AC.지사명, AC.지점명,AC.협회등록지점장명, AC.순서3
        ORDER BY AC.순서3
        ;
    END
	
	IF @TABINDEX = '1'
    BEGIN
        --수수료입금내역(년간)
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       GR_COMPANY  =   MAX(AC.지사등급)
        ,       GB_COMPANY  =   MAX(S1.NM_CODE)
        ,       AC.협회등록지점장명		AS	NM_CHIEF    --=   MAX(AC.NM_CHIEF) + '(' + MAX(AC.SOCENT_CHIEF) + ')'
        ,       SALES_YYMM  =   MAX(AC.ov개시년월)
        ,       SALES_MON   =   CASE WHEN ISDATE(MAX(AC.설립승인일)) = 1
                                THEN DATEDIFF(MONTH , CONVERT(DATETIME, SUBSTRING(MAX(AC.ov개시년월), 1, 4) + '-' + SUBSTRING(MAX(AC.ov개시년월), 5, 2) + '-01', 120)
                                                    , CONVERT(DATETIME, SUBSTRING(@ACCYYMM_E, 1, 4) + '-' + SUBSTRING(@ACCYYMM_E, 5, 2) + '-01', 120)
                                                    ) + 1
                                ELSE 0
                                END

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM11

                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CD_COMPANY <> '0000000001'
                AND     (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END)
                    =   (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
               LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
               -- LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PO.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT         --지점
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT     --지사
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT     --지역

                LEFT OUTER JOIN SY_HRCODE       S1  ON  S1.CL_CODE = 'IS21' AND AC.점포구분 = S1.CD_CODE

        WHERE    AC.점포코드 <> '0000000001'
		 AND      isnull(AC.화면표시여부,'') = 'T'
        GROUP BY AC.본부명, AC.지사명, AC.지점명,AC.협회등록지점장명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '2'
    BEGIN
        --원수사별공제현황
        SELECT  ISRCORPNM   = CASE WHEN PO.ISRCORPCD = 'CAR' THEN '자동차' ELSE S1.NM_CODE END

        ,       RT_F01      = ISNULL(SUM(PO.WIL_PAYMENT), 0)    --총수수료
        ,       RT_F02      = ISNULL(SUM(PO.RETURNAMOUNT), 0)   --환수수수료

        ,       RT_F03      = ISNULL(SUM(PO.OPEREXPENSE), 0)    --기본경비
        ,       RT_F04      = ISNULL(SUM(PO.CAPITALAMOUNT), 0)  --비례경비
        ,       RT_F16      = ISNULL(SUM(PO.EVAL_DOWNAMOUNT), 0)--점포평가공제금액

        ,       RT_F05      = ISNULL(SUM(PO.RESERVEAMOUNT), 0)  --위험충당금
        ,       RT_F06      = ISNULL(SUM(PO.PROPORAMOUNT), 0)   --비례경비II
        ,       RT_F07      = ISNULL(SUM(PO.RECRUITAMOUNT), 0)  --리쿠르팅
        ,       RT_F08      = ISNULL(SUM(PO.RESERVEAMOUNT1), 0) --위험충당금II
        ,       RT_F09      = ISNULL(SUM(PO.BRANCHEXPENSE), 0)  --지사경비이체
        ,       RT_F10      = ISNULL(SUM(PO.ETC_DEMP1), 0)      --기타공제1
        ,       RT_F11      = ISNULL(SUM(PO.TAXAMOUNT), 0)      --원천징수
        ,       RT_F12      = ISNULL(SUM(PO.ETC_DEMP2), 0)      --기타공제2

        ,       RT_F13      = ISNULL(SUM(PO.INTRODUCTION), 0)   --도입
        ,       RT_F14      = ISNULL(SUM(PO.DISCHARGE), 0)      --배출

        --,     ISNULL(SUM(PO.WIL_PAYMENT), 0)
        --  -   ISNULL(SUM(PO.OPEREXPENSE), 0)
        --  -   ISNULL(SUM(PO.CAPITALAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RESERVEAMOUNT), 0)
        --  -   ISNULL(SUM(PO.PROPORAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RECRUITAMOUNT), 0)
        --  -   ISNULL(SUM(PO.RESERVEAMOUNT1), 0)
        --  -   ISNULL(SUM(PO.BRANCHEXPENSE), 0)
        --  -   ISNULL(SUM(PO.ETC_DEMP1), 0)
        --  -   ISNULL(SUM(PO.TAXAMOUNT), 0)
        --  -   ISNULL(SUM(PO.ETC_DEMP2), 0)
        --  +   ISNULL(SUM(PO.INTRODUCTION), 0)
        --  +   ISNULL(SUM(PO.DISCHARGE), 0)            AS RT_F15
        ,       RT_F15      = ISNULL(SUM(PO.WAS_PAYMENT), 0)    --실지급액

        FROM    IS_PAYINGOUT                    PO
                LEFT OUTER JOIN	점포마스터V		AC ON	PO.CD_COMPANY = AC.점포코드
               -- LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PO.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT         --지점
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT     --지사
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT     --지역

                LEFT OUTER JOIN SY_HRCODE       S1  ON  S1.CL_CODE = 'IS01' AND PO.ISRCORPCD = S1.CD_CODE

        WHERE   PO.ACCYYMM BETWEEN @ACCYYMM_S AND @ACCYYMM_E
       AND     PO.CD_COMPANY <> '0000000001'
        AND     AC.점포코드 <> '0000000001'
		AND      isnull(AC.화면표시여부,'') = 'T'
        --AND       BR.YN_VIEW = 'T'

        --AND       (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE PO.ISRCORPCD END)
        --  =   (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)

        GROUP BY PO.ISRCORPCD, S1.NM_CODE, S1.NO_SORT
        ORDER BY S1.NO_SORT
        ;
    END

	IF @TABINDEX = '3'
    BEGIN
        --기본경비
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(OPEREXPENSE), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CD_COMPANY <> '0000000001'

                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
				LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '4'
    BEGIN
        --비례경비(I)
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(CAPITALAMOUNT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CD_COMPANY <> '0000000001'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '5'
    BEGIN
        --비례경비+비례경비(I)
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_01 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM12
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_02 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM01
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_03 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM02
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_04 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM03
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_05 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM04
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_06 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM05
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_07 THEN
                                                                        CASE
                                                                        WHEN ISRCORPCD = 'ISR101' THEN
                                                                                                        CASE
                                                                                                        WHEN PAYCHASU NOT IN (1,5) THEN CAPITALAMOUNT + RESERVEAMOUNT
                                                                                                        ELSE 0
                                                                                                        END
                                                                        ELSE CAPITALAMOUNT + RESERVEAMOUNT
                                                                        END
                                                                ELSE 0 END), 0) YYMM06
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_08 THEN CAPITALAMOUNT + RESERVEAMOUNT ELSE 0 END), 0) YYMM07
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_09 THEN
                                                                        CASE
                                                                        WHEN ISRCORPCD = 'ISR101' THEN
                                                                                                        CASE
                                                                                                        WHEN PAYCHASU NOT IN (1,7) THEN CAPITALAMOUNT + RESERVEAMOUNT
                                                                                                        ELSE 0
                                                                                                        END
                                                                        ELSE CAPITALAMOUNT + RESERVEAMOUNT
                                                                        END
                                                                ELSE 0 END), 0) YYMM08
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_10 THEN
                                                                        CASE
                                                                        WHEN ISRCORPCD = 'ISR101' THEN
                                                                                                        CASE
                                                                                                        WHEN PAYCHASU NOT IN (1,8) THEN CAPITALAMOUNT + RESERVEAMOUNT
                                                                                                        ELSE 0
                                                                                                        END
                                                                        ELSE CAPITALAMOUNT + RESERVEAMOUNT
                                                                        END
                                                                ELSE 0 END), 0) YYMM09
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_11 THEN
                                                                        CASE
                                                                        WHEN ISRCORPCD = 'ISR101' THEN
                                                                                                        CASE
                                                                                                        WHEN PAYCHASU NOT IN (1,5) THEN CAPITALAMOUNT + RESERVEAMOUNT
                                                                                                        ELSE 0
                                                                                                        END
                                                                        ELSE CAPITALAMOUNT + RESERVEAMOUNT
                                                                        END
                                                                ELSE 0 END), 0) YYMM10
                ,       ISNULL(SUM(CASE WHEN ACCYYMM = @MON_12 THEN
                                                                        CASE
                                                                        WHEN ISRCORPCD = 'ISR101' THEN
                                                                                                        CASE
                                                                                                        WHEN PAYCHASU NOT IN (1,2) THEN CAPITALAMOUNT + RESERVEAMOUNT
                                                                                                        ELSE 0
                                                                                                        END
                                                                        ELSE CAPITALAMOUNT + RESERVEAMOUNT
                                                                        END
                                                                ELSE 0 END), 0) YYMM11
                FROM    IS_PAYINGOUT
                WHERE   1=1
                AND     CD_COMPANY <> '0000000001'
                AND     ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     PAYCHASU > 1
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '6'
    BEGIN
        --지사시상
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END
                    =   CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END
                AND     CD_COMPANY <> '0000000001'
                AND     CD_PAYTYPE = 'B'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '7'
    BEGIN
        --FP시상
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END
                    =   CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END
                AND     CD_COMPANY <> '0000000001'
                AND     CD_PAYTYPE = 'C'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '8'
    BEGIN
        --지역시상
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END
                    =   CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END
                AND     CD_COMPANY <> '0000000001'
                AND     CD_PAYTYPE = 'D'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '9'
    BEGIN
        --본사시책
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(WIL_PAYMENT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END
                    =   CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END
                AND     CD_COMPANY <> '0000000001'
                AND     CD_PAYTYPE = 'E'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
                --LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
                --LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
                --LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT

        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

    IF @TABINDEX = '10'
    BEGIN
        --리쿠리팅
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
        ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_AMT   = ISNULL(SUM(PA.YYMM12), 0) + ISNULL(SUM(PA.YYMM01), 0) + ISNULL(SUM(PA.YYMM02), 0)
                            + ISNULL(SUM(PA.YYMM03), 0) + ISNULL(SUM(PA.YYMM04), 0) + ISNULL(SUM(PA.YYMM05), 0)
                            + ISNULL(SUM(PA.YYMM06), 0) + ISNULL(SUM(PA.YYMM07), 0) + ISNULL(SUM(PA.YYMM08), 0)
                            + ISNULL(SUM(PA.YYMM09), 0) + ISNULL(SUM(PA.YYMM10), 0) + ISNULL(SUM(PA.YYMM11), 0)

        ,       MON01_AMT   = ISNULL(SUM(PA.YYMM12), 0)
        ,       MON02_AMT   = ISNULL(SUM(PA.YYMM01), 0)
        ,       MON03_AMT   = ISNULL(SUM(PA.YYMM02), 0)
        ,       MON04_AMT   = ISNULL(SUM(PA.YYMM03), 0)
        ,       MON05_AMT   = ISNULL(SUM(PA.YYMM04), 0)
        ,       MON06_AMT   = ISNULL(SUM(PA.YYMM05), 0)
        ,       MON07_AMT   = ISNULL(SUM(PA.YYMM06), 0)
        ,       MON08_AMT   = ISNULL(SUM(PA.YYMM07), 0)
        ,       MON09_AMT   = ISNULL(SUM(PA.YYMM08), 0)
        ,       MON10_AMT   = ISNULL(SUM(PA.YYMM09), 0)
        ,       MON11_AMT   = ISNULL(SUM(PA.YYMM10), 0)
        ,       MON12_AMT   = ISNULL(SUM(PA.YYMM11), 0)
        FROM    (
                SELECT  ACCYYMM
                ,       CD_COMPANY
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM12
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM01
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM02
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM03
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM04
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM05
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM06
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM07
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM08
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM09
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM10
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(RECRUITAMOUNT), 0) ELSE 0 END YYMM11
                FROM    IS_PAYINGOUT
                WHERE   ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END
                    =   CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END
                AND     CD_COMPANY <> '0000000001'
                GROUP BY ACCYYMM, CD_COMPANY
                )                               PA
				LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_COMPANY = AC.점포코드
             -- LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
             -- LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
             -- LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
             -- LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT
        GROUP BY AC.본부명, AC.지사명, AC.지점명, AC.순서3
        ORDER BY AC.순서3
        ;
    END

	IF @TABINDEX = '11'
    BEGIN
        SELECT  AC.본부명--NM_REGION   = RG.NM_DEPT
        ,       AC.지사명--NM_DIVISION = DV.NM_DEPT
      --  ,       AC.지점명--NM_BRANCH   = BR.NM_DEPT

        ,       MON00_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM12), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM01), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM02), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION1_YYMM03), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM04), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM05), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION1_YYMM06), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM07), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM08), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION1_YYMM09), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM10), 0) + ISNULL(SUM(PA.DV_PROMOTION1_YYMM11), 0)

        ,       MON00_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM12), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM01), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM02), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION2_YYMM03), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM04), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM05), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION2_YYMM06), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM07), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM08), 0)
                                    + ISNULL(SUM(PA.DV_PROMOTION2_YYMM09), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM10), 0) + ISNULL(SUM(PA.DV_PROMOTION2_YYMM11), 0)

        ,       MON00_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM12), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM01), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM02), 0)
                                    + ISNULL(SUM(PA.BR_PROMOTION1_YYMM03), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM04), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM05), 0)
                                    + ISNULL(SUM(PA.BR_PROMOTION1_YYMM06), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM07), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM08), 0)
                                    + ISNULL(SUM(PA.BR_PROMOTION1_YYMM09), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM10), 0) + ISNULL(SUM(PA.BR_PROMOTION1_YYMM11), 0)

        ,       MON00_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM12), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM01), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM02), 0)
                                    + ISNULL(SUM(PA.FP_PROMOTION1_YYMM03), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM04), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM05), 0)
                                    + ISNULL(SUM(PA.FP_PROMOTION1_YYMM06), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM07), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM08), 0)
                                    + ISNULL(SUM(PA.FP_PROMOTION1_YYMM09), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM10), 0) + ISNULL(SUM(PA.FP_PROMOTION1_YYMM11), 0)

        ,       MON00_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM12), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM01), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM02), 0)
                                    + ISNULL(SUM(PA.PROMO_TOT_YYMM03), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM04), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM05), 0)
                                    + ISNULL(SUM(PA.PROMO_TOT_YYMM06), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM07), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM08), 0)
                                    + ISNULL(SUM(PA.PROMO_TOT_YYMM09), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM10), 0) + ISNULL(SUM(PA.PROMO_TOT_YYMM11), 0)

--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       NEWREC_MNP_TOT      = ISNULL(SUM(PA.NEWREC_MNP_YYMM12), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM01), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM02), 0)
                                    + ISNULL(SUM(PA.NEWREC_MNP_YYMM03), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM04), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM05), 0)
                                    + ISNULL(SUM(PA.NEWREC_MNP_YYMM06), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM07), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM08), 0)
                                    + ISNULL(SUM(PA.NEWREC_MNP_YYMM09), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM10), 0) + ISNULL(SUM(PA.NEWREC_MNP_YYMM11), 0)

        ,       MON01_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM12), 0)
        ,       MON01_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM12), 0)
        ,       MON01_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM12), 0)
        ,       MON01_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM12), 0)
        ,       MON01_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM12), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON01_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM12), 0)

        ,       MON02_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM01), 0)
        ,       MON02_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM01), 0)
        ,       MON02_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM01), 0)
        ,       MON02_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM01), 0)
        ,       MON02_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM01), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON02_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM01), 0)


        ,       MON03_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM02), 0)
        ,       MON03_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM02), 0)
        ,       MON03_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM02), 0)
        ,       MON03_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM02), 0)
        ,       MON03_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM02), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON03_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM02), 0)


        ,       MON04_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM03), 0)
        ,       MON04_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM03), 0)
        ,       MON04_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM03), 0)
        ,       MON04_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM03), 0)
        ,       MON04_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM03), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON04_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM03), 0)

        ,       MON05_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM04), 0)
        ,       MON05_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM04), 0)
        ,       MON05_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM04), 0)
        ,       MON05_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM04), 0)
        ,       MON05_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM04), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON05_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM04), 0)

        ,       MON06_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM05), 0)
        ,       MON06_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM05), 0)
        ,       MON06_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM05), 0)
        ,       MON06_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM05), 0)
        ,       MON06_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM05), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON06_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM05), 0)

        ,       MON07_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM06), 0)
        ,       MON07_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM06), 0)
        ,       MON07_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM06), 0)
        ,       MON07_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM06), 0)
        ,       MON07_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM06), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON07_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM06), 0)

        ,       MON08_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM07), 0)
        ,       MON08_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM07), 0)
        ,       MON08_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM07), 0)
        ,       MON08_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM07), 0)
        ,       MON08_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM07), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON08_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM07), 0)

        ,       MON09_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM08), 0)
        ,       MON09_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM08), 0)
        ,       MON09_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM08), 0)
        ,       MON09_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM08), 0)
        ,       MON09_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM08), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON09_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM08), 0)

        ,       MON10_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM09), 0)
        ,       MON10_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM09), 0)
        ,       MON10_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM09), 0)
        ,       MON10_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM09), 0)
        ,       MON10_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM09), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON10_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM09), 0)

        ,       MON11_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM10), 0)
        ,       MON11_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM10), 0)
        ,       MON11_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM10), 0)
        ,       MON11_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM10), 0)
        ,       MON11_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM10), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON11_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM10), 0)

        ,       MON12_DV_PROMOTION1 = ISNULL(SUM(PA.DV_PROMOTION1_YYMM11), 0)
        ,       MON12_DV_PROMOTION2 = ISNULL(SUM(PA.DV_PROMOTION2_YYMM11), 0)
        ,       MON12_BR_PROMOTION1 = ISNULL(SUM(PA.BR_PROMOTION1_YYMM11), 0)
        ,       MON12_FP_PROMOTION1 = ISNULL(SUM(PA.FP_PROMOTION1_YYMM11), 0)
        ,       MON12_PROMO_TOT     = ISNULL(SUM(PA.PROMO_TOT_YYMM11), 0)
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
        ,       MON12_NEWREC_MNP_TOT= ISNULL(SUM(PA.NEWREC_MNP_YYMM11), 0)

        FROM    (
                SELECT  ACCYYMM
                ,       CD_REGION
                ,       CD_DIVISION

                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM12 --시상1
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM12 --시상2
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM12 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM12 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM12
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_01 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM12    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM01 --시상1
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM01 --시상2
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM01 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM01 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM01
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_02 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM01    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM02 --시상1
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM02 --시상2
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM02 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM02 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM02
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_03 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM02    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM03 --시상1
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM03 --시상2
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM03 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM03 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM03
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_04 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM03    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM04 --시상1
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM04 --시상2
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM04 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM04 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM04
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_05 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM04    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM05 --시상1
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM05 --시상2
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM05 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM05 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM05
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_06 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM05    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM06 --시상1
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM06 --시상2
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM06 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM06 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM06
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_07 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM06    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM07 --시상1
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM07 --시상2
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM07 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM07 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM07
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_08 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM07    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM08 --시상1
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM08 --시상2
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM08 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM08 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM08
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_09 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM08    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM09 --시상1
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM09 --시상2
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM09 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM09 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM09
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_10 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM09    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM10 --시상1
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM10 --시상2
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM10 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM10 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM10
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_11 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM10    --신계약월P

                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(DV_PROMOTION1), 0) ELSE 0 END   AS DV_PROMOTION1_YYMM11 --시상1
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(DV_PROMOTION2), 0) ELSE 0 END   AS DV_PROMOTION2_YYMM11 --시상2
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(BR_PROMOTION1), 0) ELSE 0 END   AS BR_PROMOTION1_YYMM11 --지역시상
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(FP_PROMOTION1), 0) ELSE 0 END   AS FP_PROMOTION1_YYMM11 --FP시상
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(DV_PROMOTION1
                                                                     + DV_PROMOTION2
                                                                     + BR_PROMOTION1
                                                                     + FP_PROMOTION1), 0) ELSE 0 END    AS PROMO_TOT_YYMM11
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가 - 김진숙K
--
                ,       CASE WHEN ACCYYMM = @MON_12 THEN ISNULL(SUM(NEWREC_MNP   ), 0) ELSE 0 END   AS NEWREC_MNP_YYMM11    --신계약월P

                FROM    BR_DIVISION_PREMIUM_ACCOUNT
                WHERE   1=1
                --AND       CD_COMPANY <> 'AAAA'
                AND     ACCYYMM BETWEEN @MON_01 AND @MON_12
                AND     LEFT(ISRCORPCD, 3) = 'ISR'
--
--              2016.01.11  프로모션 탭에 신계약월P 합계 컬럼 추가, 원수사 조건 추가 - 김진숙K
--
                AND     (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE ISRCORPCD END)
                    =   (CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)
                GROUP BY ACCYYMM, CD_REGION, CD_DIVISION
                )                               PA
                LEFT OUTER JOIN	점포마스터V		AC ON	PA.CD_DIVISION = AC.점포코드
             -- LEFT OUTER JOIN IS_ACCCOMPANY   AC  ON  PA.CD_COMPANY = AC.CD_COMPANY
             -- LEFT OUTER JOIN OG_DEPT         BR  ON  AC.CD_DEPT = BR.CD_DEPT
             -- LEFT OUTER JOIN OG_DEPT         DV  ON  BR.CD_DIVISION = DV.CD_DEPT
             -- LEFT OUTER JOIN OG_DEPT         RG  ON  DV.CD_DIVISION = RG.CD_DEPT
		WHERE   1=1
        GROUP BY AC.본부명, AC.지사명, AC.순서3
        ORDER BY AC.순서3
    END

END

