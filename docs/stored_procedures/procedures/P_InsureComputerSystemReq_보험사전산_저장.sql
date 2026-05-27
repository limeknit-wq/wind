-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.10
-- Description:	보험사전산신청
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureComputerSystemReq_보험사전산_저장]
@MOD					AS VARCHAR(2)
, @일련번호				AS BIGINT
, @요청형태				AS NVARCHAR(1)
, @점포코드				AS NVARCHAR(10)
, @요청담당자			AS NVARCHAR(30)
, @요청담당자전화번호	AS NVARCHAR(20)
, @기본주소				AS NVARCHAR(100)
, @변경후주소			AS NVARCHAR(100)
, @피씨					AS NVARCHAR(2)
, @프린터				AS NVARCHAR(2)
, @회선					AS NVARCHAR(2)
, @이전장비				AS NVARCHAR(100)
, @교체반납재설치사유	AS NVARCHAR(100)
, @요청일				AS NVARCHAR(100)
, @보험사				AS NVARCHAR(100)
, @보험사수신인			AS NVARCHAR(100)
, @보험사_비고			AS NVARCHAR(100)
, @비고					AS NVARCHAR(100)
, @승인여부				AS NVARCHAR(1)

, @등록수정사번			AS NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'IU'
		BEGIN
			 IF NOT EXISTS	(
							SELECT	1
							FROM	점포_보험사전산신청
							WHERE	일련번호 = @일련번호
							)

				INSERT INTO	점포_보험사전산신청
							(
								요청형태
								, 점포코드
								, 요청담당자
								, 요청담당자전화번호
								, 기본주소
								, 변경후주소
								, 피씨
								, 프린터
								, 회선
								, 이전장비
								, 교체반납재설치사유
								, 요청일
								, 보험사
								, 보험사수신인
								, 보험사_비고
								, 비고
								, 승인여부
								, 등록사원코드
								, 등록일자
								, 수정사원코드
								, 수정일자
							)
				VALUES		(
								 @요청형태
								, @점포코드
								, @요청담당자
								, @요청담당자전화번호
								, @기본주소
								, @변경후주소
								, @피씨
								, @프린터
								, @회선
								, @이전장비
								, @교체반납재설치사유
								, @요청일
								, @보험사
								, @보험사수신인
								, @보험사_비고
								, @비고
								, @승인여부

								, @등록수정사번
								, GETDATE()
								, @등록수정사번
								, GETDATE()
							)
			ELSE
				UPDATE	점포_보험사전산신청
				
				SET		승인여부		= @승인여부

						,수정사원코드	= @등록수정사번
						,수정일자		= GETDATE()

				WHERE	일련번호		= @일련번호
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_보험사전산신청
			WHERE		일련번호 = @일련번호
		END
    
END

