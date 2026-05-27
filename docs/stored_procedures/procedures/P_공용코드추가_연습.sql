
-- 생성
CREATE PROCEDURE [dbo].[P_공용코드추가_연습]
(
	@구분 varchar(20) = ''
	, @대표코드 varchar(5) = ''
	, @상세코드 varchar(5) = ''
	, @대표명칭 varchar(100) = ''
	, @상세명칭 varchar(100) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = '대표추가'
	BEGIN
		insert into	dbo.공용코드_임시2 (대표코드, 상세코드, 대표명칭)
		values		('00000', @상세코드, @대표명칭)
	END

	IF @구분 = '상세추가'
	BEGIN
		insert into	dbo.공용코드_임시2 (대표코드, 상세코드, 대표명칭, 상세명칭)
		values		(@대표코드,@상세코드,@대표명칭,@상세명칭)
	END

end