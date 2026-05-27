-- =============================================
-- Author:		김진영
-- Create date: 2018/11/26
-- Description:	<Description,,>
-- exec P_쉐어현황_조회 '0000004','M020217'
-- exec P_쉐어현황_조회 '0000001','M020009'

-- SELECT 본부코드 from 사원마스터V where 사원코드 = 'M020217'
-- select 사원코드, 비밀번호 from 사원마스터V where 사원명 = '진수임'
-- =============================================
CREATE PROCEDURE [dbo].[P_쉐어현황_조회]
	@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	--사원코드 받아서, 사원마스터V랑 매칭한 다음에, 사원마스터V의 본부코드랑 맞는지. 
	,@조직권한코드	VARCHAR(10) = ''
AS
BEGIN
	SET NOCOUNT ON;

    /*
	IF (
		SELECT 본부코드 
		FROM 사원마스터V
		WHERE 사원코드 = @사원코드
	) = @점포코드
		BEGIN
			SELECT B.본부명, A.보험사코드, C.보험사명, A.증권번호, A.사원코드, B.사원명, A.공유구분, A.공유율, A.비고, A.등록자, A.시스템일자, A.수정자, A.수정일자
			FROM 수수료공유자 A
			INNER JOIN
				사원마스터V B
			ON	A.사원코드 = B.사원코드 --AND B.본부코드 = A.본부코드
			LEFT OUTER JOIN
				보험사코드 C
			ON	A.보험사코드 = C.보험사코드
			INNER JOIN
				DBO.F_ORG_TOPDOWN(@점포코드) CD
			ON	B.직상점포코드 = CD.점포코드
			ORDER BY C.보험사명, A.증권번호, A.사원코드
		END

	ELSE 
		PRINT 'aaaa'
    */

    DECLARE
        @S사업단코드 VARCHAR(15)

    SELECT @S사업단코드 = 사업단
	FROM 사원마스터V (NOLOCK)
	WHERE 사원코드 = @사원코드

	IF @조직권한코드 = '00'
	BEGIN
		SELECT B.사업단명, B.본부명, A.보험사코드, C.NM_CODE 보험사명, A.증권번호, A.사원코드, B.사원명, A.공유구분, A.공유율, A.비고, A.등록자, A.시스템일자, A.수정자, A.수정일자
		FROM 수수료공유자 A
		INNER JOIN
			사원마스터V B
		ON	A.사원코드 = B.사원코드 --AND B.본부코드 = A.본부코드
		LEFT OUTER JOIN SY_HRCODE c on a.보험사코드 = c.CD_CODE and c.CL_CODE = 'IS01' 
		INNER JOIN	DBO.F_ORG_TOPDOWN(@점포코드) CD	ON	B.직상점포코드 = CD.점포코드
		ORDER BY C.NM_CODE, A.증권번호, A.사원코드
	END
	ELSE
	BEGIN
		SELECT B.사업단명, B.본부명, A.보험사코드,C.NM_CODE 보험사명, A.증권번호, A.사원코드, B.사원명, A.공유구분, A.공유율, A.비고, A.등록자, A.시스템일자, A.수정자, A.수정일자
		FROM 수수료공유자 A
		INNER JOIN
			사원마스터V B
		ON	A.사원코드 = B.사원코드 --AND B.본부코드 = A.본부코드
		LEFT OUTER JOIN SY_HRCODE c on a.보험사코드 = c.CD_CODE and c.CL_CODE = 'IS01' 
		INNER JOIN
			DBO.F_ORG_TOPDOWN(@점포코드) CD
		ON	B.직상점포코드 = CD.점포코드
		WHERE B.사업단 = @S사업단코드
		ORDER BY C.NM_CODE , A.증권번호, A.사원코드
	END
    
END
