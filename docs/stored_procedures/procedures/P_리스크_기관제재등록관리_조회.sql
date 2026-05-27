
-- =============================================
-- Author:		박지영
-- Create date: 2021.04.26
-- Description:	기관제재등록관리

-- select * from 리스크_기관제재등록관리
-- exec P_리스크_기관제재등록관리_조회 '0000000000','20210401','20210427','','001','','01,02,03,04,05,06,07,08',''
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_기관제재등록관리_조회]
(
   @점포코드	VARCHAR(10) = ''
 , @시작일자	VARCHAR(8) = ''
 , @종료일자	VARCHAR(8) = ''
 , @사원코드	VARCHAR(8) = ''
 , @재직여부	VARCHAR(10) = ''
 , @접수처		VARCHAR(10) = ''
 , @제재구분	VARCHAR(100) = ''
 , @사유분류	VARCHAR(10) = ''
)
AS
BEGIN

	SET NOCOUNT ON;
	
	SELECT	 0 AS CHK
			,A.일련번호
			,A.접수일자
			,(SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE='IS01' AND NUM_RELATION2 = 1 AND CD_CODE = A.접수처) AS 접수처
			,A.사유분류
			,A.사유상세 AS 상세사유
			,A.제재구분
			,A.제재상세구분
			,A.관련사원코드 AS 사원코드
			,B.사업단명 AS 사업단
			,B.본부명 AS 본부
			,B.지점명 AS 지점
			,B.사원명
			,B.위촉일자 AS 위촉일
			,B.해촉일자 AS 해촉일
			,B.재직구분
			,A.비고
	FROM	리스크_기관제재등록관리 AS A (NOLOCK)
	INNER JOIN 사원마스터V AS B (NOLOCK)
	ON		A.관련사원코드 = B.사원코드
	INNER JOIN	F_ORG_TOPDOWN(@점포코드) AS C 
	ON		B.직상점포코드 = C.점포코드
	WHERE	A.접수일자 BETWEEN @시작일자 AND @종료일자
	AND		A.관련사원코드 LIKE @사원코드 +'%'
	AND		A.접수처 LIKE @접수처+'%'
	AND		A.사유분류 LIKE @사유분류+'%'
	AND		A.제재구분 IN (SELECT (CASE WHEN VAL1 = '' THEN '' ELSE VAL1 END) AS VAL1 FROM dbo.[FN_SPLIT](@제재구분,','))
	AND		B.재직구분 LIKE @재직여부+'%'

END