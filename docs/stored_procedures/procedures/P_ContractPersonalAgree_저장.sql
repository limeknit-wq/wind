-- =============================================
-- Author:		오종민
-- Create date: 2019.02.13
-- Description:	개인정보이력 저장
-- =============================================
CREATE PROCEDURE P_ContractPersonalAgree_저장(
	@회사코드					INT			= 0
	,@계약코드					INT			= 0
	,@개인아이디				INT			= 0
	,@개인구분					VARCHAR(1)	= ''
	,@친권자관계				VARCHAR(20)	= ''
	,@친권자명					VARCHAR(20)	= ''
	,@개인정보제공동의여부		VARCHAR(1)	= ''
	,@개인정보수집이용동의여부	VARCHAR(1)	= ''
	,@가입권유전화				VARCHAR(1)	= ''
	,@가입권유SMS				VARCHAR(1)	= ''
	,@가입권유메일				VARCHAR(1)	= ''
	,@가입권유우편				VARCHAR(1)	= ''
	,@정보제공신청일자			VARCHAR(8)	= ''
	,@정보제공신청기간			VARCHAR(1)	= ''
	,@등록사원코드				VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	
END
