

create PROCEDURE dbo.P_메인이미지관리
(
	@구분			AS VARCHAR(15)	= 'S'
	, @일련번호		AS BIGINT		= 0
	, @제목			AS VARCHAR(200)	= ''
	, @순서			AS INT			= 0
	, @게시시작일자 AS VARCHAR(10)  = ''
	, @게시종료일자 AS VARCHAR(10)  = ''
	, @이미지경로	AS VARCHAR(200)	= ''
	, @비고			AS VARCHAR(200)	= ''
	, @등록자		AS VARCHAR(15)	= ''
)

as
begin
	set nocount on;

	IF @구분 = 'S'
	BEGIN
		SELECT	일련번호
				, 제목
				, 순서
				, 게시시작일자
				, 게시종료일자
				, 이미지경로
				, 비고
		FROM	메인이미지관리 (NOLOCK)
	END

	IF @구분 = 'IU'
	BEGIN
		IF NOT EXISTS	(
			SELECT	1
			FROM	메인이미지관리 (NOLOCK)
			WHERE	일련번호 = @일련번호
		)BEGIN
			INSERT INTO 메인이미지관리(
				  제목
				, 순서
				, 게시시작일자
				, 게시종료일자
				, 이미지경로
				, 비고
				, 등록자
			)
			VALUES (
				  @제목
				, @순서
				, @게시시작일자
				, @게시종료일자
				, @이미지경로
				, @비고
				, @등록자
			)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		 제목			= @제목
					, 순서			= @순서
					, 게시시작일자	= @게시시작일자
					, 게시종료일자	= @게시종료일자
					, 이미지경로	= @이미지경로
					, 비고			= @비고
			FROM	메인이미지관리	A (NOLOCK)
			WHERE	일련번호 = @일련번호
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	메인이미지관리 A (NOLOCK)
		WHERE	일련번호 = @일련번호
	END

end