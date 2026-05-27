-- =============================================
-- Author:		오종민
-- Create date: 2019.03.12
-- Description:	상품 보종 데이터 이관

-- EXEC P_이관_계약_상품보종 '20190508'
-- =============================================
CREATE PROCEDURE [dbo].[P_이관_계약_상품보종](
	@작업일자 VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- 이관 데이터 초기화
	DELETE	A
	FROM	상품보종마스터 AS A
	WHERE	등록구분 = '계약상품이관'

	-- 1. 상품보종마스터 데이터 이관
	-- 1) 기본 데이터 이관
	INSERT INTO 상품보종마스터(보험사코드, 상품명, 보종코드, 등록구분
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	B.CD_CODE AS 보험사코드
			,A.ProductName AS 상품명
			,(CASE	WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '손보자동차'
					THEN
						'자차'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '손보일반'
					THEN
						'일반'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '생보종신'
					THEN
						'생종'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '손보보장'
					THEN
						'손보'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '생보저축'
					THEN
						'생저'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '생보연금'
					THEN
						'생연'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '생보보장'
					THEN
						'생보'
					WHEN
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END) = '손보장기'
					THEN
						'손장'
					ELSE
						(CASE WHEN STR_RELATION2 = 'L' THEN '생보' ELSE '손보' END)
						+(CASE	WHEN ISNULL(C.ParentProductGubunID, '') <> ''
								THEN
									(SELECT ProductGubunName FROM Met_JEO..FP_COM_ProductGubun WHERE ProductGubunID = ISNULL(C.ParentProductGubunID, ''))
								ELSE
									''
								END)
					END) AS 보종코드
			,'계약상품이관' AS 등록구분
			,(CASE WHEN ISNULL(A.WriteUserID, '') = '' THEN A.ModifyUserID ELSE A.WriteUserID END) AS 등록사원코드
			,(CASE WHEN ISNULL(A.WriteDate, '') = '' THEN A.ModifyDate ELSE A.WriteDate END) AS 등록일자
			,(CASE WHEN ISNULL(A.ModifyUserID, '') = '' THEN A.WriteUserID ELSE A.ModifyUserID END) AS 수정사원코드
			,(CASE WHEN ISNULL(A.ModifyDate, '') = '' THEN A.WriteDate ELSE A.ModifyDate END) AS 수정일자
	FROM	Met_JEO..FP_COM_Product AS A
	INNER JOIN
			(
				SELECT	MAX(ProductID) AS ProductID, InsureID, ProductName
				FROM	Met_JEO..FP_COM_Product
				WHERE	ProductName <> ''
				GROUP BY InsureID, ProductName
			) AS A2
	ON		A.ProductID = A2.ProductID
	INNER JOIN
			SY_HRCODE AS B
	ON		CONVERT(VARCHAR(2), A.InsureID) = ISNULL(B.STR_RELATION7, '')
	AND		B.CL_CODE = 'IS01'
	INNER JOIN
			Met_JEO..FP_COM_ProductGubun AS C
	ON		A.ProductGubunID = C.ProductGubunID
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	상품보종마스터
							WHERE	보험사코드 = B.CD_CODE
							AND		상품명 = A.ProductName
						)

	-- 2) 사원정보 UPDATE
	UPDATE	A
	SET		등록사원코드 = ISNULL((SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.등록사원코드), '000000')
			,수정사원코드 = ISNULL((SELECT 사원코드 FROM 사원마스터 WHERE 사원아이디 = A.수정사원코드), '000000')
	FROM	상품보종마스터 AS A
	WHERE	등록구분 = '계약상품이관'

	-- 3) 보종명 UPDATE
	UPDATE	A
	SET		보종명 = B.NM_CODE
	FROM	상품보종마스터 AS A
	INNER JOIN
			SY_HRCODE AS B
	ON		A.보종코드 = B.CD_CODE
	AND		B.CL_CODE = 'IS22'
	WHERE	등록구분 = '계약상품이관'

	-- 4) 계약마스터에 UPDATE
	UPDATE	A
	SET		보종코드 = B.보종코드
	FROM	계약마스터 AS A
	INNER JOIN
			상품보종마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.상품명 = B.상품명

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
