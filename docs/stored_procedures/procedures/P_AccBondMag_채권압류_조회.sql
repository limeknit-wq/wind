






-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-22
-- Description: 채권압류 내역 메인조회

-- exec P_AccBondMag_채권압류_조회 '0000000001','201904','','','',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_AccBondMag_채권압류_조회]
@점포코드			AS VARCHAR(10)
,@기준년월			AS VARCHAR(6)
,@압류상태			AS VARCHAR(3)	--IS1424(채권압류상태, 01:압류진행,02:압류해제)
,@압류구분			AS VARCHAR(3)	--IS1425(채권압류구분, 01:전액공제,02:정액공제,03:최저생계비)
,@사원코드			AS VARCHAR(10)
,@사원명			AS VARCHAR(40)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			SELECT 
				S.압류일련번호		, S.기준년월		, gr.본부			, gr.본부명			, gr.지점			
				, gr.지점명			, S.접수일자 		, S.사원코드		, HU.사원명			, S.사건번호		
				, S.청구금액		, S.압류상태		, S.압류구분 		, S.월정액대상액	, S.당월차인지급액	
				, S.압류누계		, S.압류잔액		, S.해제일자		, S.지급일자 		, S.지급금액		
				, '0' CHK --당월채권압류적용시 필요한 CHECKBOX
			FROM	경리_외부채권압류관리(nolock) S
			INNER JOIN 사원마스터V HU				ON S.사원코드 = HU.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드) gr	ON HU.직상점포코드 = gr.점포코드	--조직별
			WHERE	S.기준년월	= @기준년월
			  AND	S.압류상태	LIKE ISNULL(@압류상태,'') + '%'
			  AND	S.압류구분	LIKE ISNULL(@압류구분,'') + '%'
			  AND	S.사원코드	LIKE ISNULL(@사원코드,'') + '%'

		END
	
    --채권압류 내역 메인조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


