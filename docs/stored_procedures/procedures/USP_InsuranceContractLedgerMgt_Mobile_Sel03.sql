


CREATE PROC [dbo].[USP_InsuranceContractLedgerMgt_Mobile_Sel03]
/*========================================================*/
-- 작성일	:	2012.10.31
-- 작성자	:	OH.J.S
-- 설명		:	일반보험 계약원장 조회(모바일용)
-- 변경이력	:	
-- EXEC USP_InsuranceContractLedgerMgt_Mobile_Sel03  '','','0000000286','','','','','','' ,'20120101','20121030','','0','99' ,'s','','D','','','admin'
-- SELECT * FROM IS_ORIGINCONTACT WHERE CD_COMPANY <> 'AAKG'
-- SELECT * FROM OG_DEPT
/*========================================================*/
 @CD_REGION				AS	NVARCHAR(10)
,@CD_DIVISION			AS	NVARCHAR(10)
,@CD_BRANCH				AS	NVARCHAR(10)
,@CD_TEAM				AS	NVARCHAR(10)

,@DELEGATEMPNO			AS	NVARCHAR(10)	-- 모집인코드
,@ORIGINEMPNO			AS	NVARCHAR(10)	-- 수금인코드
,@ISRCORPCD				AS	NVARCHAR(10)	-- 원수사코드

,@CONTACTORNM			AS	NVARCHAR(30)	-- 계약자이름
,@INSUREDNM				AS	NVARCHAR(30)	-- 피보험자

,@SYYMMDD				AS	NVARCHAR(8)		-- 보험시작일(FROM)
,@EYYMMDD				AS	NVARCHAR(8)		-- 보험시작일(TO)

,@CONTACTNO				AS  NVARCHAR(40)	-- 증권번호
,@S_DELAY				AS  SMALLINT		-- 연체시작
,@E_DELAY				AS  SMALLINT		-- 연체종료

,@RECEIVE_STS			AS	NVARCHAR(10)	-- 접수상태 (접수, 정산)
,@PAIDMETHOD			AS	NVARCHAR(10)	-- 납방(월납, 3월납, 6월납, 연납, 일시납) 
,@MGTEMP				AS	NVARCHAR(10)	-- 모집인 OR 계약관리자 조회 기준

,@CONTACTNO_OLD			AS  NVARCHAR(40)	-- (구)증권번호
,@NO_RES				AS  NVARCHAR(13)	-- 주민번호

,@ID_USER				AS	NVARCHAR(10)

AS

DECLARE @CD_DEPT		AS	NVARCHAR(10)
,		@CD_PROGRAM		AS	NVARCHAR(15)
;

BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;


IF @ID_USER = ''
BEGIN
	RAISERROR('잘못된 접속으로 조회하실 수 없습니다.',16,-1)             
	RETURN       
END

--접속로그
------------------------------------------------------------------------------//START
SELECT	@CD_DEPT = B.점포코드
FROM	GaSysII.DBO.SY_SYSUSER					A
		LEFT OUTER JOIN GaSysII.DBO.사원마스터	B	ON	A.NO_EMP = B.사원코드
WHERE	A.ID_USER = @ID_USER
;
SET @CD_PROGRAM = 'IS020208';	--
EXEC GaSysII.DBO.Usp_Common_PageInfoInsert @CD_PROGRAM, @CD_DEPT, 'MOBILE', @ID_USER;
------------------------------------------------------------------------------//END

--조직관련 추가된 로직
------------------------------------------------------------------------------//START
DECLARE @점포코드 varchar(10)=''
 
if ISNULL(@CD_TEAM,'') <> '' begin
   set @점포코드 = @CD_TEAM
end
else begin 
   if isnull(@CD_BRANCH,'') <> ''  
      set @점포코드 = @CD_BRANCH
   else begin
      if isnull(@CD_DIVISION,'') <> '' 
	     set @점포코드 = @CD_DIVISION
      else
	     set @점포코드 = @CD_REGION
   end
end

if isnull(@점포코드,'') ='' set @점포코드 ='0000000001'
------------------------------------------------------------------------------//END

	-- 장기/일반 계약
	SELECT	BR.본부명							AS NM_REGION	--지역
	,		BR.지사명							AS NM_DIVISION	--지사
	,		BR.지점명							AS NM_BRANCH	--지점
	,		BR.팀명						        AS NM_TEAM		--팀
	,		OC.정산사업장코드					AS CON_COMPANY	--계약회사
	
	,		OC.모집사용인코드                   AS JOINCODE			--모집인FP코드
	,		OC.모집사원코드                     AS DELEGATEMPNO		--모집인사원번호
	,		OC.모집_사원명                      AS DELEGATEMPNM		--모집인사원명								                
	,		OC.관리인사용인코드                 AS ORIGINJOINCODE	--계약관리자FP코드
	,		OC.관리사원코드                     AS ORIGINEMPNO		--계약관리자사원번호
	,		OC.관리_사원명                      AS ORIGINEMPNM		--계약관리자사원명
	,		OC.수금사용인코드                   AS RCVJOINCODE		--수금인FP코드
	,		OC.수금사원코드                     AS RCVEMPNO			--수금인사원번호
	,		OC.수금_사원명                      AS RCVEMPNM			--수금인사원명


	,		OC.증권번호                         AS CONTACTNO		--증권번호
	,		OC.구증권번호                       AS CONTRACTNO1_OLD	--(구)증권번호
	,		S3.NM_CODE							AS ISRCORPNM	    --원수사 코드

	,		OC.계약일자                         AS CONTACTDT		--보험시작일(계약일)
	,		OC.보험종기일자                     AS CONTACTENDDT		--보험종료일
	
	,		S1.NM_CODE							AS BOJONG_NAME	    --보종명
	,		IP.ISRPARTNM						AS PART_NAME	    --원수사별 상품군명
																    
	,		OC.상품코드                         AS GOODSCODE	    --상품코드
	,		OC.상품명                           AS INSURANCENM	    --상품명

	,		OC.납기명                           AS INSURTERM		--납입기간
	,		OC.보험기간                         AS ENDTERM			--만기기간
	,		OC.납입주기                         AS PAIDMETHOD		--납입방법
	,		OC.납기코드                         AS NAPCODE			--납기

	,		ISNULL(OC.보험가입금액, 0)		    AS INSURED_AMOUNT	--보험가입금액
	,		ISNULL(OC.실보험료, 0)			    AS INSURANCEFEE		--월보험료
	,		0	                        	    AS MODIFY_RATE		--수정률(신전산 사용X)  --ISNULL(OC.MODIFY_RATE, 0) * 100		AS MODIFY_RATE		--수정률
	,		ISNULL(OC.환산P_1차년도, 0)		    AS FIRSTYEARAMT		--초년도환산
	,		ISNULL(OC.환산P_2차년도, 0)		    AS SECONDYEARAMT	--2차년도환산
	,		ISNULL(OC.환산P_3차년도, 0)		    AS THIRDYEARAMT 	--3차년도환산
	,		ISNULL(OC.총환산P, 0)			    AS CONVERTFEE		--총환산(수정P)

	,		0                                   AS DC_INSURANCE		--자체성적(신전산 사용X)  --ISNULL(OC.DC_INSURANCE, 0)			AS DC_INSURANCE		--자체성적

	,		CASE WHEN ISDATE(OC.계약일자) = 1 
			THEN DATEDIFF(MM, OC.계약일자, GETDATE()) + 1 
			ELSE ''
			END									AS NEXTTIMES		--도래회차

	,		OC.최종납입회차                     AS LASTPAIDTIMES
									            
	,		OC.계약자고객번호                   AS NO_CUSTOMER		--계약자
	,		OC.계약자주민번호                   AS CONTACTORRES
	,		OC.계약자명                         AS CONTACTORNM
	,		OC.계약자전화번호                   AS C_TELNUM
	,		OC.계약자이메일                     AS C_EMAIL

	,		OC.은행명                 AS BANKNM
	,		OC.계좌번호               AS ACCOUNTNUM
	,		OC.예금주                 AS DEPOSITOR
	,		OC.예금주주민번호         AS DEPOSITORRES
	,		OC.이체일자               AS TRANSFERDAY

	,		OC.주피보험자명           AS INSUREDNM						--주피보험자				
	,		OC.주피보험자주민번호     AS INSUREDRES
	,		OC.주피보험자전화번호     AS I_TELNUM
	,		OC.주피보험자이메일       AS I_EMAIL

	--,		ISNULL(PM.LASTDATE, '')				AS LASTDATE				--전월최종입금일
	--,		ISNULL(PM.LASTMON, '')				AS LASTMON				--전월최종월도
    
	--,		ISNULL(OC.RECEIPTDT, '')			AS RECEIPTDT			--당월최종영수일
	--,		ISNULL(OC.LASTPAIDYYMM, '')			AS LASTPAIDYYMM			--납입월분(최종월도)
	--,		ISNULL(DM.LASTDATE, '')				AS RECEIPTDT			--당월최종입금일
	--,		ISNULL(DM.LASTMON, '')				AS LASTPAIDYYMM			--당월최종월도

    ,		ISNULL(OC.최종납입월도, '')			AS OC_LASTYYMM			--보유계약의 등록된 최종월도
	,		0				                    AS PAIDCOUNT			--납입회차(납입횟수)(신전산 사용X)   --ISNULL(OC.PAIDCOUNT, 0)				AS PAIDCOUNT			--납입회차(납입횟수)
	
	,		S2.NM_CODE							AS RECEIVE_STS
	,		RTRIM(LTRIM(
			ISNULL(OC.수금상태, '')
		+	' '
		+	ISNULL(OC.계약상태, '')
			))									AS CRT_STATUS	--계약상태							
	
	FROM	GaSysII.DBO.계약마스터2v										OC	WITH(NOLOCK)
	        LEFT OUTER JOIN GaSysII.DBO.F_ORG_TopDown_현시점(@점포코드) BR on  BR.점포코드 = CASE WHEN @MGTEMP = 'D' THEN OC.모집_점포코드 ELSE OC.관리_점포코드 END -- (CASE WHEN @ORIGINEMPNO = '' OR @ORIGINEMPNO = '%' THEN OC.모집_직상점포 ELSE OC.관리_직상점포 END )  
/*
			LEFT OUTER JOIN HU_PERSON				H1	WITH(NOLOCK)	ON	OC.ORIGINEMPNO = H1.NO_EMP
			LEFT OUTER JOIN HU_PERSON				H2	WITH(NOLOCK)	ON	OC.DELEGATEMPNO = H2.NO_EMP
			
			LEFT OUTER JOIN OG_BRANCH_TEAMGROUP		TG	WITH(NOLOCK)	ON	TG.BR_TEAMCODE = CASE @MGTEMP WHEN 'D' THEN H2.BR_TEAMCODE ELSE H1.BR_TEAMCODE END
			LEFT OUTER JOIN OG_DEPT					BR	WITH(NOLOCK)	ON	BR.CD_DEPT = CASE @MGTEMP WHEN 'D' THEN H2.CD_DEPT ELSE H1.CD_DEPT END
			LEFT OUTER JOIN OG_DEPT					DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
			LEFT OUTER JOIN OG_DEPT					RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
*/
			LEFT OUTER JOIN GaSysII.DBO.IS_ISRGOODSPART			IP	WITH(NOLOCK)	ON	OC.보험사코드 = IP.ISRCORPCD AND OC.상품군 = IP.ISRPARTCD
			
			LEFT OUTER JOIN	GaSysII.DBO.SY_HRCODE				S1	 WITH(NOLOCK)	ON	S1.CL_CODE = 'IS22' AND	OC.보종코드 = S1.CD_CODE
			LEFT OUTER JOIN	GaSysII.DBO.SY_HRCODE				S2	 WITH(NOLOCK)	ON	S2.CL_CODE = 'IS88' AND	OC.접수상태 = S2.CD_CODE
			LEFT OUTER JOIN	GaSysII.DBO.SY_HRCODE				S3	 WITH(NOLOCK)	ON	S3.CL_CODE = 'IS01' AND	OC.보험사코드 = S3.CD_CODE
 
			--LEFT OUTER JOIN	(
			--				SELECT	CONTACTNO
			--				,		SUM(DEPOSITFEE)	AS DEPOSITFEE
			--				,		MAX(LASTMON)	AS LASTMON
			--				,		MAX(LASTDATE)	AS LASTDATE
			--				FROM	IS_COLLECTLIST
			--				WHERE	1=1
			--				--AND		CONTACTNO = '8002216827'
			--				AND		LASTDATE  > CONVERT(VARCHAR(6),dateadd(month,-1,getdate()),112) +'01'
			--				AND		LASTMON  <> CONVERT(VARCHAR(6),getdate(),112)	
			--  				AND		ACCYYMM   = CONVERT(VARCHAR(6),getdate(),112)--CONVERT(VARCHAR(6),dateadd(month,-1,getdate()),112)
			--				GROUP BY CONTACTNO
			--				) LM
            --    ON   OC.CONTACTNO = LM.CONTACTNO

			--LEFT OUTER JOIN	(
			--				SELECT	CL.CONTACTNO
			--				,		MAX(CL.LASTMON)		AS LASTMON
			--				,		MAX(CL.LASTDATE)	AS LASTDATE
			--				FROM	IS_COLLECTLIST				CL	--WITH(INDEX=IX_IS_COLLECTLIST_3)
			--				WHERE	1=1
			--				AND		ISNULL(CL.DEPOSITFEE, 0) <> 0
			--				AND		ISNULL(CL.LASTDATE, '') <> ''
			--				AND		LEFT(CL.LASTDATE, 6)  = LEFT(CONVERT(NVARCHAR(6),GETDATE(),112), 6)
			--				GROUP BY CL.CONTACTNO
			--				) DM
   --             ON   OC.CONTACTNO = DM.CONTACTNO
 
			--LEFT OUTER JOIN	(
			--				SELECT	CL.CONTACTNO
			--				,		MAX(CL.LASTMON)		AS LASTMON
			--				,		MAX(CL.LASTDATE)	AS LASTDATE
			--				FROM	IS_COLLECTLIST				CL	--WITH(INDEX=IX_IS_COLLECTLIST_3)
			--				WHERE	1=1
			--				AND		ISNULL(CL.DEPOSITFEE, 0) <> 0
			--				AND		ISNULL(CL.LASTDATE, '') <> ''
			--				AND		LEFT(CL.LASTDATE, 6)  < LEFT(CONVERT(NVARCHAR(6),GETDATE(),112), 6)
			--				GROUP BY CL.CONTACTNO
			--				) PM
   --             ON   OC.CONTACTNO = PM.CONTACTNO

			--LEFT OUTER JOIN	(--연체체크용 마지막 최종월도
			--				SELECT	CL.CONTACTNO
			--				,		MAX(CL.LASTMON)		AS LASTMON
			--				,		MAX(CL.LASTDATE)	AS LASTDATE
			--				FROM	IS_COLLECTLIST				CL	--WITH(INDEX=IX_IS_COLLECTLIST_3)
			--				WHERE	1=1
			--				AND		ISNULL(CL.DEPOSITFEE, 0) <> 0
			--				AND		ISNULL(CL.LASTDATE, '') <> ''
			--				GROUP BY CL.CONTACTNO
			--				) LM
			--	ON   OC.CONTACTNO = LM.CONTACTNO

	WHERE	1 = 1
	AND		OC.보종코드 = '일반'

	/*
	AND		(CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE BR.CD_DEPT END)
		=	(CASE WHEN @CD_BRANCH = '' OR @CD_BRANCH = '%' THEN '1' ELSE @CD_BRANCH END) 

	AND		(CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE DV.CD_DEPT END)
		=	(CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END) 

	AND		(CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE RG.CD_DEPT END)
		=	(CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END) 

	AND		(CASE WHEN @CD_TEAM = '' OR @CD_TEAM = '%' THEN '1' ELSE TG.BR_TEAMCODE END)
		=	(CASE WHEN @CD_TEAM = '' OR @CD_TEAM = '%' THEN '1' ELSE @CD_TEAM END) 
    */

	AND		(CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE OC.증권번호 END ) 
		=	(CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE @CONTACTNO END ) 

	AND		(CASE WHEN @DELEGATEMPNO = '' OR @DELEGATEMPNO = '%' THEN '1' ELSE OC.모집사원코드 END ) 
		=	(CASE WHEN @DELEGATEMPNO = '' OR @DELEGATEMPNO = '%' THEN '1' ELSE @DELEGATEMPNO END ) 
	
	AND		(CASE WHEN @ORIGINEMPNO = '' OR @ORIGINEMPNO = '%' THEN '1' ELSE OC.관리사원코드 END ) 
		=	(CASE WHEN @ORIGINEMPNO = '' OR @ORIGINEMPNO = '%' THEN '1' ELSE @ORIGINEMPNO END ) 

	--AND		(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'	THEN '1'
	--														ELSE
	--																CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
	--																THEN LEFT(OC.ISRCORPCD, 4)
	--																ELSE OC.ISRCORPCD
	--																END
	--														END) 
	--	=	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'	THEN '1'
	--														ELSE
	--																CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
	--																THEN LEFT(@ISRCORPCD, 4)
	--																ELSE @ISRCORPCD
	--																END
	--														END)

	AND		ISNULL(OC.계약자명, '') LIKE @CONTACTORNM + '%'
	AND		ISNULL(OC.주피보험자명, '') LIKE @INSUREDNM + '%'

	AND		(CASE WHEN @SYYMMDD = '' OR @SYYMMDD = '%' THEN '1' ELSE OC.계약일자 END ) 
		>=	(CASE WHEN @SYYMMDD = '' OR @SYYMMDD = '%' THEN '1' ELSE @SYYMMDD END ) 

	AND		(CASE WHEN @EYYMMDD = '' OR @EYYMMDD = '%' THEN '1' ELSE OC.계약일자 END ) 
		<=	(CASE WHEN @EYYMMDD = '' OR @EYYMMDD = '%' THEN '1' ELSE @EYYMMDD END ) 

	-- 연체
	--AND		CASE WHEN ISDATE(LASTPAIDYYMM) = 1
	--		THEN
	--				CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, OC.LASTPAIDYYMM+'01', 120), GETDATE()) < 0
	--				THEN 0
	--				ELSE DATEDIFF(MONTH, CONVERT(DATETIME, OC.LASTPAIDYYMM+'01', 120), GETDATE())
	--				END
	--		ELSE
	--				DATEDIFF(MONTH, CONVERT(DATETIME, OC.CONTACTDT, 120), GETDATE())
	--		END
	--		BETWEEN @S_DELAY AND @E_DELAY
	--AND		CASE WHEN ISDATE(LM.LASTMON+'01') = 1
	--		THEN
	--				CASE WHEN DATEDIFF(MONTH, CONVERT(DATETIME, LM.LASTMON+'01', 120), GETDATE()) < 0
	--				THEN 0
	--				ELSE DATEDIFF(MONTH, CONVERT(DATETIME, LM.LASTMON+'01', 120), GETDATE())
	--				END
	--		ELSE
	--				DATEDIFF(MONTH, CONVERT(DATETIME, OC.CONTACTDT, 120), GETDATE())
	--		END
	--		BETWEEN @S_DELAY AND @E_DELAY

	AND		(CASE WHEN @PAIDMETHOD = '' OR @PAIDMETHOD = '%' THEN '1' ELSE OC.납입주기 END ) 
		=	(CASE WHEN @PAIDMETHOD = '' OR @PAIDMETHOD = '%' THEN '1' ELSE @PAIDMETHOD END ) 

	AND		(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE OC.접수상태 END ) 
		=	(CASE WHEN @RECEIVE_STS = '' OR @RECEIVE_STS = '%' THEN '1' ELSE @RECEIVE_STS END ) 

	AND		(CASE WHEN @CONTACTNO_OLD = '' THEN '1' ELSE OC.구증권번호 END ) 
		=	(CASE WHEN @CONTACTNO_OLD = '' THEN '1' ELSE @CONTACTNO_OLD END ) 

	AND		OC.계약자주민번호 LIKE @NO_RES + '%'

	AND		ISNULL(BR.점포코드,'') <> ''

	ORDER BY BR.순서1, OC.관리사원코드, OC.보험사코드, OC.계약일자 DESC
	;

END
