
-- =============================================
-- Author:		박지영
-- Create date: 2020.03.24
-- Description: FC인사관리 (메모저장)

-- select * from 사원_보험사별위촉서류_비고
-- exec [dbo].[P_사원_보험사별위촉서류_비고_저장] 'IU', 'ISR212', '메모내용33', 'admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_보험사별위촉서류_비고_저장]
(
 @구분			varchar(2)	=''
, @보험사코드	varchar(10) = ''
, @비고			ntext		= ''
, @등록수정코드 varchar(10) = ''

)   
AS
BEGIN
	SET NOCOUNT ON;
	
	IF @구분 = 'IU'
	BEGIN
		--수정
		UPDATE	A
		SET		  비고				= @비고
				, 수정사원코드		= @등록수정코드
				, 수정일자			= GETDATE()
		FROM	사원_보험사별위촉서류_비고 AS A
		WHERE	보험사코드			= @보험사코드	

		-- 등록
		IF @@ROWCOUNT = 0 --수정된 row가 0이라면 insert 한다
		BEGIN
			INSERT INTO 사원_보험사별위촉서류_비고
						(
						  보험사코드
						, 비고
						, 등록사원코드
						, 등록일자
						)
			VALUES		(
						  @보험사코드
						, @비고
						, @등록수정코드
						, GETDATE()
						)
		END
	END

end