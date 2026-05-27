
-- 생성
CREATE PROCEDURE [dbo].[P_공용코드삭제_연습]
(
	@구분 VARCHAR(20) = ''
	, @대표코드 VARCHAR(5) = ''
	, @상세코드 VARCHAR(5) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = '대표삭제'
	BEGIN
	    -- 상세
		delete 
		from	공용코드_임시2 
		where	대표코드=@상세코드
		--대표
		delete 
		from	공용코드_임시2 
		where	대표코드= '00000'
		AND		상세코드 = @상세코드
	END

	IF @구분 = '상세삭제'
	BEGIN
		delete
		from	공용코드_임시2
		where	대표코드=@대표코드 and 상세코드=@상세코드
	END


end