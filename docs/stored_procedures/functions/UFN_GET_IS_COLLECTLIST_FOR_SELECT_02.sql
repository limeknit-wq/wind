-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_IS_COLLECTLIST_FOR_SELECT_02]
/*========================================================
-- 작성일		:	2013.09.10
-- 작성자		:	OH.J.S
-- 설명			:	수금리스트 최종회차, 최종월도 조회
--					REASON - 같은 기준년월에 증권번호 2개이상일 경우
-- 다건 분석은 입금일자 값이 존재 CASE를 3가지로 분류한다.
	1. 입금일자 값이 모두없는 경우		> 0 AND = 0
	2. 입금일자 값이 모두있는 경우		= 0 AND > 0
	3. 입금일자 최소 한개이상 있는 경우	> 0 AND > 0

	* 최종입금일 존재					: 최종월도/납입횟수 - 최대
	* 최종입금일 NULL AND 입금액 > 0	: 최종월도/납입횟수 - 최대
	* 최종입금일 NULL AND 입금액 <= 0	: 최종월도/납입횟수 - 최소
	* 최종입금일 OX 일 경우				: 최종입금일 O 인 것 중 최종월도/납입횟수 - 최대로
--
-- select * from [UFN_GET_IS_COLLECTLIST_FOR_SELECT_02] ('201504', '', '', 'A000001')
-- select * from [UFN_GET_IS_COLLECTLIST_FOR_SELECT_02] ('201305', 'L01116713908', 'ISR207', 'A000001')
==================================================== */ 
(	
 @ACCYYMM			AS  NVARCHAR(6)
,@CONTACTNO			AS	NVARCHAR(20)
,@ISRCORPCD			AS	NVARCHAR(10)
,@CD_COMPANY		AS	NVARCHAR(10)
)
RETURNS TABLE 
AS
  
	RETURN 
	(  

		SELECT	A.ACCYYMM
		,		A.ISRCORPCD
		,		A.CONTACTNO
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(CONVERT(INT, A.PAIDCNT), 0))
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(CONVERT(INT,PAIDCNT)) 
													FROM	IS_COLLECTLIST_ISR101_20170125	WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM 
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(ISNULL(CONVERT(INT, A.PAIDCNT), 0))
				END													AS PAIDCNT
				
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(A.LASTMON, 0))
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(LASTMON)
													FROM	IS_COLLECTLIST_ISR101_20170125  WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(ISNULL(A.LASTMON, 0))
				END													AS LASTMON
				
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(A.LASTDATE, 0))
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(LASTDATE)
													FROM	IS_COLLECTLIST_ISR101_20170125  WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(ISNULL(A.LASTDATE, 0))
				END													AS LASTDATE

		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.CSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(CSTATUS)
													FROM	IS_COLLECTLIST_ISR101_20170125  WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(A.CSTATUS)
				END													AS CSTATUS
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.KEEPSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(KEEPSTATUS)
													FROM	IS_COLLECTLIST_ISR101_20170125  WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(A.KEEPSTATUS)
				END													AS KEEPSTATUS
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.CONTACTSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
													SELECT	MAX(CONTACTSTATUS)
													FROM	IS_COLLECTLIST_ISR101_20170125  WITH (NOLOCK)
													WHERE	ACCYYMM	= A.ACCYYMM
													AND		ISRCORPCD = A.ISRCORPCD
													AND		CONTACTNO = A.CONTACTNO
													AND		ISNULL(LASTDATE, '') <> ''
													)
				ELSE MIN(A.CONTACTSTATUS)
				END													AS CONTACTSTATUS
		FROM	IS_COLLECTLIST_ISR101_20170125	A	WITH (NOLOCK)		
				INNER JOIN	(
							SELECT	A.ACCYYMM
							,		A.ISRCORPCD
							,		A.CONTACTNO
							,		CASE
									WHEN A.ISRCORPCD IN ('ISR101','ISR102', 'ISR203') THEN 'MAX'
									--다건 중 입금일자 최소 한개이상 있는 경우
									WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) > 0											THEN 'SHAKE'
									--다건중 모두 최종입금일이 있는 경우
									WHEN (ISNULL(SUM(EMPTY_DATA), 0) = 0 AND ISNULL(SUM(FULL_DATA), 0) > 0)											THEN 'MAX'
									--다건중 모두 최종입금일이 없는 경우
									WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.DEPOSITFEE), 0) > 0		THEN 'MAX'
									WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.DEPOSITFEE), 0) <= 0		THEN 'MIN'
									END DATA_TYPE
							FROM	(
									SELECT	A.ACCYYMM
									,		A.ISRCORPCD
									,		A.CONTACTNO
									,		A.DEPOSITFEE
									,		CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 1 ELSE 0 END EMPTY_DATA
									,		CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 0 ELSE 1 END FULL_DATA
									FROM	IS_COLLECTLIST_ISR101_20170125									A	WITH (NOLOCK)		-- [ktams].[k-tams].[dbo].IS_COLLECTLIST	
											--LEFT OUTER JOIN IS_ORIGINCONTACT					C	ON	A.ISRCORPCD = C.ISRCORPCD AND A.CONTACTNO = C.CONTACTNO
											--LEFT OUTER JOIN HU_PERSON							D	ON  C.ORIGINEMPNO = D.NO_EMP
											--INNER JOIN dbo.UFN_GET_DEPT_TO_DEPT2(@CD_COMPANY)	Z	ON	D.CD_DEPT = Z.CD_DEPT
									WHERE	A.ACCYYMM = @ACCYYMM
									
									AND		CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE A.CONTACTNO END 
										=	CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE @CONTACTNO END
									
									AND		CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE A.ISRCORPCD END 
										=	CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END 
									
									--AND		A.PAIDCNT BETWEEN '0' AND '999'
									) A
							GROUP BY	A.ACCYYMM, A.ISRCORPCD, A.CONTACTNO
							) B 
					ON	A.ACCYYMM = B.ACCYYMM AND A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO 
				--LEFT OUTER JOIN IS_ORIGINCONTACT					C	ON	A.ISRCORPCD = C.ISRCORPCD AND A.CONTACTNO = C.CONTACTNO
				--LEFT OUTER JOIN HU_PERSON							D	ON  C.ORIGINEMPNO = D.NO_EMP
				--INNER JOIN dbo.UFN_GET_DEPT_TO_DEPT2(@CD_COMPANY)	Z	ON	D.CD_DEPT = Z.CD_DEPT
		WHERE	A.ACCYYMM = @ACCYYMM

		AND		CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE A.CONTACTNO END 
			=	CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE @CONTACTNO END

		AND		CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE A.ISRCORPCD END 
			=	CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END 

		--AND		A.PAIDCNT BETWEEN '0' AND '999'

		GROUP BY A.ACCYYMM, A.ISRCORPCD, A.CONTACTNO, B.DATA_TYPE
	)

