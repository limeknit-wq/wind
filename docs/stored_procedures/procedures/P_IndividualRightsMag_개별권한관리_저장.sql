-- =============================================
-- Author:		 
-- Create date: 2019.05.05
-- Description:	개별권한관리(CM,OM)

-- =============================================
CREATE PROCEDURE [dbo].[P_IndividualRightsMag_개별권한관리_저장]
	  @구분			VARCHAR(2)	= ''
	, @일련번호		INT			= 0
	, @사원코드		VARCHAR(10)	= ''
	, @직책구분		VARCHAR(10)	= ''
	, @조직권한구분 varchar(10) = ''
	, @사업단       varchar(10) = ''
	, @본부			VARCHAR(10)	= ''
	, @지점			VARCHAR(10)	= ''
	, @센터         varchar(10) = ''
	, @팀           varchar(10) = ''
	, @시작년월		VARCHAR(6)	= ''
	, @종료년월		VARCHAR(6)	= ''
	, @등록사원코드	VARCHAR(10)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	SET @시작년월 = CASE WHEN ISNULL(@시작년월,'') = '' THEN CONVERT(VARCHAR(6),GETDATE(),112) ELSE @시작년월 END
	SET @종료년월 = CASE WHEN ISNULL(@종료년월,'') = '' THEN '999912' ELSE @종료년월 END

	set @사업단 = isnull(@사업단,'')
	set @본부   = isnull(@본부,'')
	set @지점   = isnull(@지점,'')
	set @센터   = isnull(@센터,'')
	set @팀     = isnull(@팀, '')

	IF @구분 IN ('I','U')
	BEGIN

		UPDATE	A
		SET		시작년월		= @시작년월
				, 종료년월		= @종료년월
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	SY_멀티조직권한관리 AS A (NOLOCK)
		WHERE	일련번호 = @일련번호
		AND		사원코드 = @사원코드
		--AND		직책구분 = @직책구분
		--and     사업단 = @사업단 
		--AND		본부   = @본부
		--AND		지점   = @지점
		
		IF @@ROWCOUNT <= 0
		BEGIN	
			
			INSERT INTO SY_멀티조직권한관리(
				사원코드, 조직권한구분, 직책구분, 사업단, 본부, 지점,센터, 팀, 시작년월, 종료년월, 등록사원코드, 수정사원코드
			)
			VALUES(
				@사원코드,@조직권한구분, @직책구분, @사업단, @본부, @지점, @센터, @팀, @시작년월, @종료년월, @등록사원코드, @등록사원코드
			);

		END; -- END OF IF:@@ROWCOUNT
	END

	IF @구분 = 'D'
	BEGIN

		DELETE	A
		FROM	SY_멀티조직권한관리	AS A (NOLOCK)
		WHERE	사원코드 = @사원코드

	END -- END OF IF:D

	IF @구분 = 'DT'
	BEGIN

		DELETE	A
		FROM	SY_멀티조직권한관리	AS A (NOLOCK)
		WHERE	일련번호 = @일련번호
		AND		사원코드 = @사원코드
		--AND		직책구분 = @직책구분
		--AND		본부	 = @본부
		--AND		지점	 = @지점

	END -- END OF IF:D

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	 
END


