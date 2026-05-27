-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.18
-- Description:	계약관리자 변경
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractManagerModify_계약관리자_저장]
 @MOD  					AS  NVARCHAR(1)
,@보험사코드			AS	NVARCHAR(10)
,@증권번호				AS  NVARCHAR(20)
,@기준마감년월			AS	NVARCHAR(10)

,@NO_REGIST				AS  NVARCHAR(10)
AS

DECLARE	@OLD_모집사원코드		AS	NVARCHAR(10)		--변경전 모집인사번
,		@OLD_관리사원코드		AS	NVARCHAR(10)		--변경전 관리인사번
,		@NEW_관리사원코드		AS	NVARCHAR(10)		--변경후 관리인사번
;


BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

 
	--계약정보 등록
	IF	@MOD = 'I' OR @MOD = 'U'
	--신규인 경우도 존재여부 체크 후 존재하면 업데이트 한다.
	BEGIN
		IF EXISTS	(	SELECT	증권번호					--CONTACTNO
						FROM	계약마스터					--IS_ORIGINCONTACT
						WHERE	보험사코드	= @보험사코드	--ISRCORPCD = @ISRCORPCD
						AND		증권번호	= @증권번호		--CONTACTNO = @CONTACTNO
					)
		BEGIN
			--기존정보 조회
			SELECT	@OLD_모집사원코드	= 모집사원코드		--@OLD_DELEGATEMPNO	= DELEGATEMPNO
			,		@OLD_관리사원코드	= 관리사원코드		--@OLD_ORIGINEMPNO	= ORIGINEMPNO
			,		@NEW_관리사원코드	= 수금사원코드		--@NEW_ORIGINEMPNO	= RCVEMPNO
			
			FROM	계약마스터								--IS_ORIGINCONTACT
			WHERE	보험사코드	= @보험사코드
			AND		증권번호	= @증권번호
			;

			--신 증권번호로 보유계약 변경
			UPDATE 	계약마스터								--IS_ORIGINCONTACT
			SET		관리인사용인코드	= 수금사용인코드	--ORIGINJOINCODE  =	RCVJOINCODE		--관리인FP(사용인)코드                                                 
			,		관리사원코드		= 수금사원코드		--ORIGINEMPNO    =	RCVEMPNO		--관리인사번                                                           

			,		수정사원코드		= @NO_REGIST  
			,		수정일자			= GETDATE() 

			WHERE	보험사코드	= @보험사코드
			AND		증권번호	= @증권번호
			;
 
			
			-- 마감년월 기준으로 조직을 봐야하기때문에 기준마감년월 잘 확인해야함..

			exec P_계약_수금_모집_관리자변경이력 '관리',@기준마감년월,@보험사코드,@증권번호,@OLD_관리사원코드,@NEW_관리사원코드,'',@NO_REGIST
		
		END
	END
END

