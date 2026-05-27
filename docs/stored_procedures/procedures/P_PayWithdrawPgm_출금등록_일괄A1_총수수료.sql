 
 /*
SELECT A.cd_company, sum(A.WIL_PAYMENT)--,C.최종지급율
 FROM IS_PREMIUM_WITHDRAW_ROWDATA A
     INNER JOIN 점포마스터 B ON A.CD_COMPANY = B.점포코드 
     LEFT OUTER JOIN 점포_규정관리 C ON B.점포구분 = C.점포구분 and B.지사등급=C.등급 
   WHERE	A.ACCYYMM = '201603'
							AND		CD_PAYTYPE = 'A'	--수수료
							AND		YN_SEND = 'C'		--일괄
							AND		PAYCHASU = '1'		--차수 A LEFT OUTER JOIN 점포_규정관리 B ON A.점
group by A.cd_company,C.최종지급율
	*/						 

CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_일괄A1_총수수료]
/*========================================================*/
-- 작성일	:	2016.04.22
-- 작성자   :   OH.J.S
-- 수정자   :   IC,KIM
-- 설명     :   수수료 출금등록 Ver2 - 수수료(생손보전체)
-- 변경이력	:	2015.12.21
--				기타공제2 추가
--              각종율을 테이블에서 가져옴.
-- 유의사항 :	리턴값(금액필드)의 NULL 있는 경우 화면에 표현이 안되는 현상 발생
-- 계산방식 :	자동차를 제외한 원수사 구별없이 지점 전체 합산
-- P_PayWithdrawPgm_출금등록_일괄A1_총수수료_00001 '201603'
-- EXEC P_PayWithdrawPgm_출금등록_일괄A1_총수수료 '201612' 
/*========================================================*/
 @ACCYYMM		AS	NVARCHAR(6)
AS

DECLARE	@R_CAPITALRATE		AS NUMERIC(10, 4)	-- 비례율
,		@R_PROPORRATE		AS NUMERIC(10, 4)
,		@R_EXPENSERATE		AS NUMERIC(10, 4)
,		@R_RESERVERATE		AS NUMERIC(10, 4)	--위험충당금(I)
,		@R_LOANRATE			AS NUMERIC(10, 4)
;

DECLARE	@APP_DATE		AS	NVARCHAR(6),
        @PRE_MONTH      AS  NVARCHAR(6)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	
	SET @APP_DATE = CONVERT(VARCHAR(6), DATEADD( MM, 1, @ACCYYMM+'01'), 112);
	SET @PRE_MONTH = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -1, CONVERT(DATETIME, @ACCYYMM + '01')), 112), 1, 6);	--전월
/*
	SELECT	--@R_CAPITALRATE	=	MAX(A.R_CAPITALRATE)	--본사운영경비(비례)	C03 -> C09
	 		@R_PROPORRATE	=	MAX(A.R_PROPORRATE)		--추가비례경비2 
	,		@R_EXPENSERATE	=	MAX(A.R_EXPENSERATE)	--자본적립
														--2011.02.17 김진숙 BY AHN.SM
														-- 업적년월 2011-01 이전 데이터는 0.5%
														--                  이후 데이터는 0%
	--,		@R_RESERVERATE	=	MAX(A.R_RESERVERATE)	--위험충당
														--2011.02.17 김진숙 BY AHN.SM
														-- 업적년월 2011-01 이전 데이터는 0.5%
														--                  이후 데이터는 0%
	FROM	(
			SELECT  --CASE WHEN CD_CODE = 'C09' THEN NUM_RELATION1 ELSE 0 END	AS R_CAPITALRATE  -- 비례경비비율
					CASE WHEN CD_CODE = 'C10' THEN NUM_RELATION1 ELSE 0 END	AS R_PROPORRATE   -- 추가비례경비율 =>  비례경비2  
			,		CASE WHEN CD_CODE = 'C04' THEN NUM_RELATION1 ELSE 0 END	AS R_EXPENSERATE  -- 자본적립율(x)
			--,		CASE WHEN CD_CODE = 'C05' THEN NUM_RELATION1 ELSE 0 END	AS R_RESERVERATE  -- 위험충당율
			FROM    SY_HRCODE
			WHERE   CL_CODE = 'IS30'
			)	A
	;
	*/ 
	SET @R_LOANRATE = 0;      -- 차입금이자율?, 특별시책비? 		--201205.14	OH.J.S	0.002; --0.2%
	SET @R_PROPORRATE = 0;    -- 추가비례경비율
	SET @R_EXPENSERATE= 0;	  --자본적립
	-- 

 --/// 등급관련 셋팅 테이블에서 가져오기 ( 2016.
 --  select * from 점포_규정관리  
    


	SELECT	
	        AC.본부             AS CD_REGION
	,		AC.지사 			AS CD_DIVISION
	,		AC.지점		    	AS CD_BRANCH
	,       AC.본부명			AS NM_REGION
	,		AC.지사명			AS NM_DIVISION
	,		AC.지점명			AS NM_BRANCH
/*
	        RG.점포코드			AS CD_REGION
	,		DV.점포코드			AS CD_DIVISION
	,		BR.점포코드			AS CD_BRANCH
	,       RG.점포명			AS NM_REGION
	,		DV.점포명			AS NM_DIVISION
	,		BR.점포명			AS NM_BRANCH
	*/
	,		SU.CD_COMPANY		AS CD_COMPANY

	,		ACCYYMM			=	SU.ACCYYMM
	,		ISRCORPCD		=	SU.ISRCORPCD	--생손보전체
	,		CD_PAYTYPE		=	'A'				--수수료
	,		YN_SEND			=	'C'				--일괄
	,		PAYCHASU		=	'1'

	,		PAYINGOUTDT		=	CONVERT(NVARCHAR(10), GETDATE(), 112)

	,		WIL_PAYMENT		=	ISNULL(SUM(SU.PAYTOTAL), 0)		--총수수료
	,		DIVIDEAMOUNT	=	ISNULL(SUM(GG.DIV_PAY), 0)		--분급총액
	,		RETURNAMOUNT	=	0

	--2016.09.26 지사지점기본공제 로직 변경....
	--,		OPEREXPENSE     =   ISNULL(MAX(OPEREXPENSE),0) 	  --	=	500000  기본경비
	,       OPEREXPENSE		=	ISNULL(SUM(HH.TOT_DEDUCT), 0)		--지사지점공제총액

	--본사운영경비(비례)
	,		CAPITALRATE		=	ISNULL(MAX(SU.CAPITALRATE), 0)
	,		CAPITALAMOUNT	=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE SUM(SU.CAPITALAMOUNT) END, 0) 
	--추가비례경비
	,		PROPORRATE		=	ISNULL(MAX(SU.PROPORRATE), 0)
	,		PROPORAMOUNT	=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE SUM(SU.PROPORAMOUNT) END, 0) 
	--차입금이자(특별시책비)
	,		LOANRATE		=	ISNULL(MAX(SU.LOANRATE), 0)
	,		LOANAMOUNT		=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE SUM(SU.LOANAMOUNT) END, 0) 

	--세금
	,		TAXRATE			=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE 3.3 END, 0)
	,		TAXAMOUNT		=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE FLOOR(SUM(SU.STD_ASSTMENT) * 0.033) END, 0) 

	--자본적립
	,		EXPENSERATE		=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE @R_EXPENSERATE * 100 END, 0)
	,		EXPENSEAMOUNT	=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE FLOOR((SUM(SU.STD_ASSTMENT) - FLOOR(SUM(SU.STD_ASSTMENT) * 0.033)) * @R_EXPENSERATE) END, 0)
	--위험충당
	,		RESERVERATE		=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE MAX(SU.RESERVERATE) * 100 END, 0)
	,		RESERVEAMOUNT	=	ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE FLOOR((SUM(SU.STD_ASSTMENT) - FLOOR(SUM(SU.STD_ASSTMENT) * 0.033)) * MAX(SU.RESERVERATE) ) END, 0) 
	--평가
	,		EVAL_DOWNRATE	=	ISNULL(MAX(SU.EVAL_RATE) * 100, 0)
	,		EVAL_DOWNAMOUNT	=	ISNULL(SUM(SU.EVAL_AMOUNT), 0) 
	--지사경비이체 + 지사급여
	,		BRANCHEXPENSE	=	(ISNULL(SUM(EE.BRANCHEXPENSE), 0)
							+	ISNULL(SUM(FF.BRANCHEXPENSE), 0)) 
	--기타공제1
	,		ETC_DEMP1		=	ISNULL(SUM(DD.ETC_DEMP1), 0) 
	--기타공제2	2015.12.21
	,		ETC_DEMP2		=	ISNULL(SUM(DD.ETC_DEMP2), 0) 
	--실지급액
	,		WAS_PAYMENT		=	ISNULL(
								CASE WHEN SUM(SU.PAYTOTAL) < 0 
								THEN 0 
								ELSE SUM(SU.STD_ASSTMENT)
										-	FLOOR(SUM(SU.STD_ASSTMENT) * 0.033)
										-	FLOOR((SUM(SU.STD_ASSTMENT) - FLOOR(SUM(SU.STD_ASSTMENT) * 0.033)) * @R_EXPENSERATE)
										-	FLOOR((SUM(SU.STD_ASSTMENT) - FLOOR(SUM(SU.STD_ASSTMENT) * 0.033)) * MAX(SU.CAPITALRATE) )  -- 위험충당금..
										-	SUM(EE.BRANCHEXPENSE) -	SUM(DD.ETC_DEMP1)
								END, 0)

	,		CHECK_REC		=	'F'
	--계좌정보
	,		ACCOUNTNUM		=	ISNULL(MAX(SU.ACCOUNTNUM), '')
	,		BANKNM			=	ISNULL(MAX(SU.BANKNM), '')
	,		DEPOSITOR		=	ISNULL(MAX(SU.DEPOSITOR), '') 
    --배출지사코드, 배출지사명
    ,       CD_OUT_COMPANY	=	(SELECT CASE WHEN ISNULL(도입점포코드,'') = '' THEN 점포코드 ELSE 도입점포코드 END  FROM 점포마스터  WHERE 점포코드 = MAX(SU.CD_COMPANY))
	,       NM_OUT_COMPANY	=	(SELECT 점포명 FROM	점포마스터  
								 WHERE	점포코드 = (
													SELECT	CASE WHEN ISNULL(도입점포코드,'') = '' THEN 점포코드 ELSE 도입점포코드 END 
													FROM	점포마스터  
													WHERE	점포코드 = MAX(SU.CD_COMPANY))
													)

	--지사등급에따른 리쿠리팅 비율 + 캠페인지사인 경우 가감
    ,       RECR_RATE      =	ISNULL(MAX(SU.RECR_RATE), 0) + ISNULL(MAX(SU.CAMP_RATE), 0)  -- GR_COMPANY
	,       지사등급       = isnull(MAX(SU.지사등급),'')
	,       차월적용등급   = MAX(SU.차월적용등급)
    -- 위험충당II
	,       RESERVERATE1   = ISNULL(CASE WHEN SUM(SU.PAYTOTAL) < 0 THEN 0 ELSE MAX(SU.RESERVERATE1) * 100 END, 0)
	,       RESERVEAMOUNT1 = 0
	,       max(isnull(dbo.UFN_GET_NMCODE('IS21', AC.점포구분),'')) 점포구분
	--,       max(AC.지사등급) 지사등급
	
	into #tmp   

	FROM	(
			SELECT	AA.ACCYYMM
			,		AA.CD_COMPANY
			,		AA.ISRCORPCD
			,		AA.PAYTOTAL

			,		CASE WHEN AA.PAYTOTAL < 0 
					THEN	 AA.PAYTOTAL
					ELSE	(AA.PAYTOTAL 
							-	(
								-- FLOOR((AA.PAYTOTAL) * (@R_CAPITALRATE + AA.CAMP_RATE))
                                FLOOR((AA.PAYTOTAL) * (AA.CAPITALRATE + AA.CAMP_RATE)) -- 비례경비1
							+	FLOOR((AA.PAYTOTAL) * @R_LOANRATE)
							+	FLOOR((AA.PAYTOTAL) * AA.EVAL_RATE)
								)
							)
					END															AS STD_ASSTMENT	-- 과세표준

			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							-- ELSE (@R_CAPITALRATE + AA.CAMP_RATE) * 100 END				AS CAPITALRATE  -- 비례경비1
							ELSE (AA.CAPITALRATE + AA.CAMP_RATE) * 100 END				AS CAPITALRATE  -- 비례경비1
			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE FLOOR((AA.PAYTOTAL) * (AA.CAPITALRATE + AA.CAMP_RATE))
							END															AS CAPITALAMOUNT

			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE @R_PROPORRATE * 100	END								AS PROPORRATE    -- 비례경비2 = 0
			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE FLOOR((AA.PAYTOTAL) * @R_PROPORRATE)
							END															AS PROPORAMOUNT

			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE @R_LOANRATE * 100	END									AS LOANRATE     -- 특별시책비 = 0
			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE FLOOR((AA.PAYTOTAL) * @R_LOANRATE)
							END															AS LOANAMOUNT   -- 특별시책비

			,		AA.RECR_RATE							AS RECR_RATE
			,		AA.CAMP_RATE							AS CAMP_RATE
			--2015.05.12
			,		AA.EVAL_RATE							AS EVAL_RATE
			,		CASE	WHEN AA.PAYTOTAL < 0 THEN 0
							ELSE FLOOR((AA.PAYTOTAL) * AA.EVAL_RATE)
							END								AS EVAL_AMOUNT
	
			,		BB.ACCOUNTNUM							AS ACCOUNTNUM
			,		CC.BANKNM								AS BANKNM
			,		CC.DEPOSITOR							AS DEPOSITOR	
			,       AA.RESERVERATE                          AS RESERVERATE     -- 위험충당금1
			--,       AA.CAPITALRATE                          AS CAPITALRATE   -- 비례경비
			--,       AA.OPEREXPENSE                          AS OPEREXPENSE     -- 기본경비
			,       AA.차월적용등급
			,       AA.지사등급
			,       AA.RESERVERATE1   -- 위험충당금2 
			FROM	(
					-- 수수료 != 0이 아닌 지사
					SELECT	AA.ACCYYMM
					,		AA.CD_COMPANY
					,		AA.ISRCORPCD
					,		AA.PAYTOTAL
				    ,       ISNULL(BC.리쿠르팅1, 0)						AS RECR_RATE	--지사등급에따른 리쿠리팅 비율
					--,      ISNULL(AB.리쿠르팅비율, 0)						AS RECR_RATE	--지사등급에따른 리쿠리팅 비율
					,       --CASE WHEN AC.GB_COMPANY IN ('J05','J06','J07')
							--THEN ISNULL(AC.CAMP_RATE, 0)
							--ELSE 0
							--END											
							0 AS CAMP_RATE	--지사등급에따른 캠페인 비율
							
					,		AC.EVAL_RATE								AS EVAL_RATE 

					,       BC.위험충당금1                              AS RESERVERATE
					,       BC.비례경비                         		AS CAPITALRATE  -- 비례경비
					
					--,       BC.기본경비                                 AS OPEREXPENSE  -- 기본경비,
					        -- 2016.09.26 변경, 본점기본:50만, 지점 전월실적, 1천만원이상이면 10만원 추가.(본점합산으로 계산하면됨.)

					,       AC.차월적용등급                              
					,       AC.지사등급 
					,       BC.위험충당금2                              AS RESERVERATE1  -- 위험충당금2(리쿠르팅) 
					FROM	(
							SELECT	ACCYYMM
							,		CD_COMPANY
							,		'ISR000'			AS ISRCORPCD
							-- ,		SUM(WIL_PAYMENT)	AS PAYTOTAL
							 ,		SUM(AFTER_OV_PAYMENT)	AS PAYTOTAL  -- 배출이후 수수료를 가지고 리쿠르팅비률 계산해준다...
							FROM	IS_PREMIUM_WITHDRAW_ROWDATA (nolock)
							WHERE	ACCYYMM = @ACCYYMM
							AND		CD_PAYTYPE = 'A'	--수수료
							AND		YN_SEND = 'C'		--일괄
							AND		PAYCHASU = '1'		--차수
							GROUP BY ACCYYMM, CD_COMPANY
							)	AA
							LEFT OUTER JOIN	(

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
											/*,	 case
												  when A.차월수 <= 24 then 1
												  when A.차월수 >= 25 and A.차월수 <= 48 then 2
												  when A.차월수 >= 49 and A.차월수 <= 60 then 3
												  else 4
												 end as CD_YEAR*/
											FROM	(
													SELECT	점포코드
													,       점포구분
													,		지사등급													
													,		차월수 =	
                                                                   DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(ov개시년월, 1, 4) + '-' + SUBSTRING(ov개시년월, 5, 2) + '-01', 120)
							                                                        , CONVERT(DATETIME, SUBSTRING(@ACCYYMM, 1, 4) + '-' + SUBSTRING(@ACCYYMM, 5, 2) + '-01', 120))+1 
													,		평가공제율	 
												    FROM	점포마스터(nolock) where isdate(ov개시년월+'01') = 1
													)	A
													--LEFT OUTER JOIN IS_RECRUITRATE_FER_GRADE B	ON	A.지사등급 = B.GR_COMPANY AND A.CD_YEAR = B.CD_YEAR
													--LEFT OUTER JOIN 점포_경과차별리쿠르팅비율 B ON A.지사등급 = B.점포등급코드 AND A.CD_YEAR = B.경과차년도코드 AND @ACCYYMM BETWEEN B.시작년월 AND B.종료년월 
											)	AC	ON	AA.CD_COMPANY = AC.점포코드 

											--LEFT OUTER JOIN 점포_경과차별리쿠르팅비율 AB ON AC.지사등급 = AB.점포등급코드 AND AC.CD_YEAR = AB.경과차년도코드 AND @ACCYYMM BETWEEN AB.시작년월 AND AB.종료년월 
											LEFT OUTER JOIN 점포_규정관리 BC(nolock) on BC.점포구분 = AC.점포구분 and BC.등급 = ( case when AC.지사등급 >= AC.차월적용등급 then AC.지사등급 else AC.차월적용등급 end)
											                                 and @ACCYYMM between BC.시작년월 and BC.종료년월                                            
					WHERE	1=1
					)									AA
					   
					    

					LEFT OUTER JOIN 점포_계좌정보	BB(nolock)	ON	AA.CD_COMPANY = BB.CD_COMPANY AND BB.ACC_ITEMCD = 'A01'
					LEFT OUTER JOIN 점포_계좌마스터	CC(nolock)	ON	BB.ACCOUNTNUM = CC.ACCOUNTNUM 
					LEFT OUTER JOIN 점포마스터	    RZ(nolock)	ON	AA.CD_COMPANY = RZ.점포코드
					--LEFT OUTER JOIN 점포_규정관리   RY  ON  RY.점포구분 = RZ.점포구분 AND RY.등급 = RZ.지사등급 and @ACCYYMM between RY.시작년월 and RY.종료년월 
					
			)								SU
			--inner join F_ORG_TopDown_과거시점조직연동('0000000001',@ACCYYMM) AC ON SU.CD_COMPANY = AC.점포코드
			inner join 점포마스터_시점별V AC on SU.CD_COMPANY = AC.점포코드  and @ACCYYMM between AC.시작년월 and AC.종료년월

			/*
			LEFT OUTER JOIN 점포마스터	AC	ON	SU.CD_COMPANY = AC.점포코드
			LEFT OUTER JOIN 점포마스터			BR	ON	AC.점포코드 = BR.점포코드
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드 
			LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
			*/
			--LEFT OUTER JOIN 점포_규정관리   RZ  ON  RZ.점포구분 = AC.점포구분 AND RZ.등급 = AC.지사등급 and @ACCYYMM between RZ.시작년월 and RZ.종료년월 

			
			--기타공제 
             LEFT OUTER JOIN (                
						 select 점포코드,
						                 isnull(sum(case when 공제구분='1' then isnull(공제금액,0) else 0 end),0) ETC_DEMP1,
						                 isnull(sum(case when 공제구분='2' then isnull(공제금액,0) else 0 end),0) ETC_DEMP2
						   from 지사공제_기타공제내역(nolock) where 업적년월 =@ACCYYMM  group by 점포코드
						   ) DD on AC.점포코드 = DD.점포코드 

           --지사경비이체
		   /*
			LEFT OUTER JOIN (
							SELECT	BR.직상점포코드			AS CD_DIVISION
							,		SUM(FI.APP_AMOUNT)		AS BRANCHEXPENSE
							FROM	FI_EXPENSE_COST_APPLY		FI
									LEFT OUTER JOIN 점포마스터	BR	ON	FI.CD_COMPANY = BR.점포코드
							WHERE	LEFT(FI.APP_DATE, 6) = @APP_DATE
							--AND		FI.PAYCHASU = 1
							--2016.02.23
							AND		FI.PAYCHASU IN (1, 2)
							--AND		FI.APP_STATUS = 'A'
							GROUP BY BR.직상점포코드
							)				EE	ON	DV.점포코드 = EE.CD_DIVISION
			*/
			LEFT OUTER JOIN (
			 select CD_DIVISION,  sum(BRANCHEXPENSE) as BRANCHEXPENSE
			     from (
			         SELECT	 
			            (case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION
							,		isnull(FI.APP_AMOUNT,0)		AS BRANCHEXPENSE
							FROM	FI_EXPENSE_COST_APPLY		FI(nolock)
									LEFT OUTER JOIN 점포마스터	BR(nolock)	ON	FI.CD_COMPANY = BR.점포코드
							WHERE	LEFT(FI.APP_DATE, 6) = @APP_DATE
							--AND		FI.PAYCHASU = 1
							--2016.02.23
							--AND		FI.PAYCHASU IN (1, 2) 
                       ) EEA
                 group by CD_DIVISION				  
                 )				EE	ON	AC.점포코드 = EE.CD_DIVISION
				  

            	--지사급여
		   LEFT OUTER JOIN (
            select CD_DIVISION , sum(BR_DEDUCT_TOTAL)  BRANCHEXPENSE 
			from	(
				 select (case when AR.지점합산여부 = 'T' then AR.직할점포코드 else AR.점포코드 end) AS CD_DIVISION 
						,isnull((BS.PAY_TOTAL + BS.CORP_TOTAL),0)	AS BR_DEDUCT_TOTAL
				   FROM	FI_EMPLOYEE_SALARY_PAY_VER2			BS(nolock)
					  inner join 점포마스터 AR(nolock) on BS.CD_BRANCH = AR.점포코드 
					-- LEFT OUTER JOIN FI_EMPLOYEE_SALARY_CLOSE	SC(nolock) ON	BS.PAY_YYMM = SC.PAY_YYMM
				  where BS.PAY_YYMM = @APP_DATE
			  )  FFA
			  group by CD_DIVISION
		     )   FF	ON	AC.점포코드 = FF.CD_DIVISION		   

         /*
			 LEFT OUTER JOIN (
               select CD_DIVISION,    sum(BRANCHEXPENSE) as BRANCHEXPENSE
			     from (
			          SELECT	(case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION 
							,		ISNULL(FI.BRANCHEXPENSE,0)	AS BRANCHEXPENSE
							FROM	IS_BRANCHEXPENSE				FI 
									LEFT OUTER JOIN 점포마스터	BR	ON	FI.CD_COMPANY = BR.점포코드  
							WHERE	FI.ACCYYMM =@ACCYYMM
							AND		FI.GB_EXPENSE = 'J01'
							--AND		FI.PAYCHASU = 1
							--2016.02.23
							AND		FI.PAYCHASU IN (1, 2)
							AND		FI.CD_COMPANY NOT IN ('0000000001','0000000010')
					  ) FFA
					  GROUP BY CD_DIVISION
				 )				FF	ON	AC.점포코드 = FF.CD_DIVISION	
			*/	  	 
				/*
			LEFT OUTER JOIN (
							SELECT	BR.직상점포코드			AS CD_DIVISION
							,		SUM(FI.BRANCHEXPENSE)	AS BRANCHEXPENSE
							FROM	IS_BRANCHEXPENSE				FI
									--LEFT OUTER JOIN 점포마스터	AC	ON	FI.CD_COMPANY = AC.점포코드 
									LEFT OUTER JOIN 점포마스터	BR	ON	FI.CD_COMPANY = BR.점포코드 

							WHERE	FI.ACCYYMM = @ACCYYMM
							AND		FI.GB_EXPENSE = 'J01'
							--AND		FI.PAYCHASU = 1
							--2016.02.23
							AND		FI.PAYCHASU IN (1, 2)
							AND		FI.CD_COMPANY NOT IN ('0000000001','0000000010')
							GROUP BY BR.직상점포코드
							)				FF	ON	DV.점포코드 = FF.CD_DIVISION
							 
            */
      	--분급
		 /*	LEFT OUTER JOIN (
							SELECT	BR.직상점포코드			AS CD_DIVISION
							,		SUM(DP.PAY_TOTAL)		AS DIV_PAY
							FROM	BR_DIVIEDPAY_TOTALAMOUNT		DP
									LEFT OUTER JOIN 점포마스터		BR	ON	DP.CD_BRANCH = BR.점포코드
							WHERE	DP.PAY_YYMM =  @APP_DATE
							GROUP BY BR.직상점포코드
							)				GG	ON	DV.점포코드 = GG.CD_DIVISION
         */
		  LEFT OUTER JOIN (
             SELECT CD_DIVISION, SUM(DIV_PAY) AS DIV_PAY
				    FROM (
                           SELECT	 (case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION
							,		 ISNULL(DP.PAY_TOTAL,0)		AS DIV_PAY
					 		FROM	BR_DIVIEDPAY_TOTALAMOUNT		DP(nolock)
									LEFT OUTER JOIN 점포마스터		BR(nolock)	ON	DP.CD_BRANCH = BR.점포코드
							WHERE	DP.PAY_YYMM =  @APP_DATE
                       ) GGA
					   GROUP BY CD_DIVISION
               )				GG	ON	AC.점포코드 = GG.CD_DIVISION

        --지사및지점 공제(1개월 이전 데이터 참조) 
	 	LEFT OUTER JOIN	(
		         SELECT CD_DIVISION,SUM(TOT_DEDUCT) AS TOT_DEDUCT
				   FROM (
							SELECT	(case when BR.지점합산여부 = 'T' then BR.직할점포코드 else BR.점포코드 end) AS CD_DIVISION 
							,		ISNULL(공제계,0)		AS TOT_DEDUCT
							FROM	지사공제_기본공제내역 TD(nolock)
							        LEFT OUTER JOIN 점포마스터		BR(nolock)	ON	TD.점포코드 = BR.점포코드 
							WHERE	TD.업적년월  = @PRE_MONTH
                        ) TDA
						GROUP BY CD_DIVISION 
				)	  HH	ON	AC.점포코드 = HH.CD_DIVISION

	-- GROUP BY SU.ACCYYMM, RG.점포코드, DV.점포코드, BR.점포코드,RG.점포명, DV.점포명, BR.점포명, SU.CD_COMPANY, SU.ISRCORPCD
	GROUP BY SU.ACCYYMM, AC.본부,AC.지사,AC.지점,AC.본부명,AC.지사명,AC.지점명,SU.CD_COMPANY, SU.ISRCORPCD
	-- RG.점포코드, DV.점포코드, BR.점포코드,RG.점포명, DV.점포명, BR.점포명,  
	ORDER BY SU.ACCYYMM, AC.본부,AC.지사,AC.지점  --RG.점포코드, DV.점포코드, BR.점포코드, SU.CD_COMPANY
	;
	 
    -- 리쿠르팅 수수료율 체크 추가 /////////////////////////////////////////////////////////////////////////////
	-- 점포규정관리에 의해 비율관리를 하나, 사고지사의 경우, 점포구분에 값이 없어서, 율을 가져오지 못함, (본점으로 되어있고)
	-- 그럴때, 해당소속의 본지점의 율을 가져와 반영한다. (장주임,이희정과장,11/4)
	 
		select a.CD_COMPANY, b.직상점포코드 into #tmp_rec
		  from #tmp a, 점포마스터 b where a.CD_COMPANY = b.점포코드 and isnull(b.점포구분,'') = '' --and isnull(b.직할점포코드,'') <> ''
		  -- 소속의 직할점포(본지점)찾기
		  select b.CD_COMPANY,a.점포코드 into #tmp_rec_직할점포
			from 점포마스터 a,  #tmp_rec b
		   where a.직상점포코드 =b.직상점포코드
			 and 직할여부 ='T' and 점포코드 <> b.CD_COMPANY
      
			-- 본지점의 리쿠르팅 수수료율 넣기 (없는 지점)
			select a.CD_COMPANY,b.RECR_RATE into #tmp_recRst
			 from #tmp_rec_직할점포 a, #tmp b where a.점포코드 = b.CD_COMPANY     
			-- 리쿠르팅 수수료율 업데이트 
			update b set RECR_RATE = a.RECR_RATE
			 from #tmp_recRst a, #tmp b where a.CD_COMPANY = b.CD_COMPANY
			 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////

	-- 순서매칭해서, 최종 출력.
    select a.*, b.순서3 from #tmp a, 점포마스터 b(nolock) where a.CD_COMPANY = b.점포코드 and a.CD_COMPANY NOT IN ('0000000001','0000000010') order by b.순서3
END
 
