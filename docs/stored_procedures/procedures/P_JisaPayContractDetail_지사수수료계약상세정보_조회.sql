-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.12
-- Description:	지사수수료 계약 상세정보
-- exec P_JisaPayContractDetail_지사수수료계약상세정보_조회 'DT','','S04' 
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaPayContractDetail_지사수수료계약상세정보_조회]
@MOD			AS NVARCHAR(2)
,@CL_CODE		AS NVARCHAR(10)
,@구분			AS NVARCHAR(20)
,@원수사		AS NVARCHAR(10)
,@계약상태		AS NVARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;

	IF @MOD = 'M'
	BEGIN
		IF @CL_CODE = 'IS74'
		BEGIN
			SELECT	CL_CODE, CD_CODE, NM_CODE, YN_USE, NUM_RELATION1, NUM_RELATION2, NO_SORT
			FROM	SY_HRCODE AS B (NOLOCK) 			
			WHERE	CL_CODE = @CL_CODE
			AND		CD_CODE <> '*'
			AND		STR_RELATION2 = 'T'
			ORDER BY NO_SORT
		END
        ELSE
		BEGIN
			SELECT	CL_CODE, CD_CODE, NM_CODE, YN_USE, NUM_RELATION1, NUM_RELATION2, NO_SORT
			FROM	SY_HRCODE AS B (NOLOCK)
			WHERE	CL_CODE = @CL_CODE
			AND		CD_CODE <> '*'
			AND		YN_USE = 'T'
			ORDER BY NO_SORT
		END
	END

	IF @MOD = 'DT'
	BEGIN
		SELECT	일련번호, 보험사코드, 구분, 원수사계약상태, 계약상태, 계약상세, 비고, 담당자
		FROM	계약_계약상태값관리 AS B (NOLOCK)
		WHERE	구분 = @구분 --'수수료'
		AND		보험사코드 LIKE @원수사+'%'
		AND		계약상태 = @계약상태
		ORDER BY 계약상태
	END
END