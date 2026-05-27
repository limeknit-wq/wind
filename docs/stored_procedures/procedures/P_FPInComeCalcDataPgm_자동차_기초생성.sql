
/*************************************************************************************************************
-- 작성일	:	2017.01.07
-- 작성자	:	B.S.H
-- 설명		:	FP 정산자료 불러오기 - 자동차 정산대상 자료 생성

-- 변경이력	:	
--   기존 소스 PROC : EXEC	[USP_FAPremiumLongShortInsDataV5_CAR000_ROWDATA] '201310', '', '', '', 'ADMIN'
--   신전산 PROC    : EXEC	[P_FPInComeCalcDataPgm_자동차_기초생성] '201612', '0000000001', 0, 36, '20100101', '20170130', '05','ADMIN'

-- Drop Proc [P_FPInComeCalcDataPgm_자동차_기초생성]
**************************************************************************************************************/

-- select * from FAV5_PREMIUM_PAYDATA_CAR where ACCYYMM ='201612'
 
CREATE PROC [dbo].[P_FPInComeCalcDataPgm_자동차_기초생성]
 @업적년월        VARCHAR(6),
 @점포코드   	  VARCHAR(10) = '',  --작업할 점포(회사 : 0000000001)
 @시작회차		  SMALLINT,      
 @종료회차		  SMALLINT, 
 @계약시작일자	  VARCHAR(8),
 @계약종료일자	  VARCHAR(8),
 @작업구분	      VARCHAR(10),   --[FP수수료 정산자료(본사) 화면에서의 TAB 번호 사용] 00:전체, 01:신계약/유지, 02:환수, 03:부활, 04:일반/화재/일시납, 05:자동차, 06:엑셀자료 
 @작업자	      VARCHAR(10)	
AS
BEGIN 
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;


--회사전체 자료 생성 (※ 조직별로 생성하지 않음)
IF @점포코드 = '0000000001' SET @점포코드 = '';
    
	/************************************************************************
	                  0.수정금액 보존이 필요한 경우 활성화 (시작)
	--2015.10.22		임시주석(수정금액 보존이 필요한 경우 활성화)
	*************************************************************************/
	--임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (
	 ACCYYMM		NVARCHAR(6)
	,CD_BRANCH		NVARCHAR(10)
	,NO_EMP			NVARCHAR(10)
	,ISRCORPCD		NVARCHAR(10)
	,CONTACTNO		NVARCHAR(20)
	,CONTRACT_GB	NVARCHAR(10)
	,YN_TARGET		NVARCHAR(1)
	)
	--일시납건 임시 저장
	INSERT INTO #temp_table
	SELECT	PD.ACCYYMM
	,		PD.CD_BRANCH
	,		PD.NO_EMP
	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.CONTRACT_GB

	,		MIN(PD.YN_TARGET)
	FROM	FAV5_PREMIUM_PAYDATA_CAR	PD(nolock)
	WHERE	PD.ACCYYMM = @업적년월
	GROUP BY PD.ACCYYMM
	,		PD.CD_BRANCH
	,		PD.NO_EMP
	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.CONTRACT_GB
	;
	/************************************************************************
	                  0.수정금액 보존이 필요한 경우 활성화 (끝)
	*************************************************************************/
   
   -- 지사별 자동차 지급율 셋팅이 안된지사 자동처리 => 회사걸로 강제로 넣어준다 //////////////////////////////////////////////////////////// 
   select distinct 점포코드 into #tmp_점포코드 FROM	RAW_자동차	where 업적년월 = @업적년월
	
   declare @CUR_점포코드 as varchar(10) 		  
   DECLARE AA CURSOR FOR 

 
      select 점포코드 from #tmp_점포코드  
	      
      OPEN AA;
	     		  
	   	  FETCH AA INTO  @CUR_점포코드;
	     
				while @@fetch_status <> -1
				begin 
				   INSERT INTO FAV5_CAR_PAY_RATE_VER2
				SELECT	@CUR_점포코드
				,		ISRCORPCD
				,		CD_MULGUN
				,		CD_MULGUN_DTL
				,		PAY_RATE1
				,		PAY_RATE2
				,		BIGO
				,		@작업자
				,		GETDATE()
				,		@작업자
				,		GETDATE()
				FROM	FAV5_CAR_PAY_RATE_VER2 A
				WHERE	CD_DEPT =  '0000000001'  -- 회사코드걸로 강제로 넣어줌.
				  AND NOT EXISTS( SELECT 'X' FROM FAV5_CAR_PAY_RATE_VER2 WHERE ISRCORPCD= A.ISRCORPCD AND CD_DEPT = @CUR_점포코드) 

		   FETCH AA INTO  @CUR_점포코드;
	     
		end
	     
	close AA;
	deallocate AA;  
	--/////////////////////////////////////////////////////////////////////////////////
	
	/************************************************************************
	                     1.기자료 삭제 (시작)
    --회사전체 자료 생성 (※ 조직별로 생성하지 않음)
	*************************************************************************/
	DELETE	PD
	FROM	FAV5_PREMIUM_PAYDATA_CAR	PD
	WHERE	PD.ACCYYMM = @업적년월
	AND     PD.CD_BRANCH LIKE @점포코드+'%'	
	;
	/************************************************************************
	                     1.기자료 삭제 (끝)
	*************************************************************************/

	/************************************************************************
	                     2.자료 생성 (시작)
    --회사전체 자료 생성 (※ 조직별로 생성하지 않음)
	*************************************************************************/		
	--2-1.자동차 자료 임시 저장
	WITH CTE_FP_UPLOADDATA_PAY
	(	ACCYYMM
	,	CD_BRANCH
	,	NO_EMP
	,	ISRCORPCD
	,	CONTACTNO
	,	CONTRACT_GB
	,	YOUNGSU_DT
	,	NM_KORNAME
	,	JOIN_CODE
	
	,	PAIDTIMES
	,	CAR_NUMBER
	,	CONTRACTOR_NM
	,	INSURANTOR_NM
	,	P_JUMIN
	,	MON_PREMIUM
	
	,	MULGUN_GRADE
	,	INSURE_TYPE
	,	INSU_AREA
	,	GONGDONG
	,	JOB_GUBUN
	,	JABO_RECRUIT
	,	JABO_OVERRIDE
	,	ISR_RATE

	,	PAY_RATE
	,	PAY_CHARGE
	,	RST_RATE
	,	RST_CHARGE

	,	BRPAY_RATE
	,	BRPAY_CHARGE

	,	YN_TARGET

	,   RESP_AMT      -- 책임보험료
	,   NONRESP_AMT   -- 임의보험료
	,   YOUNGSU_GBN
	,   PAY_METHOD
	,   SAUP_GBN
	,   URANG_GBN

	,   JISAGONGJE_AMT  -- 지사공제액
	,   PROP_AMT        -- 비례수수료
	,   RST_AMT         -- 성과수수료
	,   SUTOT_AMT       -- 수수료합계
	)
	AS
		(
		SELECT	@업적년월			AS ACCYYMM
		,		RD.소속지점_관리인	AS CD_BRANCH
		,		HU.사원코드			AS NO_EMP
		,		REPLACE(RD.보험사코드, 'CAR', 'ISR')  AS ISRCORPCD
		,		RD.증권번호			AS CONTACTNO

		--,		CASE RD.T01_F14
		--		WHEN 'A' THEN 'C01'		--신규
		--		WHEN 'B' THEN 'C05'		--추징
		--		WHEN 'C' THEN 'C04'		--분납	-> 환급 C04_C07
		--		WHEN 'D' THEN 'C07'		--환급	-> 해지 C07_C06
		--		WHEN 'E' THEN 'C06'		--해지	-> 분납 C06_C04
		--		ELSE 'C01'
		--		END					AS CONTRACT_GB
		--2015.03.24
		,		CASE RD.영수유형코드
				WHEN 'A' THEN 'C01'		--신규
				WHEN 'B' THEN 'C05'		--추징
				WHEN 'C' THEN 'C07'		--환급 C07
				WHEN 'D' THEN 'C06'		--해지 C06
				WHEN 'E' THEN 'C04'		--분납 C04
				ELSE 'C01'
				END					 AS CONTRACT_GB
									 
		,		RD.영수일자			 AS YOUNGSU_DT
		,		HU.사원명  		     AS NM_KORNAME
		,		RD.보험종목			 AS JOIN_CODE
									 
		,		1					 AS PAIDTIMES
		,		RD.차량번호			 AS CAR_NUMBER
		,		ISNULL(RD.계약자,'') AS CONTRACTOR_NM   --,		CM.계약자    		AS CONTRACTOR_NM
		,		RD.피보험자			 AS INSURANTOR_NM
		,		''					 AS P_JUMIN
		,		RD.영수금액			 AS MON_PREMIUM
									 
		,		RD.물건명구분코드	 AS MULGUN_GRADE
		,		RD.보험종목			 AS INSURE_TYPE
		,		RD.인수구분			 AS INSU_AREA
		,		RD.물건구분			 AS GONGDONG
		,		case when RD.업무구분코드='B' then '본사' else '지사' end AS JOB_GUBUN
		,		0					 AS JABO_RECRUIT
		,		0					 AS JABO_OVERRIDE
		,		0					 AS ISR_RATE

		,		PT.PAY_RATE1		 AS PAY_RATE
		--,		RD.FP지급수수료I	 AS PAY_CHARGE
		,		RD.영수금액			 
			*	PT.PAY_RATE1		 AS PAY_CHARGE
		
		,		PT.PAY_RATE2		 AS RST_RATE
		,		RD.영수금액			 
			*	PT.PAY_RATE2		 AS RST_CHARGE
									 
		,		RD.지사지급율		 AS BRPAY_RATE
		,		RD.지사지급수수료	 AS BRPAY_CHARGE
									 
		,		'T'					 AS YN_TARGET	
		
		,       RD.책임보험료        AS RESP_AMT
		,       RD.임의보험료        AS NONRESP_AMT
		,       RD.영수유형          AS YOUNGSU_GBN
		,       RD.결제방법          AS PAY_METHOD
		--,       RD.집중관리계약      AS MANAGE_CONTACT
		,		RD.물건명구분코드      AS SAUP_GBN
		,		RD.물건명구분상세코드  AS URANG_GBN

		,       RD.지사공제액         AS JISAGONGJE_AMT
		,       RD.비례수수료         AS PROP_AMT
		,       RD.성과수수료         AS RST_AMT
		,       RD.수수료합계         AS SUTOT_AMT
			
	 FROM	RAW_자동차						RD(nolock) 
				--LEFT OUTER JOIN IS_CARCONTRACTINFO_M	CM	ON	RD.보험사코드 = CM.ISRCORPCD AND RD.증권번호 = CM.CONTACTNO

				LEFT OUTER JOIN FAV5_CAR_PAY_RATE_VER2	PT(nolock)	ON	RD.소속지점_관리인 = PT.CD_DEPT AND RD.보험사코드 = PT.ISRCORPCD AND RD.물건명구분코드 = PT.CD_MULGUN AND RD.물건명구분상세코드 = PT.CD_MULGUN_DTL
				
				LEFT OUTER JOIN 사원마스터				HU(nolock)	ON	RD.사원번호_관리인 = HU.사원코드
		WHERE	1=1
		AND		RD.업적년월 = @업적년월
		AND     RD.소속지점_관리인 LIKE @점포코드+'%'		
     )

	--2-2.자동차 자료 저장
	INSERT INTO FAV5_PREMIUM_PAYDATA_CAR
	(	ACCYYMM
	,	CD_BRANCH
	,	NO_EMP
	,	ISRCORPCD
	,	CONTACTNO
	,	CONTRACT_GB
	,	YOUNGSU_DT
	,	NM_KORNAME
	,	JOIN_CODE
	,	PAIDTIMES
	,	CAR_NUMBER
	,	CONTRACTOR_NM
	,	INSURANTOR_NM
	,	P_JUMIN
	,	MON_PREMIUM
	,	MULGUN_GRADE
	,	INSURE_TYPE
	,	INSU_AREA
	,	GONGDONG
	,	JOB_GUBUN
	,	JABO_RECRUIT
	,	JABO_OVERRIDE
	,	ISR_RATE

	,	PAY_RATE
	,	PAY_CHARGE
	,	RST_RATE
	,	RST_CHARGE

	,	BRPAY_RATE
	,	BRPAY_CHARGE

	,	YN_TARGET

	,   RESP_AMT      -- 책임보험료
	,   NONRESP_AMT   -- 임의보험료
	,   YOUNGSU_GBN   -- 영수구분
	,   PAY_METHOD    -- 결제방법
	,   SAUP_GBN      -- 사업자구분
	,   URANG_GBN     -- 우량구분

	,   JISAGONGJE_AMT  -- 지사공제액
	,   PROP_AMT        -- 비례수수료
	,   RST_AMT         -- 성과수수료
	,   SUTOT_AMT       -- 수수료합계

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	ACCYYMM
	,		CD_BRANCH
	,		NO_EMP
	,		ISRCORPCD
	,		CONTACTNO
	,		CONTRACT_GB
	,		YOUNGSU_DT
	,		NM_KORNAME
	,		JOIN_CODE
	,		PAIDTIMES
	,		CAR_NUMBER
	,		CONTRACTOR_NM
	,		INSURANTOR_NM
	,		REPLACE(P_JUMIN, '-', '')
	,		MON_PREMIUM
	,		MULGUN_GRADE
	,		INSURE_TYPE
	,		INSU_AREA
	,		GONGDONG
	,		JOB_GUBUN	
	,		JABO_RECRUIT
	,		JABO_OVERRIDE
	,		ISR_RATE

	,		isnull(PAY_RATE,0) PAY_RATE
	,		ISNULL(PAY_CHARGE,0) PAY_CHARGE
	,		ISNULL(RST_RATE,0) RST_RATE
	,		ISNULL(RST_CHARGE,0) RST_CHARGE

	,		ISNULL(BRPAY_RATE,0) BRPAY_RATE
	,		ISNULL(BRPAY_CHARGE,0) BRPAY_CHARGE
	
	,		YN_TARGET
	
	,       RESP_AMT      -- 책임보험료
	,       NONRESP_AMT   -- 임의보험료
	,       YOUNGSU_GBN
	,       PAY_METHOD
	,       SAUP_GBN
	,       URANG_GBN

	,       JISAGONGJE_AMT
	,       PROP_AMT
	,       RST_AMT
	,       SUTOT_AMT

	,		@작업자
	,		GETDATE()
	,		@작업자
	,		GETDATE()
	FROM	CTE_FP_UPLOADDATA_PAY
	;
	/************************************************************************
	                     2.자료 생성 (끝)
	*************************************************************************/		
	
	/************************************************************************
       3.기 생성된 것 중 대상제외 시킨건이 있는 경우 제외로 업데이트 (시작)
    --회사전체 집계임.
	*************************************************************************/
	--2015.10.22	
	UPDATE	PC
	SET		PC.YN_TARGET	= TT.YN_TARGET
	FROM	FAV5_PREMIUM_PAYDATA_CAR	PC
			INNER JOIN #temp_table		TT	
				ON	PC.ACCYYMM		= TT.ACCYYMM
				AND	PC.CD_BRANCH	= TT.CD_BRANCH
				AND	PC.NO_EMP		= TT.NO_EMP
				AND	PC.ISRCORPCD	= TT.ISRCORPCD
				AND	PC.CONTACTNO	= TT.CONTACTNO
				AND	PC.CONTRACT_GB	= TT.CONTRACT_GB

           --INNER JOIN  F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) B ON PC.CD_BRANCH = B.점포코드  --회사전체 집계이므로 해당 로직 제외
	WHERE	PC.ACCYYMM = @업적년월
	;
	/************************************************************************
       3.기 생성된 것 중 대상제외 시킨건이 있는 경우 제외로 업데이트 (끝)
	*************************************************************************/	
END

