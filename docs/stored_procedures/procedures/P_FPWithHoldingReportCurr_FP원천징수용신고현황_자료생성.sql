-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.04
-- Description:	FP원천징수 신고

-- TAMS 프로시저 [USP_FAPremiumSecondeCalculateV5_Batch01]
--   P_FPWithHoldingReportCurr_FP원천징수용신고현황_자료생성  '201601','0000000001','admin' 
--  select * from IS_WITHHOLDINGFILE where ACCYYMM ='201601' and no_modify='admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingReportCurr_FP원천징수용신고현황_자료생성]
  @업적년월			AS NVARCHAR(6)
, @점포코드			AS NVARCHAR(10)

, @등록사원코드		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	


    --임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#tmp_위험충당금' AND type = 'U')
		CREATE TABLE #tmp_위험충당금 (  -- DROP TABLE #tmp_위험충당금 
			 CD_COMPANY		NVARCHAR(10)
			,NO_EMP			NVARCHAR(10) 
			,RISKSUF_AMOUNT NUMERIC(18, 0)  -- 위험충당금  2016.08.24 추가. 
			--,RISKSUF_SACODE NVARCHAR(10)    -- 위험충당금 - 협회등록점포장코드
		)
	 
	 -- 위험충당금 추출... 2016.08.24 KIC 추가..
	 INSERT INTO  #tmp_위험충당금
	 SELECT A.CD_COMPANY 점포코드, 
	        MAX(B.협회등록지점장코드) 협회등록지점장코드 ,
			SUM(ISNULL(A.RESERVEAMOUNT,0)) + SUM(ISNULL(A.RESERVEAMOUNT1,0)) AS 위험충당금 	   
	   FROM IS_PAYINGOUT A
			INNER JOIN 점포마스터 B ON A.CD_COMPANY = B.점포코드 
			INNER JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON A.CD_COMPANY = CD.점포코드
	  WHERE ACCYYMM = @업적년월
		AND CD_COMPANY <> '0000000001'  
	  GROUP BY CD_COMPANY 
	    

  
	 -- 있으면 업데이트
	/*		UPDATE	A
			SET	RISKSUF_AMOUNT      = B.RISKSUF_AMOUNT , -- 위험충당금 , 
				FIX_AMOUNT          = FIX_AMOUNT + B.RISKSUF_AMOUNT   -- 확정금액
			FROM	IS_WITHHOLDINGFILE A
					INNER JOIN #tmp_위험충당금 B	ON	A.ACCYYMM = @업적년월 AND A.CD_COMPANY = B.CD_COMPANY AND A.NO_EMP = B.NO_EMP
			where ACCYYMM = @업적년월
			;
			*/
	-- END

	-- 기자료 삭제,  위험충당금만....
    delete IS_WITHHOLDINGFILE where ACCYYMM = @업적년월 and RISKSUF_AMOUNT <> 0
	
     
 -- 기존 수수료 자료가 없는 사원거 위험충당금만 신규등록. 2016.08.24 KIC 추가. //////////////////////////////////////////////////
 
	INSERT INTO	IS_WITHHOLDINGFILE
			(
  ACCYYMM
, CD_COMPANY 
, NM_REGISTER
, CD_BRANCH
, NM_BRANCH
, NO_EMP
, NM_EMP
, NO_RES
, ADDRESS
, TOTALAMT
, FIX_AMOUNT
, RISKSUF_AMOUNT
, ISR101AMT, ISR102AMT, ISR103AMT, ISR104AMT, ISR105AMT, ISR106AMT, ISR107AMT, ISR108AMT, ISR109AMT, ISR110AMT, ISR111AMT, ISR112AMT, ISR113AMT, ISR114AMT, ISR115AMT, ISR116AMT
, ISR201AMT, ISR202AMT, ISR203AMT, ISR204AMT, ISR205AMT, ISR206AMT, ISR207AMT, ISR208AMT, ISR209AMT, ISR210AMT, ISR211AMT
, CARAMT, ISR997AMT
, ETC_MEMO
, NO_REGIST
, DT_REGIST
, NO_MODIFY
, DT_MODIFY
			)
	  SELECT @업적년월,A.CD_COMPANY,B.지점명,A.CD_COMPANY, B.지점명,A.NO_EMP,B.사원명,B.주민번호,B.현주소1+' '+B.현주소2,
	         0,RISKSUF_AMOUNT as fix_amt,RISKSUF_AMOUNT,
			 0,0,0,0,0,0,0,0,0,0,
			 0,0,0,0,0,0,0,0,0,0,
			 0,0,0,0,0,0,0,0,0,
			 '위험충당금일괄생성'
			 ,      @등록사원코드
			 ,		GETDATE()
			 ,		@등록사원코드
			 ,		GETDATE()
	    FROM #tmp_위험충당금 A 
	         INNER JOIN 사원마스터v B ON A.NO_EMP = B.사원코드
	   WHERE NOT EXISTS(SELECT 'X' FROM IS_WITHHOLDINGFILE WHERE ACCYYMM = @업적년월 AND NO_EMP = A.NO_EMP and RISKSUF_AMOUNT <> 0)
	  


	
END 
