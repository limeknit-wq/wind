
-- =============================================
-- Author:		박지영
-- Create date: 2020.03.03
-- Description:	직무담당 연락망_사업단_저장

-- SELECT * FROM 점포_직무담당사업단
-- =============================================

CREATE PROCEDURE [dbo].[P_직무담당연락망_사업단_저장]
(
   @구분			VARCHAR(2)	 = ''
 , @일련번호		INT			 = ''
 , @담당사원코드	VARCHAR(10)	 = ''
 , @회계			VARCHAR(1)	 = ''
 , @인사			VARCHAR(1)	 = ''
 , @수수료			VARCHAR(1)	 = ''
 , @계약			VARCHAR(1)	 = ''
 , @민원			VARCHAR(1)	 = ''
 , @준법			VARCHAR(1)	 = ''
 , @전화번호		VARCHAR(50)	 = ''
 , @팩스			VARCHAR(50)	 = ''
 , @이메일			VARCHAR(80)	 = ''
 , @비고			VARCHAR(500) = ''
 , @등록수정사번	VARCHAR(10)	 = ''
 , @보증			VARCHAR(1)	 = ''
 , @휴대폰			VARCHAR(15)	 = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'U'
	BEGIN 
		--수정
		UPDATE	A
		SET		  담당사원코드		= @담당사원코드		
				, 회계				= @회계
				, 인사				= @인사
				, 수수료			= @수수료
				, 계약				= @계약
				, 민원				= @민원
				, 준법				= @준법
				, 보증				= @보증
				, 전화번호			= @전화번호
				, 팩스				= @팩스	
				, 이메일			= @이메일
				, 휴대폰			= @휴대폰
				, 비고				= @비고
				, 수정사원코드		= @등록수정사번
				, 수정일자			= GETDATE()
		FROM	점포_직무담당사업단 AS A
		WHERE	일련번호			= @일련번호
	END

	ELSE IF @구분 = 'I'
	BEGIN
		INSERT INTO 점포_직무담당사업단
					(
						담당사원코드
						, 회계
						, 인사
						, 수수료
						, 계약
						, 민원
						, 준법
						, 보증
						, 휴대폰
						, 전화번호
						, 팩스
						, 이메일
						, 비고
						, 등록사원코드
						, 등록일자
					)
			VALUES  (
						@담당사원코드
						, @회계
						, @인사
						, @수수료
						, @계약
						, @민원
						, @준법
						, @보증
						, @휴대폰
						, @전화번호
						, @팩스
						, @이메일
						, @비고
						, @등록수정사번
						, GETDATE()
					)
	END

	ELSE IF @구분 = 'D' 
	BEGIN
		DELETE FROM 점포_직무담당사업단
		WHERE		일련번호		= @일련번호
	END


end