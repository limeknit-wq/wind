-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_IS_COLLECTLIST_FOR_SELECT_05_TAMS_ISR206]
/*========================================================
-- 작성일		:	2016.09.29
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
-- select * from [UFN_GET_IS_COLLECTLIST_FOR_SELECT_01] ('201609', '', '', '')
-- select * from [UFN_GET_IS_COLLECTLIST_FOR_SELECT_05] ('201609', '', '', '')
-- select * from [UFN_GET_IS_COLLECTLIST_FOR_SELECT_05] ('201305', 'L01116713908', 'ISR207', 'A000001')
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
		,		MAX(A.RCV_CD_DEPT)			AS RCV_CD_DEPT
		,		MAX(A.RCV_JOIN_CODE)		AS RCV_JOIN_CODE
		,		MAX(A.RCV_EMP_NO)			AS RCV_EMP_NO
		,		MAX(A.RCV_NM_KORNAME)		AS RCV_NM_KORNAME
		,		MAX(A.CONTACTORNM)			AS CONTACTORNM
		,		MAX(A.TRANSFERDAY)			AS TRANSFERDAY
		,		MAX(A.C_TELNUM)				AS C_TELNUM
		,		MAX(A.CONTACTDT)			AS CONTACTDT
		,		MAX(A.CD_COMPANY)			AS CD_COMPANY

		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(CONVERT(INT, A.PAIDCNT), 0))
				WHEN B.DATA_TYPE = 'SHAKE'	THEN MAX(ISNULL(CONVERT(INT, B.PAIDCNT), 0))
				ELSE MIN(ISNULL(CONVERT(INT, A.PAIDCNT), 0))
				END													AS PAIDCNT
				
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(A.LASTMON, 0))
				WHEN B.DATA_TYPE = 'SHAKE'	THEN MAX(ISNULL(B.LASTMON, 0))
				ELSE MIN(ISNULL(A.LASTMON, 0))
				END													AS LASTMON
				
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.CSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN MAX(B.CSTATUS)
				ELSE MIN(A.CSTATUS)
				END													AS CSTATUS
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.KEEPSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN MAX(B.KEEPSTATUS)
				ELSE MIN(A.KEEPSTATUS)
				END													AS KEEPSTATUS
		,		CASE
				WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.CONTACTSTATUS)
				WHEN B.DATA_TYPE = 'SHAKE'	THEN MAX(B.CONTACTSTATUS)
				ELSE MIN(A.CONTACTSTATUS)
				END													AS CONTACTSTATUS
		
		FROM	IS_COLLECTLIST_ISR206	A	--WITH (NOLOCK)					--<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< IS_COLLECTLIST
				INNER JOIN	(
							SELECT	A.ACCYYMM
							,		A.ISRCORPCD
							,		A.CONTACTNO
							,		MAX(CONVERT(INT,PAIDCNT))	AS PAIDCNT
							,		MAX(LASTMON)				AS LASTMON
							,		MAX(CSTATUS)				AS CSTATUS
							,		MAX(KEEPSTATUS)				AS KEEPSTATUS
							,		MAX(CONTACTSTATUS)			AS CONTACTSTATUS
							,		DATA_TYPE	=	CASE
													WHEN A.ISRCORPCD IN ('ISR101','ISR102', 'ISR203')											THEN 'MAX'
													--다건 중 입금일자 최소 한개이상 있는 경우
													WHEN	ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 1 ELSE 0 END), 0) > 0 
														AND ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 0 ELSE 1 END), 0) > 0			THEN 'SHAKE'
													--다건중 모두 최종입금일이 있는 경우
													WHEN	(ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 1 ELSE 0 END), 0) = 0
														AND	ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 0 ELSE 1 END), 0) > 0)		THEN 'MAX'
													--다건중 모두 최종입금일이 없는 경우
													WHEN	ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 1 ELSE 0 END), 0) > 0
														AND	ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 0 ELSE 1 END), 0) = 0
														AND ISNULL(MAX(A.DEPOSITFEE), 0) > 0													THEN 'MAX'
													WHEN	ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 1 ELSE 0 END), 0) > 0
														AND ISNULL(SUM(CASE WHEN ISNULL(A.LASTDATE, '') = '' THEN 0 ELSE 1 END), 0) = 0
														AND ISNULL(MAX(A.DEPOSITFEE), 0) <= 0													THEN 'MIN'
													END
							
							FROM	IS_COLLECTLIST_ISR206		A	--WITH(NOLOCK)  --<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<< IS_COLLECTLIST

							WHERE	A.ACCYYMM = @ACCYYMM
							GROUP BY A.ACCYYMM, A.ISRCORPCD, A.CONTACTNO
							) B 
					ON	A.ACCYYMM = B.ACCYYMM AND A.ISRCORPCD = B.ISRCORPCD AND A.CONTACTNO = B.CONTACTNO

				INNER JOIN dbo.UFN_GET_DEPT_TO_DEPT_ALL(@CD_COMPANY)	Z	ON	A.CD_DEPT = Z.CD_DEPT

		WHERE	A.ACCYYMM = @ACCYYMM
		AND		B.ACCYYMM = @ACCYYMM
									
		AND		(
				CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
				THEN '1'
				ELSE 
						CASE
						WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
						THEN LEFT(A.ISRCORPCD, 4)
						ELSE A.ISRCORPCD
						END
				END
				)
			=	(
				CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%'
				THEN '1'
				ELSE 
						CASE
						WHEN @ISRCORPCD = 'ISR100' OR @ISRCORPCD = 'ISR200'
						THEN LEFT(@ISRCORPCD, 4)
						ELSE @ISRCORPCD
						END
				END
				)
									
		AND		CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE A.CONTACTNO END 
			=	CASE WHEN @CONTACTNO = '' OR @CONTACTNO = '%' THEN '1' ELSE @CONTACTNO END

		GROUP BY A.ACCYYMM, A.ISRCORPCD, A.CONTACTNO, B.DATA_TYPE
	)

