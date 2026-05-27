 
CREATE PROC [dbo].[USP_InsuranceContractLedgerMgt_Mobile_Sel02]
/*========================================================*/
-- 작성일	:	2015.02.04
-- 작성자	:	OH.J.S
-- 설명		:	계약사항 조회 마스터(자동차) - 모집인 기준(모바일용)
-- 변경이력	:	
-- EXEC USP_InsuranceContractLedgerMgt_Mobile_Sel02 '','','0000000286',''    ,'','',''   ,'','' ,'20141201','20141231'   ,'','0','99'	,'S','','D',	'','','ADMIN'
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
SELECT	@CD_DEPT = B.CD_DEPT
FROM	SY_SYSUSER					A
		LEFT OUTER JOIN HU_PERSON	B	ON	A.NO_EMP = B.NO_EMP
WHERE	A.ID_USER = @ID_USER
;
SET @CD_PROGRAM = 'IS020208';	--
EXEC Usp_Common_PageInfoInsert @CD_PROGRAM, @CD_DEPT, 'MOBILE', @ID_USER;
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
 
if isnull(@점포코드,'') = '' set @점포코드 ='0000000001'
------------------------------------------------------------------------------//END

	-- 자동차
	SELECT	BR.본부명				AS NM_REGION	--지역
	,		BR.지사명				AS NM_DIVISION	--지사
	,		BR.지점명				AS NM_BRANCH	--지점
	,		BR.팀명    			    AS NM_TEAM		--팀
	
	,		H1.사원코드				AS DELEGATEMPNO	--모집인 코드
	,		H1.사원명			    AS DELEGATEMPNM	--모집인명
	,		H2.사원코드			    AS ORIGINEMPNO	--관리인 코드
	,		H2.사원명			    AS ORIGINEMPNM	--관리인명

	,		NR.보험사코드           AS ISRCORPCD
	,		S1.NM_CODE				AS ISRCORPNM
	,		NR.증권번호             AS CONTACTNO							--증권번호

	,		NR.보험료		        AS INSURANCEFEE
	,		NR.계약일자             AS DT_YOUNGSU
	,		''						AS STARTDT
	,		''						AS ENDDT
	,		NR.계약자               AS CONTACTORNM
	,		''						AS BOJONGNM
	,		NR.상품명			    AS INSURANCENM
	,		''						AS PAIDMETHOD
	,		NR.피보험자             AS PBO_NAME
	,		''						AS PBO_RRES
	,		''						AS PBO_TEL
	,		''						AS JOINCODE
	,		NR.차량번호			    AS CARNUM

	FROM	계약마스터_자동차  					    NR	WITH (NOLOCK)
			LEFT OUTER JOIN 사원마스터V				H1	WITH (NOLOCK)	ON	NR.모집사원코드 = H1.사원코드
			LEFT OUTER JOIN 사원마스터V				H2	WITH (NOLOCK)	ON	NR.관리사원코드 = H2.사원코드
			
			LEFT OUTER JOIN dbo.F_ORG_TopDown_현시점(@점포코드) BR on  BR.점포코드 = H2.점포코드

			/*
			LEFT OUTER JOIN OG_BRANCH_TEAMGROUP		TG	WITH(NOLOCK)	ON	H2.BR_TEAMCODE = TG.BR_TEAMCODE
			LEFT OUTER JOIN OG_DEPT					BR	WITH(NOLOCK)	ON	H2.CD_DEPT = BR.CD_DEPT
			LEFT OUTER JOIN OG_DEPT					DV	WITH(NOLOCK)	ON	BR.CD_DIVISION = DV.CD_DEPT
			LEFT OUTER JOIN OG_DEPT					RG	WITH(NOLOCK)	ON	DV.CD_DIVISION = RG.CD_DEPT
			*/

			LEFT OUTER JOIN SY_HRCODE				S1	WITH(NOLOCK)	ON	S1.CL_CODE = 'IS01' AND REPLACE(NR.보험사코드, 'CAR', 'ISR') = S1.CD_CODE

	WHERE	1=1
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

	AND		(CASE WHEN @CONTACTNO = '' OR @CONTACTNO ='%' THEN '1' ELSE NR.증권번호 END) 
		=	(CASE WHEN @CONTACTNO = '' OR @CONTACTNO ='%' THEN '1' ELSE @CONTACTNO END) 

	AND		(CASE WHEN @ORIGINEMPNO = '' OR @ORIGINEMPNO = '%' THEN '1' ELSE NR.모집사원코드 END) 
		=	(CASE WHEN @ORIGINEMPNO = '' OR @ORIGINEMPNO ='%' THEN '1' ELSE @ORIGINEMPNO END) 

	--AND		(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD ='%' THEN '1' ELSE NR.ISRCORPCD END) 
	--	=	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD ='%' THEN '1' ELSE @ISRCORPCD END) 
	AND		(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'	THEN '1'
															ELSE
																	CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
																	THEN LEFT(NR.보험사코드, 4)
																	ELSE NR.보험사코드
																	END
															END) 
		=	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'	THEN '1'
															ELSE
																	CASE WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
																	THEN LEFT(@ISRCORPCD, 4)
																	ELSE @ISRCORPCD
																	END
															END)

	AND		ISNULL(NR.계약자, '') LIKE @CONTACTORNM + '%'
	AND		ISNULL(NR.피보험자, '') LIKE @INSUREDNM + '%'

	AND		(CASE WHEN @SYYMMDD = '' OR @SYYMMDD ='%' THEN '1' ELSE NR.계약일자 END) 
		>=	(CASE WHEN @SYYMMDD = '' OR @SYYMMDD ='%' THEN '1' ELSE @SYYMMDD END) 

	AND		(CASE WHEN @EYYMMDD = '' OR @EYYMMDD ='%' THEN '1' ELSE NR.계약일자 END) 
		<=	(CASE WHEN @EYYMMDD = '' OR @EYYMMDD ='%' THEN '1' ELSE @EYYMMDD END) 

	ORDER BY BR.순서1, NR.보험사코드, NR.계약일자 DESC
	;

END


