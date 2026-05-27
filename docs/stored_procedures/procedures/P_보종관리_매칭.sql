-- =============================================
-- Author:		오원준
-- Create date: 2020.07.03
-- Description:	<Description,,>
-- SELECT * FROM 상품보종마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_보종관리_매칭]
	 @보험사구분		VARCHAR(10)
	,@보험사코드		VARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@보험사구분 = isnull(@보험사구분, '')
	SET	@보험사코드	= isnull(@보험사코드, '')

	SET	@보험사코드 = case	when @보험사구분 = '생보' and @보험사코드 = '' then 'ISR1'
								when @보험사구분 = '손보' and @보험사코드 = '' then 'ISR2'
								else @보험사코드 end

	UPDATE  A
	SET     A.보종코드 = B.보종코드
	FROM	계약마스터 AS A
	INNER JOIN
			상품보종마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		REPLACE(A.상품명,' ','') = REPLACE(B.상품명,' ','')
	WHERE	ISNULL(A.보종코드,'') =''
	AND		A.보험사코드 LIKE @보험사코드+'%'

    -- 2020-11-02 추가, 정산 데이터 추가
    UPDATE  A
	SET     A.보종코드 = B.보종코드
	FROM	신계약마스터 AS A
	INNER JOIN
			상품보종마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		REPLACE(A.상품명,' ','') = REPLACE(B.상품명,' ','')
	WHERE	ISNULL(A.보종코드,'') =''
	AND		A.보험사코드 LIKE @보험사코드+'%'
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
