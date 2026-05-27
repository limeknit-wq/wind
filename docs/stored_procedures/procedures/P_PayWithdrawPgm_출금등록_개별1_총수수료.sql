

CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_개별1_총수수료]
/*========================================================*/
-- 작성일   :   2016.04.22
-- 작성자   :   OH.J.S
-- 수정자   :   IC,KIM
-- 설명     :   수수료 출금등록 Ver2 - 수수료(개별)
-- 변경이력 :	
-- 계산방식 :   
-- EXEC P_PayWithdrawPgm_출금등록_개별1_총수수료 '201703', 'ISR119','6'
/*========================================================*/
 @ACCYYMM       AS  NVARCHAR(6) = ''
,@ISRCORPCD     AS  NVARCHAR(10) = ''
,@PAYCHASU		AS  NVARCHAR(10) = ''
AS

DECLARE @R_CAPITALRATE      AS NUMERIC(10, 4)   -- 비례율
,       @R_PROPORRATE       AS NUMERIC(10, 4)
,       @R_EXPENSERATE      AS NUMERIC(10, 4)
,       @R_RESERVERATE      AS NUMERIC(10, 4)   --위험충당금(I)
,       @R_LOANRATE         AS NUMERIC(10, 4)

/*
, @ACCYYMM       AS  NVARCHAR(6) = '201703'
,@ISRCORPCD     AS  NVARCHAR(10) = 'ISR119'
,@PAYCHASU		AS  NVARCHAR(10) = '6'
;
*/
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
    SET @R_LOANRATE = 0;        --201205.14 OH.J.S  0.002; --0.2%
	SET @R_PROPORRATE = 0;    -- 추가비례경비율
	SET @R_EXPENSERATE= 0;	  --자본적립

    -- 자동차일 경우 제외하지 않음
    IF (@ISRCORPCD = 'CAR')
    BEGIN
        SET @R_CAPITALRATE = 0;
        SET @R_PROPORRATE = 0;
        SET @R_LOANRATE = 0;
        SET @R_EXPENSERATE = 0;
        SET @R_RESERVERATE = 0;
    END
    ELSE
    BEGIN
        SET @R_PROPORRATE = 0;
    END

	--
    SELECT  RG.점포코드          AS CD_REGION
    ,       DV.점포코드          AS CD_DIVISION
    ,       BR.점포코드          AS CD_BRANCH
	,       RG.점포명				AS NM_REGION
    ,       DV.점포명				AS NM_DIVISION
    ,       BR.점포명				AS NM_BRANCH

    ,       SU.ACCYYMM
    ,       SU.CD_COMPANY
    ,       SU.ISRCORPCD
    ,       SU.CD_PAYTYPE
    ,       SU.YN_SEND
    ,       SU.PAYCHASU

    ,       CONVERT(NVARCHAR(10), GETDATE(), 112)       AS PAYINGOUTDT
    ,       SU.PAYTOTAL                                 AS WIL_PAYMENT      --총수수료
    ,       0                                           AS DIVIDEAMOUNT
    ,       0                                           AS RETURNAMOUNT
	--2015.09.24 김진숙
	,		0											AS OPEREXPENSE
    --본사운영경비(비례)
    ,       SU.CAPITALRATE
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE SU.CAPITALAMOUNT END AS CAPITALAMOUNT
	--추가비례경비
    ,       SU.PROPORRATE
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE SU.PROPORAMOUNT END AS PROPORAMOUNT
    --차입금이자(특별시책비)
    ,       SU.LOANRATE
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE SU.LOANAMOUNT END AS LOANAMOUNT
	--세금
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE 3.3 END AS TAXRATE
    ,       CASE WHEN SU.PAYTOTAL < 0
            THEN 0
            ELSE FLOOR(SU.STD_ASSTMENT * 0.033)
            END                                         AS TAXAMOUNT
	--자본적립
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE @R_EXPENSERATE * 100 END AS EXPENSERATE
    ,       CASE WHEN SU.PAYTOTAL < 0
            THEN 0
            ELSE FLOOR((SU.STD_ASSTMENT - FLOOR(SU.STD_ASSTMENT * 0.033))
                    * @R_EXPENSERATE)
            END                                         AS EXPENSEAMOUNT
	--위험충당
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE SU.RESERVERATE * 100 END AS RESERVERATE
    ,       CASE WHEN SU.PAYTOTAL < 0 THEN 0
            ELSE
            FLOOR((SU.STD_ASSTMENT - FLOOR(SU.STD_ASSTMENT * 0.033))
                    * SU.RESERVERATE)
            END                                         AS RESERVEAMOUNT
    --평가
	--2016.03.03
	--자동차일때 0
    ,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE SU.EVAL_RATE * 100 END                          AS EVAL_DOWNRATE
    ,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE SU.EVAL_AMOUNT END                              AS EVAL_DOWNAMOUNT

	,		0											AS BRANCHEXPENSE
	,		0											AS ETC_DEMP1
	,		0											AS ETC_DEMP2

	--실지급액
    ,       CASE WHEN SU.PAYTOTAL < 0
            THEN 0
            ELSE SU.STD_ASSTMENT
                    -   FLOOR(SU.STD_ASSTMENT * 0.033)
                    -   FLOOR((SU.STD_ASSTMENT - FLOOR(SU.STD_ASSTMENT * 0.033))
                                * @R_EXPENSERATE)
                    -   FLOOR((SU.STD_ASSTMENT - FLOOR(SU.STD_ASSTMENT * 0.033))
                                * SU.RESERVERATE)
            END                                         AS WAS_PAYMENT

    ,       'F'                             AS CHECK_REC
	--계좌정보
    ,       SU.ACCOUNTNUM                   AS ACCOUNTNUM
    ,       SU.BANKNM                       AS BANKNM
    ,       SU.DEPOSITOR                    AS DEPOSITOR
	--배출지사코드
    ,       CD_OUT_COMPANY	= (SELECT CASE WHEN ISNULL(도입점포코드,'') = '' THEN 점포코드 ELSE 도입점포코드 END  FROM 점포마스터  WHERE 점포코드 = SU.CD_COMPANY)
	--배출지사명
    ,       NM_OUT_COMPANY	= (SELECT 점포명 FROM 점포마스터
								WHERE 점포코드 = (
													SELECT  CASE
															WHEN ISNULL(도입점포코드,'') = ''
															THEN 점포코드
															ELSE 도입점포코드
															END
													FROM    점포마스터
													WHERE   점포코드 = SU.CD_COMPANY)
													)
    --2013.12.12
    ,       ISNULL(SU.RECR_RATE, 0)
        +   ISNULL(SU.CAMP_RATE, 0)         AS RECR_RATE  --GR_COMPANY   --지사등급에따른 리쿠리팅 비율 + 캠페인지사인 경우 가감
     -- 위험충당II
	,       RESERVERATE1   =  CASE WHEN SU.PAYTOTAL < 0 THEN 0 ELSE ISNULL(SU.RESERVERATE1,0) * 100 END   -- 위험충당2   
	 
	,     AC.지사등급 as 지사등급
    ,     isnull(dbo.UFN_GET_NMCODE('IS21', AC.점포구분),'') as 점포구분
	
	into #tmp
	 
    FROM    (
            SELECT  AA.ACCYYMM
            ,       AA.CD_COMPANY
            ,       AA.ISRCORPCD
			,		AA.CD_PAYTYPE
			,		AA.YN_SEND
			,		AA.PAYCHASU

            ,		AA.PAYTOTAL

            ,       CASE WHEN AA.PAYTOTAL < 0
                    THEN	(AA.PAYTOTAL)
                    ELSE	(AA.PAYTOTAL
                            -   (
                                +FLOOR((AA.PAYTOTAL) * (AA.CAPITALRATE + AA.CAMP_RATE))
                                +FLOOR((AA.PAYTOTAL) * @R_LOANRATE)
                                +FLOOR((AA.PAYTOTAL) * AA.EVAL_RATE)
                                )
							)
                    END																	AS STD_ASSTMENT -- 과세표준

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE (AA.CAPITALRATE+ AA.CAMP_RATE) * 100 END              AS CAPITALRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * (AA.CAPITALRATE + AA.CAMP_RATE))
                            END                                                         AS CAPITALAMOUNT

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE @R_PROPORRATE * 100    END                             AS PROPORRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * @R_PROPORRATE)
                            END                                                         AS PROPORAMOUNT

            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE @R_LOANRATE * 100  END                                 AS LOANRATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * @R_LOANRATE)
                            END                                                         AS LOANAMOUNT

            ,       AA.RECR_RATE                            AS RECR_RATE
            ,       AA.CAMP_RATE                            AS CAMP_RATE

            ,       AA.EVAL_RATE                            AS EVAL_RATE
            ,       CASE    WHEN AA.PAYTOTAL < 0 THEN 0
                            ELSE FLOOR(AA.PAYTOTAL * AA.EVAL_RATE)
                            END                             AS EVAL_AMOUNT

            ,       BB.ACCOUNTNUM                           AS ACCOUNTNUM
            ,       CC.BANKNM                               AS BANKNM
            ,       CC.DEPOSITOR                            AS DEPOSITOR

			,       AA.RESERVERATE                          AS RESERVERATE     -- 위험충당금1
			--,       AA.CAPITALRATE                          AS CAPITALRATE   -- 비례경비
			,       AA.OPEREXPENSE                          AS OPEREXPENSE     -- 기본경비 
			,       AA.RESERVERATE1   -- 위험충당금2

            FROM    (
                    -- 수수료 != 0이 아닌 지사
                    SELECT  AA.ACCYYMM
                    ,       AA.CD_COMPANY
                    ,       AA.ISRCORPCD
					,		AA.CD_PAYTYPE
					,		AA.YN_SEND
					,		AA.PAYCHASU

                    ,       AA.PAYTOTAL

                    ,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0
                            ELSE ISNULL(BC.리쿠르팅1, 0)
                            END                                         AS RECR_RATE    --지사등급에따른 리쿠리팅 비율
                    /*,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0
                            ELSE    CASE WHEN AC.점포구분 IN ('J05','J06','J07')
                                    THEN ISNULL(AC.CAMP_RATE, 0)
                                    ELSE 0
                                    END
                            END                                        */
					,		0											AS CAMP_RATE        --지사등급에따른 캠페인 비율
                    ,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE AC.EVAL_RATE     END    AS EVAL_RATE
					,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE BC.위험충당금1   END    AS RESERVERATE
					,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE BC.비례경비      END 	 AS CAPITALRATE  -- 비례경비
					,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE BC.기본경비      END    AS OPEREXPENSE  -- 기본경비,
					,       AC.차월적용등급                              
					,       AC.지사등급 
					,       CASE WHEN @ISRCORPCD = 'CAR' THEN 0 ELSE BC.위험충당금2   END    AS RESERVERATE1  -- 위험충당금2(리쿠르팅)
                    FROM    (
                            SELECT	ACCYYMM
							,		CD_COMPANY
							,		ISRCORPCD
							,		CD_PAYTYPE
							,		YN_SEND
							,		PAYCHASU
							--,		WIL_PAYMENT		AS PAYTOTAL
							,       AFTER_OV_PAYMENT AS PAYTOTAL
							FROM	IS_PREMIUM_WITHDRAW_ROWDATA
							WHERE	ACCYYMM = @ACCYYMM
							AND		ISRCORPCD = @ISRCORPCD
							AND		CD_PAYTYPE = 'A'		--수수료
							AND		YN_SEND = 'B'			--개별
							AND		CONVERT(INT, PAYCHASU) = CONVERT(INT, @PAYCHASU)	--차수
						 	AND		CONVERT(INT, PAYCHASU) >= 5							--5차 이상만
                            )   AA
                            LEFT OUTER JOIN (
                                            SELECT	A.점포코드
											,		A.점포구분   --AS GB_COMPANY
											,		A.지사등급
											,	 case
												  when A.차월수 <= 24 then 'K5'
												  when A.차월수 >= 25 and A.차월수 <= 48 then 'K6'
												  when A.차월수 >= 49 and A.차월수 <= 60 then 'K7' 
												  else 'K8'
												 end as 차월적용등급
											,		A.차월수 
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
													 
											)	AC	ON	AA.CD_COMPANY = AC.점포코드 
											LEFT OUTER JOIN 점포_규정관리 BC on BC.점포구분 = AC.점포구분 and BC.등급 = ( case when AC.지사등급 >= AC.차월적용등급 then AC.지사등급 else AC.차월적용등급 end)
											                                 and @ACCYYMM between BC.시작년월 and BC.종료년월 
                    WHERE   1=1
                    )                                   AA
					LEFT OUTER JOIN 점포_계좌정보	BB	ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
					LEFT OUTER JOIN 점포_계좌마스터	CC	ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM 
            )                               SU
            LEFT OUTER JOIN 점포마스터         AC  ON  SU.CD_COMPANY = AC.점포코드
            LEFT OUTER JOIN 점포마스터         BR  ON  AC.점포코드 = BR.점포코드        -- A본인
            LEFT OUTER JOIN 점포마스터         DV  ON  BR.직상점포코드 = DV.점포코드    -- A의직상B
            LEFT OUTER JOIN 점포마스터         RG  ON  DV.직상점포코드 = RG.점포코드    -- B직상
			--2015.12.21 주석처리
			----2015.12.18
			----공제내역
			--LEFT OUTER JOIN	(
			--				SELECT	CD_DEPT
			--				,		DEDUCT_F15
			--				FROM	BR_BRANCH_DEDUCT
			--				WHERE	ACCYYMM = @ACCYYMM
			--				)				DD	ON	AC.CD_DEPT = DD.CD_DEPT

    ORDER BY SU.ISRCORPCD, SU.CD_COMPANY
    ;

	-- 순서매칭해서, 최종 출력.
	-- select a.*, b.순서3 from #tmp a, 점포마스터 b where a.CD_COMPANY = b.점포코드 order by b.순서3

   -- 배출지사, 빠진것 넣어주기.... /////////////////////////////////////////////////////////////////////////////////////////////////////////
	select CD_OUT_COMPANY, 'F' gbn 
	  into #tmp_outCD 
	 from #tmp  where CD_COMPANY <> CD_OUT_COMPANY

	update a set gbn='T' from #tmp_outCD a
	  inner join #tmp b on a.CD_OUT_COMPANY = b.CD_COMPANY

	-- 최종결과.. ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////  
	  select * from #tmp
	   union 
	  select b.본부 cd_region, b.지사 as cd_division, b.점포코드 as cd_branch, b.본부명, b.지사명, b.점포명 , @ACCYYMM accyymm
	         , CD_OUT_COMPANY as cd_company, @ISRCORPCD as ISRCORPCD, 'A' CD_PAYTYPE, 'B' YN_SEND, @PAYCHASU	 PAYCHASU, CONVERT(NVARCHAR(10), GETDATE(), 112)  PAYINGOUTDT
			 , 0 WIL_PAYMENT, 0 DIVIDEAMOUNT, 0 RETURNAMOUNT, 0 OPEREXPENSE, 0 CAPITALRATE, 0 CAPITALAMOUNT, 0 PROPORRATE, 0 PROPORAMOUNT, 0 LOANRATE, 0 LOANAMOUNT
			 , 0 TAXRATE, 0 TAXAMOUNT, 0 EXPENSERATE, 0 EXPENSEAMOUNT, 0 RESERVRATE, 0 RESERVEMOUNT, 0 EVAL_DOWNRATE, 0 EVAL_DOWNAMOUNT
			 , 0 BRANCHEXPENSE, 0 ETC_DEMP1, 0 ETC_DEMP2, 0 WAS_PAYMENT, 'F' CHECK_REC, BB.ACCOUNTNUM, CC.BANKNM ,CC.DEPOSITOR
			 , '' CD_OUT_COMPANY, '' NM_OUT_COMPANY, 0 RECR_RATE, 0 RESERVERATE1, b.지사등급, isnull(dbo.UFN_GET_NMCODE('IS21', b.점포구분),'') as 점포구분
	    from #tmp_outCD a
	     inner join 점포마스터v  b on a.CD_OUT_COMPANY = b.점포코드 
		 LEFT OUTER JOIN 점포_계좌정보	BB	ON	a.CD_OUT_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
		 LEFT OUTER JOIN 점포_계좌마스터	CC	ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM 
	   where a.gbn='F'
	     
	  
    


END

  
