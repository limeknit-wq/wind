

CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_일괄B2_지사시상]
/*========================================================*/
-- 작성일   :   2015.09.14
-- 작성자   :   OH.J.S
-- 수정장   :   IC,KIM
-- 설명     :   수수료 출금등록 Ver2 - 지사시상(일괄)
-- 변경이력 :   
-- EXEC [P_PayWithdrawPgm_출금등록_일괄B2_지사시상] '201510'
/*========================================================*/
 @ACCYYMM       AS  NVARCHAR(6)
AS

DECLARE @R_CAPITALRATE      AS NUMERIC(10, 4)  -- 비례경비
,       @R_PROPORRATE       AS NUMERIC(10, 4)
,       @R_EXPENSERATE      AS NUMERIC(10, 4)
,       @R_RESERVERATE      AS NUMERIC(10, 4)   --위험충담금
,       @R_LOANRATE         AS NUMERIC(10, 4)
;

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

/*
	SELECT	@R_CAPITALRATE	=	MAX(A.R_CAPITALRATE)	--본사운영경비(비례)	C03 -> C09
	,		@R_PROPORRATE	=	MAX(A.R_PROPORRATE)		--추가비례경비
	,		@R_EXPENSERATE	=	MAX(A.R_EXPENSERATE)	--자본적립
														--2011.02.17 김진숙 BY AHN.SM
														-- 업적년월 2011-01 이전 데이터는 0.5%
														--                  이후 데이터는 0%
	,		@R_RESERVERATE	=	MAX(A.R_RESERVERATE)	--위험충당
														--2011.02.17 김진숙 BY AHN.SM
														-- 업적년월 2011-01 이전 데이터는 0.5%
														--                  이후 데이터는 0%
	FROM	(
			SELECT  CASE WHEN CD_CODE = 'C09' THEN NUM_RELATION1 ELSE 0 END	AS R_CAPITALRATE
			,		CASE WHEN CD_CODE = 'C10' THEN NUM_RELATION1 ELSE 0 END	AS R_PROPORRATE
			,		CASE WHEN CD_CODE = 'C04' THEN NUM_RELATION1 ELSE 0 END	AS R_EXPENSERATE
			,		CASE WHEN CD_CODE = 'C05' THEN NUM_RELATION1 ELSE 0 END	AS R_RESERVERATE
			FROM    SY_HRCODE
			WHERE   CL_CODE = 'IS30'
			)	A
	;
*/
    SET @R_LOANRATE = 0;    --2012.05.14 OH.J.S     0.002; --0.2%
	SET @R_PROPORRATE = 0;    -- 추가비례경비율
	SET @R_EXPENSERATE= 0;	  --자본적립

WITH CTE_PAYINGOUT
(   ACCYYMM
,   CD_COMPANY
,   ISRCORPCD
,	CD_PAYTYPE
,	YN_SEND
,	PAYCHASU
,   PAYTOTAL
,   RECR_RATE
,   CAMP_RATE
,   EVAL_RATE

,   RESERVERATE  -- 위험충당금1
,   CAPITALRATE  -- 비례경비
,   OPEREXPENSE  -- 기본경비,
,   RESERVERATE1  -- 위험충당금2(리쿠르팅)
)
AS  (
    SELECT  AA.ACCYYMM
    ,       AA.CD_COMPANY
    ,       AA.ISRCORPCD
	,		AA.CD_PAYTYPE
	,		AA.YN_SEND
	,		AA.PAYCHASU

    ,       AA.PAYTOTAL
    --2013.12.23        김진숙
    ,       RECR_RATE   =   ISNULL(BC.리쿠르팅1, 0)
    ,       CAMP_RATE   = 0 
	        /*   CASE WHEN AC.GB_COMPANY IN ('J05','J06','J07')
                            THEN ISNULL(AC.CAMP_RATE, 0)
                            ELSE 0
                            END	--지사등급에따른 캠페인 비율 */
    --2015.05.12
    ,       EVAL_RATE   =   AC.EVAL_RATE
	,       BC.위험충당금1                              AS RESERVERATE
	,       BC.비례경비                         		AS CAPITALRATE  -- 비례경비
	,       BC.기본경비                                 AS OPEREXPENSE  -- 기본경비,
	,       BC.위험충당금2                              AS RESERVERATE1  -- 위험충당금2(리쿠르팅)

    FROM    (
            SELECT  ACCYYMM
			,		CD_COMPANY
			,		'ISR000'			AS ISRCORPCD
			,		CD_PAYTYPE
			,		YN_SEND
			,		PAYCHASU
			,		SUM(WIL_PAYMENT)	AS PAYTOTAL
            FROM	IS_PREMIUM_WITHDRAW_ROWDATA
            WHERE   ACCYYMM = @ACCYYMM
			AND		CD_PAYTYPE = 'B'	--지사시상
			AND		YN_SEND = 'C'		--일괄
			AND		PAYCHASU = '2'		--차수
			GROUP BY ACCYYMM, CD_COMPANY, CD_PAYTYPE, YN_SEND, PAYCHASU
            )   AA
            LEFT OUTER JOIN (
                                          SELECT	A.점포코드
											,		A.점포구분   --AS GB_COMPANY
											,		A.지사등급
											,	 case
												  when A.차월수 <= 24 then 'K5'
												  when A.차월수 >= 25 and A.차월수 <= 48 then 'K6'
												  when A.차월수 >= 49 and A.차월수 <= 60 then 'K7'
												  --when A.차월수 >= 61 then 'K8'
												  else 'K8'
												 end as 차월적용등급
											,		A.차월수
											--,		ISNULL(B.리쿠르팅비율, 0)	AS RECR_RATE
											--,		ISNULL(B.캠페인비율, 0)  	AS CAMP_RATE
											,		ISNULL(A.평가공제율, 0) 	AS EVAL_RATE
											FROM	(
													SELECT	점포코드
													,       점포구분
													,		지사등급													
													,		차월수 =	
                                                                   DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
							                                                        , CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120)) +1
													,		평가공제율		
													FROM	점포마스터 
													)	A
													
													--LEFT OUTER JOIN IS_RECRUITRATE_FER_GRADE B	ON	A.지사등급 = B.GR_COMPANY AND A.CD_YEAR = B.CD_YEAR
													--LEFT OUTER JOIN 점포_경과차별리쿠르팅비율 B ON A.지사등급 = B.점포등급코드 AND A.CD_YEAR = B.경과차년도코드 AND @ACCYYMM BETWEEN B.시작년월 AND B.종료년월 
											)	AC	ON	AA.CD_COMPANY = AC.점포코드 
											LEFT OUTER JOIN 점포_규정관리 BC on BC.점포구분 = AC.점포구분 and BC.등급 = ( case when AC.지사등급 >= AC.차월적용등급 then AC.지사등급 else AC.차월적용등급 end)
											                                 and @ACCYYMM between BC.시작년월 and BC.종료년월 

    WHERE   1=1
    )



    SELECT  RG.점포코드              AS CD_REGION
    ,       DV.점포코드              AS CD_DIVISION
    ,       BR.점포코드              AS CD_BRANCH
	,       RG.점포명                AS NM_REGION
    ,       DV.점포명                AS NM_DIVISION
    ,       BR.점포명                AS NM_BRANCH
    ,       AA.ACCYYMM
    ,       AA.CD_COMPANY
    ,       AA.ISRCORPCD
    ,       AA.CD_PAYTYPE
    ,       AA.YN_SEND
    ,       AA.PAYCHASU

    ,       AA.PAYINGOUTDT

    ,       AA.PAYTOTAL				AS WIL_PAYMENT      --총수수료
    ,       0                       AS DIVIDEAMOUNT     --분할차감및지급액
    ,       0                       AS RETURNAMOUNT     --환수
	,       0                       AS OPEREXPENSE		--기본경비

    ,       AA.CAPITALRATE                             --본사운영경비
    ,       AA.CAPITALAMOUNT
    ,       AA.PROPORRATE                              --추가비례경비
    ,       AA.PROPORAMOUNT

    ,       AA.LOANRATE                                --특별시책비
    ,       AA.LOANAMOUNT

    ,       AA.EVAL_RATE           AS EVAL_DOWNRATE    --평가공제율
    ,       AA.EVAL_AMOUNT         AS EVAL_DOWNAMOUNT

    --세금
    ,       CASE WHEN AA.PAYTOTAL < 0 THEN 0 ELSE 3.3 END AS TAXRATE
    ,       CASE WHEN AA.PAYTOTAL < 0
            THEN 0
            ELSE FLOOR((AA.STD_ASSTMENT - AA.CAPITALAMOUNT - AA.LOANAMOUNT - AA.EVAL_AMOUNT) * 0.033)
            END                                         AS TAXAMOUNT

    ,       AA.EXPENSERATE                             --자본적립
    ,       AA.EXPENSEAMOUNT
    ,       AA.RESERVERATE                             --위험충당
    ,       AA.RESERVEAMOUNT

	,		0						AS BRANCHEXPENSE	--지사경비이체
	,		0						AS ETC_DEMP1		--기타공제1
	,		0						AS ETC_DEMP2		--기타공제2

    --송금액
    ,       CASE WHEN AA.PAYTOTAL < 0
            THEN	0
            ELSE	FLOOR(AA.PAYTOTAL - AA.CAPITALAMOUNT - AA.LOANAMOUNT - AA.EVAL_AMOUNT
				-	FLOOR((AA.STD_ASSTMENT - AA.CAPITALAMOUNT - AA.LOANAMOUNT - AA.EVAL_AMOUNT) * 0.033)
                -	FLOOR((AA.STD_ASSTMENT - FLOOR(AA.STD_ASSTMENT * 0.033)) * @R_EXPENSERATE)
                -	FLOOR((AA.PAYTOTAL - AA.CAPITALAMOUNT - AA.LOANAMOUNT - AA.EVAL_AMOUNT - FLOOR((AA.STD_ASSTMENT - AA.CAPITALAMOUNT - AA.LOANAMOUNT - AA.EVAL_AMOUNT) * 0.033)) * AA.RESERVERATE))
            END                                         AS WAS_PAYMENT

    ,       'F'                             AS CHECK_REC

    ,       AA.ACCOUNTNUM
    ,       AA.BANKNM
    ,       AA.DEPOSITOR
    ,       AA.CD_OUT_COMPANY                          --배출지사 코드
    ,       AA.NM_OUT_COMPANY                          --배출지사 명

    ,       AA.RECR_RATE       -- 리쿠르팅                      
	,       AA.RESERVERATE1    -- 위험충당2
	--,       AC.순서3
	--into #tmp

    FROM    (
            SELECT  AA.ACCYYMM
            ,       AA.CD_COMPANY
            ,       AA.ISRCORPCD
			,       AA.CD_PAYTYPE
			,       AA.YN_SEND
			,       AA.PAYCHASU
            
            ,       CONVERT(NVARCHAR(10), GETDATE(), 112)                               AS PAYINGOUTDT

            ,       FLOOR(AA.PAYTOTAL)                                                  AS PAYTOTAL
            ,       FLOOR(AA.PAYTOTAL)                                                  AS STD_ASSTMENT -- 과세표준

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE (AA.CAPITALRATE + AA.CAMP_RATE) * 100
                            END                                                         AS CAPITALRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL  * (AA.CAPITALRATE + AA.CAMP_RATE))
                            END                                                         AS CAPITALAMOUNT

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE @R_PROPORRATE * 100 END                                AS PROPORRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL  * @R_PROPORRATE) END                AS PROPORAMOUNT

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE @R_LOANRATE * 100  END                                 AS LOANRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * @R_LOANRATE) END                   AS LOANAMOUNT

            ,       CASE WHEN AA.PAYTOTAL < 0 THEN 0 ELSE @R_EXPENSERATE * 100 END      AS EXPENSERATE
            ,       CASE WHEN AA.PAYTOTAL < 0
                    THEN 0
                    ELSE FLOOR((FLOOR(AA.PAYTOTAL) - FLOOR(AA.PAYTOTAL * 0.033)) * @R_EXPENSERATE)
                    END                                                                 AS EXPENSEAMOUNT

            ,       CASE WHEN AA.PAYTOTAL < 0 THEN 0 ELSE AA.RESERVERATE * 100 END      AS RESERVERATE
            ,       CASE WHEN AA.PAYTOTAL < 0 THEN 0
                    ELSE FLOOR((AA.PAYTOTAL) * AA.RESERVERATE)
                    END                                                                 AS RESERVEAMOUNT

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE AA.EVAL_RATE * 100 END                                 AS EVAL_RATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * AA.EVAL_RATE) END                  AS EVAL_AMOUNT

            ,       BB.ACCOUNTNUM                                                       AS ACCOUNTNUM
            ,       CC.BANKNM                                                           AS BANKNM
            ,       CC.DEPOSITOR                                                        AS DEPOSITOR

            ,       ISNULL(GG.점포코드, '')                                            AS CD_OUT_COMPANY   --배출지사 코드
            ,       ISNULL(GG.점포명, '')                                              AS NM_OUT_COMPANY   --배출지사 명
            ,       ISNULL(AA.RECR_RATE, 0)
                +   ISNULL(AA.CAMP_RATE, 0)                                             AS RECR_RATE   -- 리쿠르팅
			,        CASE WHEN AA.PAYTOTAL < 0 THEN 0 ELSE AA.RESERVERATE1 * 100 END  AS RESERVERATE1   -- 위험충당2 

            FROM    CTE_PAYINGOUT                       AA 
					LEFT OUTER JOIN 점포_계좌정보	BB	ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
					LEFT OUTER JOIN 점포_계좌마스터	CC	ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM 
                    LEFT OUTER JOIN 점포마스터      FF  ON  AA.CD_COMPANY = FF.점포코드
                    LEFT OUTER JOIN 점포마스터      GG  ON  CASE WHEN ISNULL(FF.도입점포코드,'') = ''
                                                                THEN FF.점포코드 ELSE FF.도입점포코드 END
                                                                = GG.점포코드
            ) AA
            LEFT OUTER JOIN 점포마스터   AC  ON  AA.CD_COMPANY = AC.점포코드

            LEFT OUTER JOIN 점포마스터         BR  ON  AC.점포코드 = BR.점포코드
            LEFT OUTER JOIN 점포마스터         DV  ON  BR.직상점포코드 = DV.점포코드
            LEFT OUTER JOIN 점포마스터         RG  ON  DV.직상점포코드 = RG.점포코드
    ORDER BY AA.ISRCORPCD, AA.CD_COMPANY
    ;
	-- 순서매칭해서, 최종 출력.
	--select a.*, b.순서3 from #tmp a, 점포마스터 b where a.CD_COMPANY = b.점포코드 order by b.순서3
END

 
