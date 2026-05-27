-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.17
-- Description:	신계약(장기)접수(데이터) 수정 
/*계약자, 피보험자 (공란 이거나, "*" 들어간 것만)
계약자주민번호
계약자연락처
계약자주소
주피보험자주민번호
주피보험자연락처
주피보험자주소
자동이체은행명
자동이체계좌번호
자동이체예금주명*/

--SELECT * FROM 계약_장기신계약업로드 WHERE 증권번호 = '7329801003'

-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionDataPgm_장기데이터_수정]
@MOD					AS NVARCHAR(1)
,@계약자명				AS NVARCHAR(50)
,@계약자주민번호		AS NVARCHAR(15)
,@계약자연락처			AS NVARCHAR(20)
,@계약자주소			AS NVARCHAR(100)
,@주피보험자			AS NVARCHAR(50)
,@주피보험자주민번호	AS NVARCHAR(15)
,@주피보험자연락처		AS NVARCHAR(20)
,@주피보험자주소		AS NVARCHAR(100)
,@자동이체은행명		AS NVARCHAR(30)
,@자동이체계좌번호		AS NVARCHAR(30)
,@자동이체예금주		AS NVARCHAR(30)
,@보험사코드			AS NVARCHAR(10)
,@증권번호				AS NVARCHAR(20)
,@이체일				AS NVARCHAR(10)
,@수정사원				AS NVARCHAR(10)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE	@n은행명		AS varchar(30) = ''

	IF @MOD = 'U'
		BEGIN

			-- 은행코드가 아닌 은행명칭으로 저장
			SELECT	@n은행명	= NM_CODE
			FROM	SY_HRCODE (nolock)
			WHERE	CL_CODE = 'IS46'
			AND		CD_CODE = @자동이체은행명

			UPDATE	계약_장기신계약업로드 
			SET		계약자명			= @계약자명
			,		계약자주민번호		= @계약자주민번호
			,		계약자연락처		= @계약자연락처
			,		계약자주소			= @계약자주소
			,		주피보험자			= @주피보험자
			,		주피보험자주민번호	= @주피보험자주민번호
			,		주피보험자연락처	= @주피보험자연락처
			,		주피보험자주소		= @주피보험자주소
			,		자동이체은행명		= @n은행명
			,		자동이체계좌번호	= @자동이체계좌번호
			,		자동이체예금주		= @자동이체예금주
			,		이체일				= @이체일
			,		수정사원코드		= @수정사원
			,		수정일자			= GETDATE()

			WHERE	보험사코드	= @보험사코드
			AND		증권번호	= @증권번호	
			
			UPDATE	a 
			SET		a.계약자명			= case	when isnull(a.계약자명, '') = ''
											then
												case	when isnull(@계약자명, '') <> '' and charindex('*', @계약자명) = 0
														then
															@계약자명
														else
															a.계약자명
														end
											else
												case	when isnull(@계약자명, '') <> '' and charindex('*', @계약자명) = 0
														then
															@계약자명
														else
															a.계약자명
														end
											end
			,		a.수정사원코드		= @수정사원
			,		a.수정일자			= GETDATE()
			FROM	계약마스터 a (nolock)
				left outer join 계약_장기신계약업로드 b (nolock) 
						on a.보험사코드 = b.보험사코드
						and	a.증권번호 = b.증권번호
			WHERE	a.보험사코드			= @보험사코드	
			AND		a.증권번호			= @증권번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE	
			FROM	계약_장기신계약업로드
			WHERE	보험사코드	= @보험사코드
			AND		증권번호	= @증권번호
		ENd

	
END

