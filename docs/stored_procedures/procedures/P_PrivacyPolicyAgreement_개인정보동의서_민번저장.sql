-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[P_PrivacyPolicyAgreement_개인정보동의서_민번저장]
@계약자구분			as varchar(1) = ''
, @고객번호          as varchar(10) = ''
, @증권번호          as varchar(20) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    update 계약마스터
	set 계약자주민번호 = (
		CASE WHEN @계약자구분 = '1' THEN @고객번호
		ELSE 계약자주민번호
		END
	), 주피보험자주민번호 = (
		CASE WHEN @계약자구분 = '2' THEN @고객번호
		ELSE 주피보험자주민번호
		END
	)
	WHERE 증권번호 = @증권번호

	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
