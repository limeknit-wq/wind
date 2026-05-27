
-- 생성
CREATE PROCEDURE [dbo].[P_공용코드수정_연습]
(
	@구분 varchar(20) = ''
	, @대표코드 varchar(5) = ''
	, @상세코드 varchar(5) = ''
	, @대표명칭 varchar(100) = ''
	, @상세명칭 varchar(100) = ''
	, @변경전 varchar(100) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = '대표수정'
	BEGIN
		update	dbo.공용코드_임시2 
		set		상세코드=@상세코드, 대표명칭=@대표명칭
		where	상세코드=@변경전
	END


	IF @구분 = '상세수정'
	BEGIN
		update	dbo.공용코드_임시2
		set		상세코드=@상세코드, 상세명칭=@상세명칭
		where	대표코드=@대표코드 and 상세코드=@변경전
	END


end