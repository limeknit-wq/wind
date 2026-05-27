-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.10
-- Description:	상품보종관리
-- =============================================
CREATE PROCEDURE [dbo].[P_InsuranceNM_상품보종관리_조회](
	@보험사구분		NVARCHAR(10)	= ''
	, @보험사코드	NVARCHAR(10)	= ''
	, @보종코드		NVARCHAR(10)	= ''
	, @상품명		NVARCHAR(100)	= ''
	, @보험사상품코드		NVARCHAR(15)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	@보험사구분 = isnull(@보험사구분, '')
	select	@보험사코드	= isnull(@보험사코드, '')

	select	@보험사코드 = case	when @보험사구분 = '생보' and @보험사코드 = '' then 'ISR1'
								when @보험사구분 = '손보' and @보험사코드 = '' then 'ISR2'
								else @보험사코드 end

    SELECT	'0' 체크
			, 보험사코드
			, 상품명
			, 보험사상품코드
			, 상품코드
			, 보종코드
			, 보종코드명
			, 생손보구분 
			, 상품종류
			, 상품대분류
			, 상품중분류
			, 상품소분류
	FROM	상품보종마스터v (nolock)
	WHERE	1 = 1
	AND		보험사코드	LIKE @보험사코드 + '%'
	AND		보종코드	LIKE @보종코드 + '%'
	AND		상품명		LIKE '%' + @상품명 + '%'
	AND		ISNULL(보험사상품코드,'')	LIKE @보험사상품코드 + '%'
	-- ORDER BY 보험사코드, 상품명
    ORDER BY 등록일자 DESC -- 2020-12-09 변경
END
