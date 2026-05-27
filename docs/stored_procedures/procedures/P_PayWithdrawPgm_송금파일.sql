

CREATE PROC [dbo].[P_PayWithdrawPgm_송금파일]
/*========================================================*/
-- 작성일	:	2016.04.20
-- 작성자   :   IC,kim
-- 설명     :   수수료 출금등록 Ver2 - 조회
-- 변경이력	:	
-- EXEC P_PayWithdrawPgm_조회 '0000000204', '201510', '', '', '', ''
-- EXEC P_PayWithdrawPgm_송금파일 '0000000204', '201510', '', '', '', ''
/*========================================================*/
 @점포코드			AS	NVARCHAR(10) 
,@ACCYYMM			AS	NVARCHAR(6)
,@ISRCORPCD			AS	NVARCHAR(10)
,@PAYCHASU			AS	NVARCHAR(3)
,@CD_PAYTYPE		AS	NVARCHAR(10)
,@CD_SENDTYPE		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

 
  -- select top 10 * from IS_ACCCOMPANY  -- CD_OUT_COMPANY 배출지사, GR_COMPANY 지사등급, SALES_YYMM 영업년월
  -- select top 10 * from 점포마스터 -- 도입점포코드 , 지사등급, ov개시년월
   
  -- update a set CD_OUT_COMPANY = b.점포코드 from IS_PAYINGOUT a, 점포마스터 b where a.CD_OUT_COMPANY = b.과거점포코드 
  -- (134481개 행이 영향을 받음)

   
	--송금파일용
	SELECT	A.BANKNM
	,		A.ACCOUNTNUM
	,		A.WAS_PAYMENT

	,		A.DEPOSITOR + B.NM_CODE		AS MEMO1
	,		'OOGA' + B.NM_CODE			AS MEMO2

	,		BB.점포명  AS NM_COMPANY
	FROM	IS_PAYINGOUT	A
			LEFT OUTER JOIN	(
							SELECT	CD_CODE
							,		NM_CODE
							FROM	SY_HRCODE
							WHERE	CL_CODE = 'IS01'
							AND		YN_USE = 'T'
							UNION ALL
							SELECT  'CAR'		AS CD_CODE
							,		'자동차'	AS NM_CODE
							)				B	ON	A.ISRCORPCD = B.CD_CODE
			 LEFT OUTER JOIN 점포마스터	C	ON	A.CD_COMPANY = C.점포코드
			inner JOIN	F_ORG_TopDown_과거시점조직연동(@점포코드,@ACCYYMM) BB ON A.CD_COMPANY = BB.점포코드 --AND @ACCYYMM between left(BB.시작일,6) and left(BB.종료일,6)
			            AND BB.화면표시여부 = 'T'
			
	WHERE	A.ACCYYMM = @ACCYYMM 

	AND		(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE A.ISRCORPCD END)
		=	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)

	AND		(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE A.CD_PAYTYPE END)
		=	(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE @CD_PAYTYPE END)

	AND		(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE A.YN_SEND END)
		=	(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE @CD_SENDTYPE END)

	AND		A.CD_COMPANY <> '0000000001'--'AAAA'
	
	AND		CASE WHEN CONVERT(INT, @PAYCHASU) = 0 THEN 1 ELSE CONVERT(INT, A.PAYCHASU) END = CASE WHEN CONVERT(INT, @PAYCHASU) = 0 THEN 1 ELSE CONVERT(INT, @PAYCHASU) END
	ORDER BY A.ISRCORPCD, BB.순서3  --, BB.순서2
	; 
END

