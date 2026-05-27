
-- =============================================
-- Author:		박지영
-- Create date: 2019.12.27
-- Description:	FP민원현황 상세조회 __ 이전이력(증번) 조회

-- EXEC P_FPComplainManagementPgm_FP민원현황_상세조회 '0000000000', '3180260715161'
-- =============================================

-- 생성
CREATE PROCEDURE [dbo].[P_FPComplainManagementPgm_FP민원현황_상세조회]
(
	@증권번호	VARCHAR(50)	= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT		 A.접수번호
				,A.접수일
				,A.진행상태
				,A.제출기일
				,A.민원구분
				,A.민원유형_대분류
				,A.민원유형_소분류
				,A.민원유형_상세사유
				,A.민원인
				,A.요청내용
				,HU2.사업단명 AS 관련사원사업단명
				,HU2.본부명 AS 관련사원본부명
				,HU2.지점명 AS 관련사원지점명 
				,A.관련사원코드
				,A.관련사원명
				--, HU2.소속조직명 --사업단>본부>지점 되있는 컬럼
				,A.증권번호
				,A.접수처명
				,A.접수경로
				,A.접수처담당자
				,A.처리결과
				,A.종결일자
				,A.처리내용
		FROM	리스크_민원관리V AS A
		INNER JOIN 
				사원마스터V AS HU2 
		ON		A.관련사원코드 = HU2.사원코드
		WHERE	증권번호 = @증권번호

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

end
