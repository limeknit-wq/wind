

CREATE PROC [dbo].[P_FAPremiumSalaryRowRecordsV5_통합FP수수료정산결과건별조회]
/*========================================================*/
-- 작성일	:	2016.08.18
-- 작성자	:	BSPARK
-- 설명		:	통합 FP수수료 정산 결과 건별 리스트 V5
--
-- EXEC [P_FAPremiumSalaryRowRecordsV5_통합FP수수료정산결과건별조회] '201605', '', ''
-- EXEC [USP_FAPremiumSalaryRowRecordsV5_Sel01] '201509', '', '', '', '201188'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6)			--업적년월
,@점포코드			AS	NVARCHAR(10)
,@사원코드			AS	NVARCHAR(10)        --사원번호
AS

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

		DECLARE @본부코드 NVARCHAR(10)	=	'';
		DECLARE @지사코드 NVARCHAR(10)	=	'';
		DECLARE @지점코드 NVARCHAR(10)	=	'';
		DECLARE @점포레벨 NVARCHAR(1)	=	'';


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드;

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END;
 
 --************************  임시 테이블 생성 (시작)  ************************
CREATE TABLE #임시_건별(
ACCYYMM			NVARCHAR(6),
CD_DEPT			NVARCHAR(200),
NO_EMP			NVARCHAR(10),
NM_KORNAME		NVARCHAR(50),
ACCITEMCODE		NVARCHAR(10),
ACCITEMNAME		NVARCHAR(50),

ISRCORPCD		NVARCHAR(50),
CONTACTNO		NVARCHAR(20),
PAIDTIMES		SMALLINT,
NEXT_TIMES		SMALLINT,
CONTRACT_ST		NVARCHAR(10),
CONTACTORNM		NVARCHAR(50),
				
MON_PREMIUM		NUMERIC(18, 0),
PAY_CHARGE		NUMERIC(18, 0),
OR_PREMIUM		NUMERIC(18, 0),
				
REC_COUNT		SMALLINT,
ADT_PREMIUM		NUMERIC(18, 0),
K_RATE			NUMERIC(10, 4),
A_RATE			NUMERIC(10, 4),
K_PREMIUM		NUMERIC(18, 0),
BIGO			NVARCHAR(100),
				
NO_SORT1		INT DEFAULT 0,
NO_SORT2		INT DEFAULT 0,
NO_SORT3		NUMERIC(13,0) DEFAULT 0
)

CREATE TABLE #임시_인별(
ACCYYMM			NVARCHAR(6),
CD_DEPT			NVARCHAR(200),
NO_EMP			NVARCHAR(10),
NM_KORNAME		NVARCHAR(50),
ACCITEMCODE		NVARCHAR(10),
ACCITEMNAME		NVARCHAR(50),

ISRCORPCD		NVARCHAR(50),
CONTACTNO		NVARCHAR(20),
PAIDTIMES		SMALLINT,
NEXT_TIMES		SMALLINT,
CONTRACT_ST		NVARCHAR(10),
CONTACTORNM		NVARCHAR(50),
				
MON_PREMIUM		NUMERIC(18, 0),
PAY_CHARGE		NUMERIC(18, 0),
OR_PREMIUM		NUMERIC(18, 0),
				
REC_COUNT		SMALLINT,
ADT_PREMIUM		NUMERIC(18, 0),
K_RATE			NUMERIC(10, 4),
A_RATE			NUMERIC(10, 4),
K_PREMIUM		NUMERIC(18, 0),
BIGO			NVARCHAR(100),
DDT_YN			NVARCHAR(1),
				
NO_SORT1		INT DEFAULT 0,
NO_SORT2		INT DEFAULT 0,
NO_SORT3		NUMERIC(13,0) DEFAULT 0
)

CREATE TABLE #임시결과(
ACCYYMM			NVARCHAR(6),
CD_DEPT			NVARCHAR(200),
NO_EMP			NVARCHAR(10),
NM_KORNAME		NVARCHAR(50),
ACCITEMCODE		NVARCHAR(10),
ACCITEMNAME		NVARCHAR(50),

ISRCORPCD		NVARCHAR(50),
CONTACTNO		NVARCHAR(20),
PAIDTIMES		SMALLINT,
NEXT_TIMES		SMALLINT,
CONTRACT_ST		NVARCHAR(10),
CONTACTORNM		NVARCHAR(50),
				
MON_PREMIUM		NUMERIC(18, 0),
PAY_CHARGE		NUMERIC(18, 0),
OR_PREMIUM		NUMERIC(18, 0),
				
REC_COUNT		SMALLINT,
ADT_PREMIUM		NUMERIC(18, 0),
K_RATE			NUMERIC(10, 4),
A_RATE			NUMERIC(10, 4),
K_PREMIUM		NUMERIC(18, 0),
BIGO			NVARCHAR(100),
				
NO_SORT1		INT DEFAULT 0,
NO_SORT2		INT DEFAULT 0,
NO_SORT3		NUMERIC(13,0) DEFAULT 0
)
 --************************  임시 테이블 생성 (끝)  ************************
	
	/******************************************************************************************************
                    0. 건별 기초데이터 추출 (시작)
    ******************************************************************************************************/
	INSERT #임시_건별( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_BRANCH
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		S3.NM_CODE			AS ACCITEMNAME

	,		SY.NM_CODE			AS ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		S2.NM_CODE			AS CONTRACT_ST
	,		OC.계약자명			AS CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE		AS PAY_CHARGE
	,		0					AS OR_PREMIUM
	
	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM		AS ADT_PREMIUM
	,		PD.K_RATE			AS K_RATE
	,		PD.A_RATE			AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		PD.INSUR_AND_CAR	AS BIGO
	
	,		BR.순서1			AS NO_SORT1
	,		1					AS NO_SORT2
	,		SY.NO_SORT			AS NO_SORT3
	
	FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_#임시_건별)
			LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

			LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

			LEFT OUTER JOIN 점포마스터			BR	WITH(NOLOCK)	ON	PD.CD_BRANCH = BR.점포코드
			LEFT OUTER JOIN 점포마스터			DV	WITH(NOLOCK)	ON	BR.직상점포코드 = DV.점포코드
			LEFT OUTER JOIN 점포마스터			RG	WITH(NOLOCK)	ON	DV.직상점포코드 = RG.점포코드

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.YN_TARGET = 'T'
	AND		(len(@사원코드)=0 OR PD.NO_EMP = @사원코드)
	AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)	
	AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	/******************************************************************************************************
                    0. 건별 기초데이터 추출 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    0. 인별 기초데이터 추출 (시작)
    ******************************************************************************************************/
	INSERT #임시_인별( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, DDT_YN, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_BRANCH
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTRACT_LIST	AS CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_AMOUNT		AS PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.CVT_AMOUNT		AS ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	,		DDT_YN
	
	,		BR.순서1			AS NO_SORT1
	,		2					AS NO_SORT2
	,		90					AS NO_SORT3
	
	FROM	FAV5_PREMIUM_ACCITEM_RESULT		PD	WITH(NOLOCK)	
			LEFT OUTER JOIN 점포마스터			BR	ON	PD.CD_BRANCH = BR.점포코드
			LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드
			LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.USE_YN = 'T'
	AND		(len(@사원코드)=0 OR PD.NO_EMP = @사원코드)
	AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)	
	AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

	/******************************************************************************************************
                    0. 인별 기초데이터 추출 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                    1. 모집수수료 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	--모집
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE
	,		ISNULL(SP.PAY_CHARGE, 0)	AS OR_PREMIUM	--성과수수료(건별) 표현
	
	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM		AS ADT_PREMIUM
	,		PD.K_RATE			AS K_RATE
	,		PD.A_RATE			AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		PD.BIGO				AS BIGO
	
	,		PD.NO_SORT1			AS NO_SORT1
	,		1					AS NO_SORT2
	,		PD.NO_SORT3			AS NO_SORT3
	
	FROM	#임시_건별							PD
			LEFT OUTER JOIN (
							SELECT	ACCYYMM
							,		CD_DEPT
							,		NO_EMP
							,		CONTACTNO
							,		PAIDTIMES
							,		SUM(PAY_CHARGE)		AS PAY_CHARGE

							FROM	#임시_건별
							WHERE	ACCYYMM = @업적년월
							AND		ACCITEMCODE IN ('F0201','F0202','F0204','F0208','F0104')
							GROUP BY ACCYYMM, CD_DEPT, NO_EMP, CONTACTNO, PAIDTIMES
							)					SP	ON	PD.ACCYYMM = SP.ACCYYMM
													AND	PD.CD_DEPT = SP.CD_DEPT
													AND	PD.NO_EMP = SP.NO_EMP
													AND	PD.CONTACTNO = SP.CONTACTNO
													AND	PD.PAIDTIMES = SP.PAIDTIMES

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0101'

   /******************************************************************************************************
                    1. 모집수수료 (끝)
    ******************************************************************************************************/

   /******************************************************************************************************
                    2. 생보성과 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		'생보사'			AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1			AS NO_SORT1
	,		2					AS NO_SORT2
	,		90					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
    /******************************************************************************************************
                    2. 생보성과 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    3. 손보성과 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		'손보사'			AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		91					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0202'

    /******************************************************************************************************
                    3. 손보성과 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    4. 생손보성과 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		'생손보'			AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		92					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0204'
	
	/******************************************************************************************************
                    4. 생손보성과 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    5. 표준FP수수료 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		'표준FP'			AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		93					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0208'
	
	/******************************************************************************************************
                    5. 표준FP수수료 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    6. 성과수수료(건별) (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		92					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0104'
	
	/******************************************************************************************************
                    6. 성과수수료(건별) (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    7. 선지급수수료(건별) (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		92					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0105'
	
	/******************************************************************************************************
                    7. 선지급수수료(건별) (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    8. 추가성과 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		CASE PD.DDT_YN
			WHEN 'T' THEN '공제'
			WHEN 'F' THEN '소득'
			END					AS CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		0					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		93					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		LEFT(PD.ACCITEMCODE, 3) IN ('F98','F99')
	
	/******************************************************************************************************
                    8. 추가성과 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    9. 분기환산우수 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		94					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0203'
	
	/******************************************************************************************************
                    8. 추가성과 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    9. (생손보)팀장 OVER RIDE (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		95					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0205'
	
	/******************************************************************************************************
                    9. (생손보)팀장 OVER RIDE (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    10. (생보)팀장 OVER RIDE (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		95					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0206'

	/******************************************************************************************************
                    9. (생손보)팀장 OVER RIDE (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    10. (생보)팀장 OVER RIDE (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		95					AS NO_SORT3
	
	FROM	#임시_인별		PD

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0207'

	/******************************************************************************************************
                    10. (생보)팀장 OVER RIDE (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    11. 신인 정착지원 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		96					AS NO_SORT3
	
	FROM	#임시_인별		PD

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F4001'

	/******************************************************************************************************
                    11. 신인 정착지원 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    12. 도입수수료 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		1					AS PAIDTIMES
	,		1					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		3					AS NO_SORT2
	,		97					AS NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F4002'

	/******************************************************************************************************
                    12. 도입수수료 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    13. 계약관리 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		PD.K_RATE
	,		PD.A_RATE
	,		PD.K_PREMIUM
	,		PD.BIGO
	
	,		PD.NO_SORT1
	,		4					AS NO_SORT2
	,		PD.NO_SORT3
	
	FROM	#임시_건별		PD

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F0102','F0103')

	/******************************************************************************************************
                    13. 계약관리 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    14. 화재/일반 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		PD.K_RATE
	,		PD.A_RATE
	,		PD.K_PREMIUM
	,		PD.BIGO
	
	,		PD.NO_SORT1
	,		5					AS NO_SORT2
	,		PD.NO_SORT3

	FROM	#임시_건별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE = 'F0301'
	
	/******************************************************************************************************
                    14. 화재/일반 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    15. 자동차 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		PD.K_RATE
	,		PD.A_RATE
	,		PD.K_PREMIUM
	,		PD.BIGO
	
	,		PD.NO_SORT1
	,		6					AS NO_SORT2
	,		PD.NO_SORT3

	FROM	#임시_건별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F0401','F0402','F0403')
	
	/******************************************************************************************************
                    15. 화재/일반 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    16. 환수 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		-PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		PD.K_RATE
	,		PD.A_RATE
	,		PD.K_PREMIUM
	,		PD.BIGO
	
	,		PD.NO_SORT1
	,		7					AS NO_SORT2
	,		PD.NO_SORT3
	
	FROM	#임시_건별		PD

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F3001','F3002')

	/******************************************************************************************************
                    16. 환수 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    17. 환수 생손보성과/생보성과/손보성과/화재/일반/성과/선지급/팀장OR/표준FP (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		CASE PD.ACCITEMCODE
			WHEN 'F3003' THEN '생보'
			WHEN 'F3004' THEN '손보'
			WHEN 'F3005' THEN '화재/일반'
			WHEN 'F3007' THEN '생손보'
			WHEN 'F3008' THEN '성과'
			WHEN 'F3009' THEN '선지급'
			WHEN 'F3010' THEN '생손보'
			WHEN 'F3011' THEN '생보'
			WHEN 'F3012' THEN '손보'
			WHEN 'F3015' THEN '표준FP'
			END					AS ISRCORPCD
	,		PD.CONTACTNO
	,		0					AS PAIDTIMES
	,		0					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		-PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		8					AS NO_SORT2
	,		PD.NO_SORT3
	
	FROM	#임시_인별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F3003','F3004','F3005','F3007','F3008','F3009','F3010','F3011','F3012','F3015')

	/******************************************************************************************************
                    17. 환수 생손보성과/생보성과/손보성과/화재/일반/성과/선지급/팀장OR/표준FP (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    18. 자동차 비례환수, 성과환수, 자동차환수 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		''					AS ISRCORPCD
	,		PD.CONTACTNO
	,		0					AS PAIDTIMES
	,		0					AS NEXT_TIMES
	,		''					AS CONTRACT_ST
	,		''					AS CONTACTORNM
	
	,		0					AS MON_PREMIUM
	,		-PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		PD.REC_COUNT		AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		0					AS K_RATE
	,		0					AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		''					AS BIGO
	
	,		PD.NO_SORT1
	,		9					AS NO_SORT2
	,		PD.NO_SORT3
	
	FROM	#임시_인별		PD

	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F3013','F3014','F3016')

	/******************************************************************************************************
                    18. 자동차 비례환수, 성과환수, 자동차환수 (끝)
    ******************************************************************************************************/

	/******************************************************************************************************
                    19. 부활 (시작)
    ******************************************************************************************************/
	INSERT #임시결과( ACCYYMM, CD_DEPT, NO_EMP, NM_KORNAME, ACCITEMCODE, ACCITEMNAME, ISRCORPCD, CONTACTNO
				 ,PAIDTIMES, NEXT_TIMES, CONTRACT_ST, CONTACTORNM, MON_PREMIUM, PAY_CHARGE, OR_PREMIUM
				 ,REC_COUNT, ADT_PREMIUM, K_RATE, A_RATE, K_PREMIUM, BIGO, NO_SORT1, NO_SORT2, NO_SORT3 )
	SELECT	PD.ACCYYMM
	,		PD.CD_DEPT
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		PD.ACCITEMNAME

	,		PD.ISRCORPCD
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		PD.CONTRACT_ST
	,		PD.CONTACTORNM

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE
	,		0					AS OR_PREMIUM

	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM
	,		PD.K_RATE
	,		PD.A_RATE
	,		PD.K_PREMIUM
	,		PD.BIGO
	
	,		PD.NO_SORT1
	,		9					AS NO_SORT2
	,		PD.NO_SORT3
	
	FROM	#임시_건별		PD
	WHERE	PD.ACCYYMM = @업적년월
	AND		PD.ACCITEMCODE IN ('F2001','F2002')

	/******************************************************************************************************
                    19. 부활 (끝)
    ******************************************************************************************************/
			
	--최종쿼리
	SELECT	AA.CD_DEPT		AS NM_BRANCH
	,		AA.NO_EMP
	,		AA.NM_KORNAME
	,		AA.ACCITEMCODE
	,		AA.ACCITEMNAME
	
	,		AA.ISRCORPCD
	,		AA.CONTACTNO
	,		AA.PAIDTIMES
	,		AA.NEXT_TIMES
	,		AA.CONTRACT_ST
	,		AA.CONTACTORNM
	
	,		AA.MON_PREMIUM
	,		AA.PAY_CHARGE
	,		AA.OR_PREMIUM

	,		AA.REC_COUNT
	,		AA.ADT_PREMIUM
	,		AA.K_RATE
	,		AA.A_RATE
	,		AA.K_PREMIUM
	,		AA.BIGO
	
	,		AA.NO_SORT1
	,		AA.NO_SORT2
	,		AA.NO_SORT3
	,		AA.ROW_TYPE
	
	FROM	(	
			-- 인별 SUM
			SELECT	CT.CD_DEPT
			,		CT.NO_EMP
			,		CT.NM_KORNAME

			,		NO_SORT1	= MIN(CT.NO_SORT1)
			,		NO_SORT2	= MIN(CT.NO_SORT2)
			,		NO_SORT3	= MIN(CT.NO_SORT3)
			,		ROW_TYPE	= '1'

			--
			,		ACCITEMCODE = ''
			,		ACCITEMNAME = ''
			--
			,		ISRCORPCD	= ''
			,		CONTACTNO	= ''
			,		PAIDTIMES	= 0
			,		NEXT_TIMES	= 0
			,		CONTRACT_ST	= ''
			,		CONTACTORNM	= ''
			--
			,		MON_PREMIUM = SUM(CT.MON_PREMIUM)
			,		PAY_CHARGE	= SUM(CT.PAY_CHARGE)
			,		OR_PREMIUM	= SUM(CT.OR_PREMIUM)

			,		REC_COUNT	= SUM(CT.REC_COUNT)
			,		ADT_PREMIUM	= SUM(CT.ADT_PREMIUM)
			,		K_RATE		= 0
			,		A_RATE		= 0
			,		K_PREMIUM	= SUM(CT.K_PREMIUM)
			,		BIGO		= ''
			
			FROM	#임시_건별 CT
			GROUP BY CT.CD_DEPT, CT.NO_EMP, CT.NM_KORNAME

			UNION ALL
			--건별
			SELECT	CT.CD_DEPT
			,		CT.NO_EMP
			,		CT.NM_KORNAME

			,		CT.NO_SORT1
			,		CT.NO_SORT2
			,		CT.NO_SORT3
			,		CT.ACCITEMCODE	AS ROW_TYPE

			--
			,		CT.ACCITEMCODE
			,		CT.ACCITEMNAME
			--
			,		CT.ISRCORPCD
			,		CT.CONTACTNO
			,		CT.PAIDTIMES
			,		CT.NEXT_TIMES
			,		CT.CONTRACT_ST
			,		CT.CONTACTORNM
			--
			,		CT.MON_PREMIUM
			,		CT.PAY_CHARGE
			,		CT.OR_PREMIUM
			
			,		CT.REC_COUNT
			,		CT.ADT_PREMIUM
			,		CT.K_RATE
			,		CT.A_RATE
			,		CT.K_PREMIUM
			,		CT.BIGO
			
			FROM	#임시_건별 CT
			
			) AA
	ORDER BY AA.NO_SORT1 ASC, AA.NO_EMP ASC, AA.NO_SORT2 ASC, AA.ACCITEMCODE ASC, AA.NO_SORT3 ASC, AA.PAIDTIMES	--, AA.ROW_TYPE ASC, , 
	;
		
END

