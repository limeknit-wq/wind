-- =============================================
-- Author:		박지영
-- Create date: 2020.03.03
-- Description:	사업단비번관리

-- select * from SY_사업단비번관리
-- exec [dbo].[P_사업단비번관리_저장] 'I' , 'M630010', '0000000006' , 'aa123', 'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_사업단비번관리_저장]
(
	@구분			VARCHAR(2)	= ''
	, @사원코드		VARCHAR(10) = ''
	, @소속사업단	VARCHAR(10) = ''
	, @비밀번호		VARCHAR(15) = ''
--	, @이전비밀번호	VARCHAR(15) = ''
	, @비번변경일자	datetime	= ''
--	, @사용여부		VARCHAR(1) = ''
--	, @비고			VARCHAR(100) = ''

	, @등록수정사번	VARCHAR(10) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'U'
	BEGIN 
		update	a
		set		이전비밀번호	= (select 비밀번호 from SY_사업단비번관리 where 소속사업단 = @소속사업단 and 사원코드 = @사원코드)
		from	SY_사업단비번관리 as A
		where	소속사업단 = @소속사업단 and 사원코드 = @사원코드
		
		update a
		set		  비밀번호		= @비밀번호
				, 비번변경일자  = GETDATE()
				, 수정사원코드	= @등록수정사번
				, 수정일자		= GETDATE()
		from	SY_사업단비번관리 as A
		where	소속사업단 = @소속사업단 and 사원코드 = @사원코드	
	END

	ELSE IF @구분 = 'I'
	BEGIN
		INSERT INTO SY_사업단비번관리
					(
						소속사업단
						, 사원코드
						, 비밀번호
					--	, 이전비밀번호
						, 비번변경일자
					--	, 사용여부
					--	, 비고
						, 등록사원코드
						, 등록일자
					)
			VALUES  (
						@소속사업단
						, @사원코드
						, @비밀번호
					--	, @이전비밀번호
						, @비번변경일자
					--	, @사용여부
					--	, @비고
						, @등록수정사번
						, GETDATE()
					)
	END

	ELSE IF @구분 = 'D' 
	BEGIN
		DELETE FROM SY_사업단비번관리
		WHERE		소속사업단 = @소속사업단 and 사원코드 = @사원코드
	END

end