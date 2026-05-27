


CREATE PROC [dbo].[P_PayWithdrawPgm_조회]
/*========================================================*/
-- 작성일	:	2016.04.20
-- 작성자   :   IC,kim
-- 설명     :   수수료 출금등록 Ver2 - 조회
-- 변경이력	:	
-- EXEC P_PayWithdrawPgm_조회 '', '201612', '', '', '', '',''
/*========================================================*/
 @점포코드			AS	VARCHAR(10) 
,@ACCYYMM			AS	VARCHAR(6)
,@ISRCORPCD			AS	VARCHAR(10)
,@PAYCHASU			AS	VARCHAR(3)
,@CD_PAYTYPE		AS	VARCHAR(10)
,@CD_SENDTYPE		AS	VARCHAR(10)
,@출금일자			AS	VARCHAR(8)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

 
  -- select top 10 * from IS_ACCCOMPANY  -- CD_OUT_COMPANY 배출지사, GR_COMPANY 지사등급, SALES_YYMM 영업년월
  -- select top 10 * from 점포마스터 -- 도입점포코드 , 지사등급, ov개시년월
   
  -- update a set CD_OUT_COMPANY = b.점포코드 from IS_PAYINGOUT a, 점포마스터 b where a.CD_OUT_COMPANY = b.과거점포코드 
  -- (134481개 행이 영향을 받음)

  if (@점포코드 = '') set @점포코드 ='0000000001' -- 회사전체
  if (@출금일자 is null) set @출금일자=''
	--출금자료
	SELECT	BB.본부 			AS CD_REGION
	,		BB.지사	  		    AS CD_DIVISION
	,		BB.지점		    	AS CD_BRANCH
	,       BB.본부명			AS NM_REGION
	,		BB.지사명			AS NM_DIVISION
	,		BB.지점명			AS NM_BRANCH
	,		A.ACCYYMM
	,		A.CD_COMPANY
    ,		A.CD_OUT_COMPANY      -- 배출지사코드
	,       CASE WHEN A.CD_COMPANY = A.CD_OUT_COMPANY THEN '' ELSE (SELECT 점포명 FROM 점포마스터 WHERE 점포코드 = A.CD_OUT_COMPANY) END AS NM_OUT_COMPANY   -- 배출지사
	,		A.ISRCORPCD
	,		A.CD_PAYTYPE
	,		A.YN_SEND
	,		A.PAYCHASU
	,		A.SEQNO

	,		A.PAYINGOUTDT         -- 출금일자

	,		A.WIL_PAYMENT         -- 총수수료
	,		isnull(A.DIVIDEAMOUNT,0) as DIVIDEAMOUNT    -- 분할차감지급
	,		A.RETURNAMOUNT                              -- 수수료환수 

	,		ISNULL(A.CAPITALRATE, 0) * 100	AS CAPITALRATE           -- 비례경비1 - 비율
	,		A.CAPITALAMOUNT  as CAPITALAMOUNT      -- 비례경비1 - 비례경비금액  // 2016.10.11 지사조회용 추가...반영

	,		(ISNULL(A.CAPITALRATE, 0) * 100)+(ISNULL(A.PROPORRATE, 0) * 100)+(ISNULL(A.RECRUITRATE,0) * 100)+(ISNULL(A.RESERVERATE1,0) * 100)	AS JISA_비례경비1          -- 비례경비1+비례경비2+리쿠르트+위험충당금2 = 비율 : 지사입금현황
	,		(A.CAPITALAMOUNT + A.PROPORAMOUNT + A.RECRUITAMOUNT  + A.RESERVEAMOUNT1)                                                            AS JISA_비례경비금액1      -- 비례경비1+비례경비금액2+리쿠르트금액+위험충당금2 : 지사입금현황

	,		ISNULL(A.EXPENSERATE, 0) * 100		AS EXPENSERATE  
	,		A.EXPENSEAMOUNT                                     
	,		ISNULL(A.RESERVERATE, 0) * 100		AS RESERVERATE      -- 위험충당금I - 비율
	,		A.RESERVEAMOUNT                                         -- 위험충당금I - 금액

	,		(ISNULL(A.RESERVERATE, 0) * 100)		AS JISA_위험충당금1         -- 위험충당금I+2 - 비율 : 지사입금현황
	,		(A.RESERVEAMOUNT)                                   AS JISA_위험충당금금액1     -- 위험충당금I+2 - 금액 : 지사입금현황

	--2015.05.12
	,		ISNULL(A.EVAL_DOWNRATE, 0) * 100	AS EVAL_DOWNRATE    -- 점포평가비율(%)
	,		A.EVAL_DOWNAMOUNT                                       -- 점포평가반영 - 평가공제금액
	,		ISNULL(A.PROPORRATE, 0) * 100		AS PROPORRATE       -- 비례경비2 - 비율 
	,		A.PROPORAMOUNT                                          -- 비례경비2 - 금액
	
    ,       ISNULL(A.RECRUITRATE,0) * 100		AS RECRUITRATE      --리쿠르팅 비율 
    ,       A.RECRUITAMOUNT											--리쿠르트 금액

    ,       A.INTRODUCTION_OLD										--배출전도입금액
    ,       A.INTRODUCTION											--도입 - 리쿠르팅
    ,		A.DISCHARGE												--배출 - 리쿠르팅 
    ,       ISNULL(A.RESERVERATE1,0) * 100		AS RESERVERATE1     --위험 충당금 율(II)
    ,		A.RESERVEAMOUNT1										--위험 충당금(II) 

	--2013.11.05	
	,		ISNULL(A.TAXRATE, 0) * 100			AS TAXRATE
	,		A.TAXAMOUNT
	
	,		isnull(A.OPEREXPENSE,0) as OPEREXPENSE                   -- 기본경비
	,		A.SYSTEMEXPENSE               
	,		A.BRANCHEXPENSE                                          -- 지사경비이체

	,		A.ETC_DEMP1                                              -- 기타공제1
	,		A.ETC_DEMP2                                              -- 기타공제2

	,		ISNULL(A.LOANRATE, 0) * 100			AS LOANRATE
	,		A.LOANAMOUNT

	,		A.WAS_PAYMENT                                           -- 실지급액
    ,       ISNULL(A.PAYABLE,0)					AS PAYABLE			 

	,		A.CHECK_REC

	,		A.ACCOUNTNUM
	,		A.DEPOSITOR
	,		A.BANKNM
	,		A.BIGO
	,       A.MAMT AS mAmt
	,       isnull(dbo.UFN_GET_NMCODE('IS21', C.점포구분),'') 점포구분
	,       C.지사등급
  --  ,       ISNULL(AC.RECR_RATE, 0)				AS RECR_RATE	


  -- (-)금액 검증을 위해 표현 - 이희정과장요청...
/*
총수수료	+
분할차감	+
수수료환수	-
기본경비	-
비례경비1	-
위험충당금1	
점포평가반영	-
비례경비2	-
리쿠르팅수수료	-
위험충당금2	-
지사경비이체	-
기타공제1	-
세금	-
기타공제2	-
리쿠르팅(도입)	+
리쿠르팅(배출)	+
*/
/*   ,  case when ( A.WIL_PAYMENT + isnull(A.DIVIDEAMOUNT,0) 
          - A.RETURNAMOUNT - isnull(A.OPEREXPENSE,0) - A.CAPITALAMOUNT - A.RESERVEAMOUNT 
		  - A.EVAL_DOWNAMOUNT - A.PROPORAMOUNT - A.RECRUITAMOUNT - A.RESERVEAMOUNT1
		  - A.BRANCHEXPENSE - A.ETC_DEMP1 - A.TAXAMOUNT - A.ETC_DEMP2  
		  + A.INTRODUCTION	+ A.DISCHARGE	
		  ) < 0 
		  then
		  ( A.WIL_PAYMENT + isnull(A.DIVIDEAMOUNT,0) 
          - A.RETURNAMOUNT - isnull(A.OPEREXPENSE,0) - A.CAPITALAMOUNT - A.RESERVEAMOUNT 
		  - A.EVAL_DOWNAMOUNT - A.PROPORAMOUNT - A.RECRUITAMOUNT - A.RESERVEAMOUNT1
		  - A.BRANCHEXPENSE - A.ETC_DEMP1 - A.TAXAMOUNT - A.ETC_DEMP2  
		  + A.INTRODUCTION	+ A.DISCHARGE	
		  )
		  end as mAmt
	*/
	FROM	IS_PAYINGOUT	A(nolock)
			inner JOIN	F_ORG_TopDown(@점포코드) BB ON A.CD_COMPANY = BB.점포코드 --and BB.점포영업유무 ='T' --AND BB.화면표시여부 = 'T' --and @ACCYYMM between left(BB.시작일,6) and left(BB.종료일,6)
            left outer join 점포마스터 C(nolock) on A.CD_COMPANY = C.점포코드

	WHERE	A.ACCYYMM = @ACCYYMM
	and     A.ACCYYMM >= '201701'
	AND		(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE A.ISRCORPCD END)
		=	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)

	AND		(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE A.CD_PAYTYPE END)
		=	(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE @CD_PAYTYPE END)

	AND		(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE A.YN_SEND END)
		=	(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE @CD_SENDTYPE END)
    AND	    A.CD_COMPANY not in ('0000000001','0000000355')   -- 'AAAA' 회사전체	OOGA, 원베스트지점..(임시)로, 화면표시여부로 나중에 변경할것..  	
    --AND     RG.CD_DEPT != 'A000001'  
	AND		CASE WHEN CONVERT(INT, @PAYCHASU) = 0 THEN 1 ELSE CONVERT(INT, A.PAYCHASU) END = CASE WHEN CONVERT(INT, @PAYCHASU) = 0 THEN 1 ELSE CONVERT(INT, @PAYCHASU) END
	--AND		BR.YN_VIEW = 'T'
	AND		A.PAYINGOUTDT LIKE @출금일자 +'%'
	and     not (CD_PAYTYPE  in ('C','D') and (wil_payment = 0 and was_payment=0))
	ORDER BY A.ISRCORPCD,BB.순서3  --,  --, AC.순서2
	;
	 
END 

 

