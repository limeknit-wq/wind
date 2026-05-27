-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.16
-- Description:	보종코드,상품코드 엑셀 매칭

-- exec [P_ItemCodePgm_상품_엑셀매칭] '2','','생보(종신군)',''
-- =============================================
CREATE PROCEDURE [dbo].[P_ItemCodePgm_상품_엑셀매칭]
@MOD			AS NVARCHAR(1)
,@보험사코드	AS NVARCHAR(20)
,@보종코드		AS NVARCHAR(20)
,@보종상세코드		AS NVARCHAR(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    
		IF @MOD = '1' -- 상품군코드 엑셀 업로드시 원수사 조회
			BEGIN
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS01'
				AND		CD_CODE <> '*'
				AND		NM_CODE = LTRIM(RTRIM(@보험사코드))
				AND		STR_RELATION4 = 'T'
				
			END

		IF @MOD = '2' -- 상품군코드 엑셀 업로드시 보종 코드 조회
			BEGIN
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS22'
				AND		CD_CODE <> '*'
				AND		NM_CODE = LTRIM(RTRIM(@보종코드))
				--AND		STR_RELATION4 = 'T'
			END

		IF @MOD = '3' -- 상품군코드 엑셀 업로드시 보종 상세코드 조회
			BEGIN
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS106'
				AND		CD_CODE <> '*'
				AND		NM_CODE = LTRIM(RTRIM(@보종상세코드))
			--	AND		STR_RELATION4 = 'T'
			END
END

