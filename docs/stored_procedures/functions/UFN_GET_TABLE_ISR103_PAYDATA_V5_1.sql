-- Type: SQL_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_TABLE_ISR103_PAYDATA_V5_1]
/*========================================================*/
-- 작성일	:	2017.03.22
-- 작성자	:	BSPARK
-- 설명		:	동양생명 납방 '3' 건에 대해 업적월 데이터가 없는 경우 해당월 데이터 생성, 회차는 계산
-- 변경이력	:	

-- select * from UFN_GET_TABLE_ISR103_PAYDATA_V5_1('201702')
/*========================================================*/
(
 @업적년월				AS	NVARCHAR(6)

)
RETURNS @Return_Table TABLE 
(	업적년월		NVARCHAR(6)
,	점포코드		NVARCHAR(10)
,	증권번호		NVARCHAR(20)
,	회차			SMALLINT
,	계약관리자		nvarchar(10)
,	계약구분정보	varchar(20)
,	계약상세정보	varchar(100)
,	보험료			NUMERIC(18, 0)
,	환산성적		NUMERIC(18, 0)
,	보험사지급액	NUMERIC(18, 0)
)

BEGIN 
DECLARE	@CUR_업적년월			AS	NVARCHAR(6)
,		@CUR_점포코드			AS	NVARCHAR(10)
,		@CUR_증권번호			AS	NVARCHAR(20)
,		@CUR_회차				AS	SMALLINT
,		@CUR_계약관리자			AS	nvarchar(10)
,		@CUR_계약구분정보		AS	varchar(20)
,		@CUR_계약상세정보		AS	varchar(100)
,		@CUR_보험료				AS	NUMERIC(18, 0)
,		@CUR_환산성적			AS	NUMERIC(18, 0)
,		@CUR_보험사지급액		AS	NUMERIC(18, 0)
,		@CUR_입금건수			AS	SMALLINT
;

	/*---------------------------------------------------------------------------------------------------------------*/
	--횟수만큼 지급자료 다건 생성	
	INSERT INTO @Return_Table
	SELECT	@업적년월	AS 업적년월,
			XX.점포코드, 
			XX.증권번호, 
			(CASE WHEN ISDATE(YY.계약일자) = 1 
		       		 	 THEN DATEDIFF(MM, YY.계약일자, XX.업적년월 + '01') + 1
		       		 	 ELSE 0
		       		 	 END ) AS 회차, 
			ISNULL(XX.계약관리자,'')		AS 계약관리자,
			ISNULL(XX.계약구분정보,'')		AS 계약구분정보,
	 		ISNULL(XX.계약상세정보,'')		AS 계약상세정보,
	
	 		ISNULL(XX.월납기준보험료, 0)    AS 보험료,          --계약마스터(INSURANCEFEE) 대체

            (CASE ISNULL(PS.CVT_GUBUN, 'A')
                  WHEN 'A' THEN XX.초년도환산첫회P
                  WHEN 'B' THEN XX.초년도환산첫회P
                  ELSE XX.초년도환산첫회P
                  END)                       AS 환산성적,

			0								 AS 보험사지급액
	FROM	RAW_동양생명_정산수금실적				XX WITH(INDEX=IX_RAW_동양생명_정산수금실적_업적년월_보험료구분, NOLOCK)
	        LEFT OUTER JOIN 계약마스터				YY (NOLOCK) ON	YY.보험사코드 = 'ISR103' AND XX.증권번호 = YY.증권번호
	        LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE	PT (NOLOCK)	ON	PT.ISRCORPCD = 'ISR103' AND XX.증권번호 = PT.CONTACTNO
	        LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01	PS (NOLOCK)	ON	PT.CD_PAYTYPE = PS.CD_PAYTYPE
	WHERE	ISNULL(XX.계약구분정보,'') IN ('C01','C02','C12')  --C01(신규),C02(유지),C12(증액) 
	AND		ISNULL(CONVERT(SMALLINT, XX.회차), 0) BETWEEN 2 AND 36
	AND		XX.최종납입월 >= @업적년월
	AND		XX.납방 NOT IN ('9','1','8')
	AND		XX.업적년월 <> @업적년월
	

	RETURN
	
END

