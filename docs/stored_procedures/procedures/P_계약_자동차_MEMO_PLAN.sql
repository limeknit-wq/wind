-- =============================================
-- Author:		IC,KIM 
-- Create date: 2017.07.06
-- Description:	설계메모 입출력 tams
-- Page : Kcar_Memo_New.asp ,	dambo_index_a.asp,	dambo_index_b.asp,	geyak_view.asp,	motocycle.asp,	re_dambo_index_a.asp, kunjuk_end_sql.asp,	kunjuk_bowan_sql.asp,	geyak_edit_sql.asp,	
 
-- =============================================
CREATE PROCEDURE P_계약_자동차_MEMO_PLAN
	-- Add the parameters for the stored procedure here
	@MODE					VARCHAR(4),
	@UID					VARCHAR(20), --증번
	@UID2					VARCHAR(20), --비교견적고유번호
	@INPUT_NAME				VARCHAR(30), --사원명
	@INPUT_ID				VARCHAR(10), --사원코드
	@GUBUN					TINYINT,    --구분값
	@USER_ID				VARCHAR(6), --관리사원코드
	@MEMO					NVARCHAR(1000)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	 
    -- Insert statements for procedure here
	IF (@MODE='SEL1')
	BEGIN
		SELECT		INPUT_NAME, CONVERT(VARCHAR(10),REGIDATE,121) AS REGIDATE, MEMO 
		FROM		계약_자동차_MEMO_PLAN
		WHERE		UID	=	@UID AND GUBUN IN (2,3)
		ORDER BY IDX DESC
	END

	IF (@MODE='SEL2')
	BEGIN
		SELECT		INPUT_NAME, CONVERT(VARCHAR(10),REGIDATE,121) AS REGIDATE, MEMO 
		FROM		계약_자동차_MEMO_PLAN
		WHERE		(UID	=	@UID OR UID = @UID2) AND GUBUN IN (2,3)
		ORDER BY IDX DESC
	END

	IF (@MODE='INS1')
	BEGIN
		INSERT INTO dbo.계약_자동차_MEMO_PLAN
				   (
					UID
				   ,INPUT_NAME
				   ,INPUT_ID
				   ,REGIDATE
				   ,GUBUN
				   ,MEBR_CODE
				   ,MEMO
				   )
		VALUES
					(
					@UID,
					@INPUT_NAME,
					@INPUT_ID,
					GETDATE(),
					@GUBUN,
					@USER_ID,
					@MEMO
					)
	END

	IF (@MODE='INS2')
	BEGIN
		INSERT INTO dbo.계약_자동차_MEMO_PLAN
				   (
					UID
				   ,INPUT_NAME
				   ,INPUT_ID
				   ,REGIDATE
				   ,GUBUN
				   ,MEBR_CODE
				   ,MEMO
				   )
		VALUES
					(
					@UID,
					@INPUT_NAME,
					@INPUT_ID,
					GETDATE(),
					@GUBUN,
					@USER_ID,
					@MEMO
					);
		exec P_계약_자동차_MEMO_PLAN 'SEL2',@UID,@UID2,@INPUT_NAME,@INPUT_ID,@GUBUN,@USER_ID,@MEMO
	END


END