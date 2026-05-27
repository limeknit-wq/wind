-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.14
-- Description:	준법.리스크관리.정보보호 체크리스트 - 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_LawRiskInfoProCheckList_정보보호체크_저장]
@GBN			AS NVARCHAR(1)
, @MOD				AS NVARCHAR(1)

, @년도				AS NVARCHAR(4)
, @분기				AS NVARCHAR(1)
, @소속지점코드		AS NVARCHAR(10)

, @관리자사원코드	AS NVARCHAR(10)
, @관리자사원명		AS NVARCHAR(30)
, @관리자직책		AS NVARCHAR(10)
, @담당자사원코드	AS NVARCHAR(10)
, @담당자사원명		AS NVARCHAR(30)
, @담당자직책		AS NVARCHAR(10)
, @점검일자			AS NVARCHAR(8)

, @문항번호			AS BIGINT
, @점검결과			AS NVARCHAR(10)
, @비고				AS NVARCHAR(50)

, @등록수정사번		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @GBN = 'C'  -- 담당자
	BEGIN
		IF @MOD = 'U'
		BEGIN
			UPDATE  리스크_정보보호담당자
			SET     관리자사원코드	=   @관리자사원코드
			,       관리자사원명	=   @관리자사원명
			,       관리자직책		=   @관리자직책

			,       담당자사원코드	=   @담당자사원코드
			,       담당자사원명	=   @담당자사원명
			,       담당자직책		=   @담당자직책

			,       점검일자		=   @점검일자

			,       수정사원코드    =   @등록수정사번      -- 수정자ID
			,       수정일자		=   GETDATE()       -- 수정일자

			WHERE   년도			= @년도
			AND     분기			= @분기
			AND		소속지점코드	= @소속지점코드
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE  리스크_정보보호담당자
			WHERE   년도			= @년도
			AND     분기			= @분기
			AND		소속지점코드	= @소속지점코드

		END
		
	END

	ELSE IF @GBN = 'R' -- 준법리스크정보보호 체크 결과
	BEGIN
		IF @MOD = 'U'
		BEGIN
			UPDATE  리스크_정보보호체크결과
			SET     점검결과		= @점검결과
			,       비고			= @비고

			,       수정사원코드    = @등록수정사번    
			,       수정일자		= GETDATE()    

			WHERE   년도			= @년도
			AND     분기			= @분기
			AND		소속지점코드	= @소속지점코드
			AND		문항번호		= @문항번호
		END

		ELSE IF @MOD = 'D'
		BEGIN
			DELETE  리스크_정보보호체크결과
			WHERE   년도			= @년도
			AND     분기			= @분기
			AND		소속지점코드	= @소속지점코드
			AND		문항번호		= @문항번호
		END
	END
	
END

