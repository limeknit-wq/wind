 

CREATE PROC [dbo].[P_PayWithdrawPgm_출금등록_저장]
/*========================================================*/
-- 작성일	:	2016.04.25
-- 작성자   :   OH.J.S
-- 수정장   :   IC,KIM
-- 설명     :   수수료 출금등록 Ver2 - 저장
-- 변경이력	:	
/*========================================================*/
 @MOD				AS	NVARCHAR(1)    -- 처리구분
,@ACCYYMM			AS	NVARCHAR(6)    -- 업적년월
,@CD_COMPANY		AS	NVARCHAR(10)   -- 점포코드
,@ISRCORPCD			AS	NVARCHAR(10)   -- 보험사코드
,@CD_PAYTYPE		AS	NVARCHAR(10)   -- 지급성격 A:총수수료, B:지사시상, C:FP시상, D:지역시상 F:자동차
,@YN_SEND			AS	NVARCHAR(1)    -- 송금형태 : A:미송금,B:개별,C:일괄
,@PAYCHASU			AS	NVARCHAR(3)    -- 지급차수 : 1,2,3...
,@SEQNO				AS	NVARCHAR(10)   -- 일련번호

,@PAYINGOUTDT		AS	NVARCHAR(8)    -- 출금일자
,@CD_OUT_COMPANY	AS	NVARCHAR(50)   -- 배출지사

,@WIL_PAYMENT		AS	NUMERIC(18, 0) -- 총수수료
,@DIVIDEAMOUNT		AS	NUMERIC(18, 0) -- 분할차감/지급
,@RETURNAMOUNT		AS	NUMERIC(18, 0) -- 수수료환수
,@CAPITALRATE		AS	NUMERIC(10, 4) -- 비례경비율(I) : (본사운영경비(비례)비율)
,@CAPITALAMOUNT		AS	NUMERIC(18, 0) -- 비례경비금액(I)
,@EXPENSERATE		AS	NUMERIC(10, 4) -- 자본적립율
,@EXPENSEAMOUNT		AS	NUMERIC(18, 0) -- 자본적립금
,@RESERVERATE		AS	NUMERIC(10, 4) -- 위험충당율(I)
,@RESERVEAMOUNT		AS	NUMERIC(18, 0) -- 위험충담금(I)
,@EVAL_DOWNRATE		AS	NUMERIC(10, 4) -- 평가공제비율
,@EVAL_DOWNAMOUNT	AS	NUMERIC(18, 0) -- 평가공제금액
,@PROPORRATE		AS	NUMERIC(10, 4) -- 추가비례경비(II) 비율
,@PROPORAMOUNT		AS	NUMERIC(18, 0) -- 추가비례경비(II) 금액
,@RECRUITRATE		AS	NUMERIC(10, 4) -- 리쿠르팅수수료 비율
,@RECRUITAMOUNT		AS	NUMERIC(18, 0) -- 리쿠르팅수수료 금액
,@INTRODUCTION_OLD	AS	NUMERIC(18, 0) -- 도입_old
,@INTRODUCTION		AS	NUMERIC(18, 0) -- 도입지사 도입금액
,@DISCHARGE			AS	NUMERIC(18, 0) -- 배출지사 배출금액
,@RESERVERATE1		AS	NUMERIC(10, 4) -- 위험충당(II) 비율
,@RESERVEAMOUNT1	AS	NUMERIC(18, 0) -- 위험충당금(II)
,@TAXRATE			AS	NUMERIC(10, 4) -- 세금(원천징수 3.3%)
,@TAXAMOUNT			AS	NUMERIC(18, 0) -- 원천징수세금액
,@OPEREXPENSE		AS	NUMERIC(18, 0) -- 기본경비
,@SYSTEMEXPENSE		AS	NUMERIC(18, 0) -- 전산운영비
,@BRANCHEXPENSE		AS	NUMERIC(18, 0) -- 지사경비이체
,@ETC_DEMP1			AS	NUMERIC(18, 0) -- 기타공제1
,@ETC_DEMP2			AS	NUMERIC(18, 0) -- 기타공제2
,@LOANRATE			AS	NUMERIC(10, 4) -- 특별시책비율
,@LOANAMOUNT		AS	NUMERIC(18, 0) -- 특별시책비

,@WAS_PAYMENT		AS	NUMERIC(18, 0) -- 보낸돈(실지급액)
,@PAYABLE			AS	NUMERIC(18, 0) -- 실지급액

,@CHECK_REC			AS	NVARCHAR(1)    -- 송금확정여부...

,@ACCOUNTNUM		AS	NVARCHAR(100)  -- 계좌번호
,@DEPOSITOR			AS	NVARCHAR(30)   -- 예금자
,@BANKNM			AS	NVARCHAR(30)   -- 은행명
,@BIGO				AS	NVARCHAR(500)  -- 비고
,@mAmt              as  numeric(18,0)  -- (-)검증금액 표현을 위해 저장, -- 이희정과장 요청
,@NO_REGIST			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
    
	--set @SYSTEMEXPENSE = isnull(@SYSTEMEXPENSE,0)
	--set @PAYABLE = isnull(@PAYABLE,0)
	set @CHECK_REC = isnull(@CHECK_REC,'');
	 
  -- 6차 배출저장시...0 이면 PASS
  -- IF @PAYCHASU = '6' AND @WAS_PAYMENT = 0 goto RtnEnd; 

	IF @MOD = 'I'
	BEGIN 
	    --IF(@WIL_PAYMENT = 0 AND @WAS_PAYMENT = 0)
		--	BEGIN
		--		PRINT '총수수료,실지급액 = 0 임.'; 
		--	END
		--ELSE
	 	IF EXISTS	(
						SELECT	1
						FROM	IS_PAYINGOUT
						WHERE	SEQNO = @SEQNO
						)
				BEGIN
 
					UPDATE	IS_PAYINGOUT
					SET		ACCYYMM			= @ACCYYMM
					,		CD_COMPANY		= @CD_COMPANY
					,		ISRCORPCD		= @ISRCORPCD
					,		PAYCHASU		= @PAYCHASU
					,		CD_PAYTYPE		= @CD_PAYTYPE
					,		PAYINGOUTDT		= @PAYINGOUTDT
					,		CD_OUT_COMPANY	= @CD_OUT_COMPANY

					,		WIL_PAYMENT		= @WIL_PAYMENT

					,		DIVIDEAMOUNT	= @DIVIDEAMOUNT
					,		RETURNAMOUNT	= @RETURNAMOUNT
					
					,		CAPITALRATE		= ISNULL(@CAPITALRATE, 0) / 100
					,		CAPITALAMOUNT	= isnull(@CAPITALAMOUNT,0)
					,		EXPENSERATE		= ISNULL(@EXPENSERATE, 0) / 100
					,		EXPENSEAMOUNT	= ISNULL(@EXPENSEAMOUNT,0)
					,		RESERVERATE		= ISNULL(@RESERVERATE, 0) / 100
					,		RESERVEAMOUNT	= ISNULL(@RESERVEAMOUNT,0)
					,		PROPORRATE		= ISNULL(@PROPORRATE, 0) / 100
					,		PROPORAMOUNT	= ISNULL(@PROPORAMOUNT,0)
					,		RECRUITRATE     = ISNULL(@RECRUITRATE, 0) / 100			--리쿠르팅율 
					,		RECRUITAMOUNT   = isnull(@RECRUITAMOUNT,0)				--리쿠르팅금액
					,		INTRODUCTION_OLD= isnull(@INTRODUCTION_OLD,0)			--배출전도입금액
					,		INTRODUCTION    = isnull(@INTRODUCTION,0)				--도입
					,		DISCHARGE       = isnull(@DISCHARGE,0)					--배출
					,		RESERVERATE1    = ISNULL(@RESERVERATE1, 0) / 100		--위험충당 비율
					,		RESERVEAMOUNT1  = isnull(@RESERVEAMOUNT1,0)						--위험충당금액
					
					,		TAXRATE			= ISNULL(@TAXRATE, 0) / 100		--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE ISNULL(@TAXRATE, 0) / 100 END
					,		TAXAMOUNT		= @TAXAMOUNT					--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE @TAXAMOUNT END
					
					,		OPEREXPENSE		= ISNULL(@OPEREXPENSE,0)
					,		SYSTEMEXPENSE	= isnull(@SYSTEMEXPENSE,0)
					,		BRANCHEXPENSE	= @BRANCHEXPENSE

					,		ETC_DEMP1		= @ETC_DEMP1
					,		ETC_DEMP2		= @ETC_DEMP2

					,		LOANRATE		= ISNULL(@LOANRATE, 0) / 100
					,		LOANAMOUNT		= ISNULL(@LOANAMOUNT,0)

					,		EVAL_DOWNRATE	= ISNULL(@EVAL_DOWNRATE, 0) / 100
					,		EVAL_DOWNAMOUNT	= ISNULL(@EVAL_DOWNAMOUNT,0)

					,		WAS_PAYMENT		= @WAS_PAYMENT
					,		PAYABLE         = isnull(@PAYABLE,0)              --실지급액 

					,		YN_SEND			= @YN_SEND
					
					,		ACCOUNTNUM		= @ACCOUNTNUM
					,		DEPOSITOR		= @DEPOSITOR
					,		BANKNM			= @BANKNM
					,		BIGO			= @BIGO
					,       MAMT            = @mAmt

					,		NO_MODIFY		= @NO_REGIST
					,		DT_MODIFY		= GETDATE()
					 
		           WHERE	SEQNO =  @SEQNO



				   --EXEC P_CalcPayCheck_정산수수료송금전체크_자료생성 @ACCYYMM, 'ADMIN'

					;
				END
			ELSE
				BEGIN
					--신규 추가
					INSERT INTO IS_PAYINGOUT
								(	ACCYYMM
								,	CD_COMPANY
								,	ISRCORPCD
								,	PAYCHASU
								,	CD_PAYTYPE
								,	PAYINGOUTDT
								,	CD_OUT_COMPANY
								
								,	WIL_PAYMENT
								,	DIVIDEAMOUNT
								,	RETURNAMOUNT
								,	CAPITALRATE
								,	CAPITALAMOUNT
								,	EXPENSERATE
								,	EXPENSEAMOUNT
								,	RESERVERATE
								,	RESERVEAMOUNT
								,	PROPORRATE
								,	PROPORAMOUNT									
								,	RECRUITRATE
								,	RECRUITAMOUNT
								,	INTRODUCTION_OLD
								,	INTRODUCTION
								,	DISCHARGE
								,	RESERVERATE1
								,	RESERVEAMOUNT1
								,	TAXRATE
								,	TAXAMOUNT
								,	OPEREXPENSE
								,	SYSTEMEXPENSE
								,	BRANCHEXPENSE
								,	ETC_DEMP1
								,	ETC_DEMP2
								,	LOANRATE
								,	LOANAMOUNT
								,	EVAL_DOWNRATE
								,	EVAL_DOWNAMOUNT

								,	WAS_PAYMENT
								,	PAYABLE
								
								,	CHECK_REC
								,	YN_SEND
								
								,	ACCOUNTNUM
								,	DEPOSITOR
								,	BANKNM
								,	BIGO
								,   MAMT 

								,	NO_REGIST		 
								,	DT_REGIST		
								,	NO_MODIFY		 
								,	DT_MODIFY	  
								)
						VALUES	(	@ACCYYMM
								,	@CD_COMPANY
								,	@ISRCORPCD
								,	@PAYCHASU
								,	@CD_PAYTYPE
								,	@PAYINGOUTDT
								,	@CD_OUT_COMPANY
								
								,	@WIL_PAYMENT
								,	@DIVIDEAMOUNT
								,	@RETURNAMOUNT
								,	ISNULL(@CAPITALRATE, 0) / 100
								,	isnull(@CAPITALAMOUNT,0)
								,	ISNULL(@EXPENSERATE, 0) / 100
								,	ISNULL(@EXPENSEAMOUNT,0)
								,	ISNULL(@RESERVERATE, 0) / 100
								,	ISNULL(@RESERVEAMOUNT,0)
								,	ISNULL(@PROPORRATE, 0) / 100
								,	ISNULL(@PROPORAMOUNT,0)
								,	ISNULL(@RECRUITRATE, 0) / 100
								,	isnull(@RECRUITAMOUNT,0)
								,	isnull(@INTRODUCTION_OLD,0)
								,	isnull(@INTRODUCTION,0)
								,	isnull(@DISCHARGE,0)
								,	ISNULL(@RESERVERATE1, 0) / 100
								,	isnull(@RESERVEAMOUNT1,0)
								,	ISNULL(@TAXRATE, 0) / 100	--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE ISNULL(@TAXRATE, 0) / 100 END
								,	@TAXAMOUNT					--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE @TAXAMOUNT END
								,	ISNULL(@OPEREXPENSE,0)
								,	isnull(@SYSTEMEXPENSE,0)
								,	ISNULL(@BRANCHEXPENSE,0)
								,	@ETC_DEMP1
								,	@ETC_DEMP2
								,	ISNULL(@LOANRATE, 0) / 100
								,	ISNULL(@LOANAMOUNT,0)
								,	ISNULL(@EVAL_DOWNRATE, 0) / 100
								,	@EVAL_DOWNAMOUNT

								,	@WAS_PAYMENT
								,	isnull(@PAYABLE,0)
								
								,	@CHECK_REC
								,	CASE ISNULL(@YN_SEND, 'A') WHEN '' THEN 'A' ELSE @YN_SEND END
								
								,	@ACCOUNTNUM
								,	@DEPOSITOR
								,	@BANKNM
								,	@BIGO
								,   @mAmt

								,	@NO_REGIST
								,	GETDATE()   
								,	@NO_REGIST
								,	GETDATE()  
								)
					;

					--소득정산 지급총액 테이블의 송금처리 등록
					UPDATE	IS_INCOMETOTAL
					SET		SENDYN = 'T'

					,		NO_MODIFY	= @NO_REGIST
					,		DT_MODIFY	= GETDATE()
					WHERE	ACCYYMM = @ACCYYMM
					AND		CD_COMPANY = @CD_COMPANY
					AND		ISRCORPCD = @ISRCORPCD
					;

					--EXEC P_CalcPayCheck_정산수수료송금전체크_자료생성 @ACCYYMM, 'ADMIN'

				END
	END           
                                  
	ELSE IF @MOD = 'U'
	BEGIN

		--IF(@WIL_PAYMENT = 0 AND @WAS_PAYMENT = 0)
		--	BEGIN
		--		PRINT '';
		--	END
		--ELSE
			BEGIN
				UPDATE	IS_PAYINGOUT
				SET		ACCYYMM			= @ACCYYMM
				,		CD_COMPANY		= @CD_COMPANY
				,		ISRCORPCD		= @ISRCORPCD
				,		PAYCHASU		= @PAYCHASU
				,		CD_PAYTYPE		= @CD_PAYTYPE
				,		PAYINGOUTDT		= @PAYINGOUTDT
				,		CD_OUT_COMPANY	= @CD_OUT_COMPANY

				,		WIL_PAYMENT		= @WIL_PAYMENT

				,		DIVIDEAMOUNT	= @DIVIDEAMOUNT
				,		RETURNAMOUNT	= @RETURNAMOUNT
				
				,		CAPITALRATE		= ISNULL(@CAPITALRATE, 0) / 100
				,		CAPITALAMOUNT	= isnull(@CAPITALAMOUNT,0)
				,		EXPENSERATE		= ISNULL(@EXPENSERATE, 0) / 100
				,		EXPENSEAMOUNT	= ISNULL(@EXPENSEAMOUNT,0)
				,		RESERVERATE		= ISNULL(@RESERVERATE, 0) / 100
				,		RESERVEAMOUNT	= ISNULL(@RESERVEAMOUNT,0)
				,		PROPORRATE		= ISNULL(@PROPORRATE, 0) / 100
				,		PROPORAMOUNT	= ISNULL(@PROPORAMOUNT,0)
				,		RECRUITRATE     = ISNULL(@RECRUITRATE, 0) / 100			--리쿠르팅율 
				,		RECRUITAMOUNT   = isnull(@RECRUITAMOUNT,0)				--리쿠르팅금액
				,		INTRODUCTION_OLD= isnull(@INTRODUCTION_OLD,0)			--배출전도입금액
				,		INTRODUCTION    = isnull(@INTRODUCTION,0)				--도입
				,		DISCHARGE       = isnull(@DISCHARGE,0)					--배출
				,		RESERVERATE1    = ISNULL(@RESERVERATE1, 0) / 100		--위험충당 비율
				,		RESERVEAMOUNT1  = isnull(@RESERVEAMOUNT1,0)						--위험충당금액
				
				,		TAXRATE			= ISNULL(@TAXRATE, 0) / 100		--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE ISNULL(@TAXRATE, 0) / 100 END
				,		TAXAMOUNT		= @TAXAMOUNT					--CASE WHEN @WIL_PAYMENT < 0 THEN 0 ELSE @TAXAMOUNT END
				
				,		OPEREXPENSE		= ISNULL(@OPEREXPENSE,0)
				,		SYSTEMEXPENSE	= isnull(@SYSTEMEXPENSE,0)
				,		BRANCHEXPENSE	= ISNULL(@BRANCHEXPENSE,0)

				,		ETC_DEMP1		= @ETC_DEMP1
				,		ETC_DEMP2		= @ETC_DEMP2

				,		LOANRATE		= ISNULL(@LOANRATE, 0) / 100
				,		LOANAMOUNT		= ISNULL(@LOANAMOUNT,0)

				,		EVAL_DOWNRATE	= ISNULL(@EVAL_DOWNRATE, 0) / 100
				,		EVAL_DOWNAMOUNT	= @EVAL_DOWNAMOUNT

				,		WAS_PAYMENT		= @WAS_PAYMENT
				,		PAYABLE         = isnull(@PAYABLE,0)              --실지급액 

				,		YN_SEND			= @YN_SEND
				
				,		ACCOUNTNUM		= @ACCOUNTNUM
				,		DEPOSITOR		= @DEPOSITOR
				,		BANKNM			= @BANKNM
				,		BIGO			= @BIGO
				,       MAMT            = @mAmt

				,		NO_MODIFY		= @NO_REGIST
				,		DT_MODIFY		= GETDATE()
				WHERE	SEQNO = @SEQNO
				;
			END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		--삭제전 이력 등록
		INSERT INTO IS_PAYINGOUT_DEL
		(		ACCYYMM
		,		CD_COMPANY
		,		ISRCORPCD
		,		PAYCHASU
		,		CD_PAYTYPE
		
		,		NO_REGIST
		,		DT_REGIST
		)
		SELECT	ACCYYMM
		,		CD_COMPANY
		,		ISRCORPCD
		,		PAYCHASU
		,		CD_PAYTYPE
		
		,		@NO_REGIST
		,		GETDATE()
		FROM	IS_PAYINGOUT
		WHERE	SEQNO = @SEQNO
		;

		--삭제
		DELETE
		FROM	IS_PAYINGOUT
		WHERE	SEQNO = @SEQNO
		;
		
		--소득정산 지급총액 테이블의 송금처리 등록
		UPDATE	IS_INCOMETOTAL
		SET		SENDYN		= 'F'

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		WHERE	ACCYYMM = @ACCYYMM
		AND		CD_COMPANY = @CD_COMPANY
		AND		ISRCORPCD = @ISRCORPCD
		;
	END

   RtnEnd:		-- 끝내기.. 	

END
 

