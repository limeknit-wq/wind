

 
CREATE PROCEDURE [dbo].[P_CustomerGroupPgm_고객그룹관리_조회]
/*========================================================*/
-- 작성일	:	2011.03.23
-- 작성자	:	JP.KIM
-- 설명		:	사원별 고객그룹 조회
-- 변경이력	:	

/*

	EXEC P_CustomerGroupPgm_고객그룹관리_조회 '201158', ''
	EXEC P_CustomerGroupPgm_고객그룹관리_조회 '202814', ''

	EXEC P_CustomerGroupPgm_고객그룹관리_조회 'M','201379', ''
	EXEC P_CustomerGroupPgm_고객그룹관리_조회 'DT','201379', ''

	EXEC P_CustomerGroupPgm_고객그룹관리_조회 'C','201379', ''

	EXEC P_CustomerGroupPgm_고객그룹관리_조회 '202814', '정승원'
	EXEC P_CustomerGroupPgm_고객그룹관리_조회 'ADMIN', 'A108008', '', 'T'


	SELECT * FROM IS_CUSTOMER
	WHERE 1=1
	AND DELEGATEMPNO = '202814'

	SELECT * FROM IS_CUSTOMERGROUP
	WHERE 1=1
	AND NO_EMP = '202814'

	TAMS 프로시저명 변경 2016.07.11 S.H.J

*/

/*========================================================*/
@MOD				AS		NVARCHAR(2)
, @NO_EMP			AS		NVARCHAR(20)
, @NM_CUSTOMER		AS		NVARCHAR(30)

AS

DECLARE			@TCNT		INT		--전체인원수

BEGIN

	SET NOCOUNT ON

	IF @MOD = 'C'
	BEGIN

		SELECT '전체' NM_GROUP,0 SEQ_GROUP,0 NO_SORT
		
		UNION ALL


		SELECT DISTINCT NM_GROUP, SEQ_GROUP,NO_SORT
		FROM IS_CUSTOMERGROUP
		WHERE NO_EMP = @NO_EMP

		RETURN 0;
	END

	SELECT		@TCNT = COUNT(*) 
	FROM		계약_고객마스터					A
	WHERE 		1=1
	AND			A.관리사원코드			=	@NO_EMP --'202814' --
	AND			ISNULL(A.휴대폰, '') <> '' 
	AND			( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE A.고객명 END) = ( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE @NM_CUSTOMER END )

	BEGIN
		IF @MOD = 'M'
		BEGIN
			SELECT		
						A.NO_EMP
			,			A.SEQ_GROUP
		--	, 			A.NM_GROUP	+ ' (' + CAST(ISNULL(CNT,0) AS VARCHAR(10)) + ')' AS NM_GROUP_CNT
			,			A.NM_GROUP				AS NM_GROUP
			,			ISNULL(A.NO_SORT, 0)	AS NO_SORT
			,			A.NO_SORT_MASTER
			,			ISNULL(CNT,0)			AS CNT

			FROM		
			(
				SELECT		@NO_EMP				AS NO_EMP
				,			0					AS SEQ_GROUP
				,			'전체'				AS NM_GROUP
				,			0					AS NO_SORT
				,			2					AS NO_SORT_MASTER
				,			@TCNT				AS CNT

				UNION ALL

				SELECT		
							A.NO_EMP
				,			A.SEQ_GROUP
				,			NM_GROUP
				,			ISNULL(NO_SORT, 0)	AS NO_SORT
				,			1					AS NO_SORT_MASTER  
				,			SUM( CASE WHEN ISNULL(c.고객번호,'') = '' THEN 0 ELSE 1 END )	AS CNT
				FROM				IS_CUSTOMERGROUP			A

				LEFT OUTER JOIN		IS_CUSTOMERINGROUP			B
				ON	1=1
				AND		A.SEQ_GROUP		=	B.SEQ_GROUP
				AND		A.NO_EMP		=	B.DELEGATEMPNO

				LEFT OUTER JOIN		계약_고객마스터					C
				ON	1=1
				AND		B.NO_CUSTOMER	=	C.고객번호
				AND			ISNULL(C.휴대폰, '') <> '' 
				WHERE		1=1

				AND			A.NO_EMP	=	@NO_EMP --'202814' --
				AND			( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE C.고객명 END) = ( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE @NM_CUSTOMER END )
				

				GROUP BY	A.NO_EMP, A.SEQ_GROUP, NM_GROUP, NO_SORT

			)	AS  A
			WHERE	1=1
			ORDER BY NO_SORT ASC, A.SEQ_GROUP ASC 
		END
 
		IF @MOD = 'DT'
		BEGIN
			SELECT		'0'								AS	YN_CHECK
			,			0								AS	SEQ_GROUP
			,			A.고객번호						AS	NO_CUSTOMER
			,			A.고객명						AS	NM_CUSTOMER
			,			CASE WHEN ISNUMERIC(LEFT(A.고객생년월일, 6)) = 1 
							 THEN REPLACE(A.고객생년월일, ' ', '')
							 ELSE ''
						END								AS	RES_CUSTOMER
			,			A.관리사원코드					AS	DELEGATEMPNO
			,			A.휴대폰						AS	HPNO
			FROM		계약_고객마스터							A	
			WHERE		1=1
			AND			A.관리사원코드	= @NO_EMP
			AND			ISNULL(A.휴대폰, '') <> '' 
			AND			( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE A.고객명 END) = ( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE @NM_CUSTOMER END )

			UNION ALL 

			SELECT		'0'								AS	YN_CHECK
			,			ISNULL(B.SEQ_GROUP, 0)			AS	SEQ_GROUP
			,			A.고객번호						AS	NO_CUSTOMER
			,			A.고객명						AS	NM_CUSTOMER
			,			CASE WHEN ISNUMERIC(LEFT(A.고객생년월일, 6)) = 1 
							 THEN REPLACE(A.고객생년월일, ' ', '')
							 ELSE ''
						END								AS	RES_CUSTOMER
			,			A.관리사원코드					AS	DELEGATEMPNO
			,			A.휴대폰						AS	HPNO
			FROM		계약_고객마스터							A	
			INNER	 JOIN		IS_CUSTOMERINGROUP			B
			ON			1=1
			AND			A.고객번호		=	B.NO_CUSTOMER
			AND			A.관리사원코드	=	B.DELEGATEMPNO

			WHERE		1=1
			AND			A.관리사원코드	= @NO_EMP
			AND			ISNULL(A.휴대폰, '') <> '' 
			AND			( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE A.고객명 END) = ( CASE WHEN @NM_CUSTOMER = '' THEN 'NULL'  ELSE @NM_CUSTOMER END )
			;
		END
	END

END






