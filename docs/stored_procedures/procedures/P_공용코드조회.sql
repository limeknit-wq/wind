




CREATE PROCEDURE [dbo].[P_공용코드조회]
(
	@구분       VARCHAR(20) = ''
	,@대표코드  varchar(5) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = '마스터'
	BEGIN
		select	@구분 as a ,상세코드, 대표명칭, 상세코드 as 변경전
		from	dbo.공용코드_임시2 (nolock)
		where	대표코드='00000'
	END

	

	IF @구분 = '상세'
	BEGIN
		select	대표코드, 상세코드, 대표명칭, 상세명칭, 상세코드 as 변경전
		from	dbo.공용코드_임시2 (nolock)
		where	대표코드= @대표코드
	END

end