-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.08
-- Description:	지급기준 환경설정(본사)_팀장OV 지급규정 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_F0209]
@MOD			AS NVARCHAR(2) 
, @SEQNO		AS BIGINT
, @점포코드		AS NVARCHAR(10)
, @적용년월시작 AS NVARCHAR(6)
, @적용년월종료 AS NVARCHAR(6)
, @구분			AS NVARCHAR(10)
, @등급타입		AS NVARCHAR(10)
, @업적구간시작 AS NUMERIC(18, 0)
, @업적구간종료 AS NUMERIC(18, 0)
, @지급율		AS NUMERIC(18, 4)
, @금액			AS NUMERIC(18, 0)
, @반영여부		AS NVARCHAR(1)
, @등록자		AS NVARCHAR(10)

AS
BEGIN

DECLARE	@수정년월	AS NVARCHAR(6)
,		@이번달		AS NVARCHAR(6)
,		@전달		AS NVARCHAR(6)
	 
	SET NOCOUNT ON;

	SET @이번달 = convert(char(6),getdate(),112)
	SET @전달 = convert(char(6),DATEADD(month,-1,getdate()),112)

	IF @MOD = 'IU'
		IF ISNULL(@SEQNO,'') = ''
			BEGIN
				-- 신규들어오는거 등록.
				INSERT INTO	FAV5_OV_PAYRATE
								( 점포코드
								, 적용년월시작
								, 적용년월종료
								, 구분
								, 등급타입
								, 업적구간시작
								, 업적구간종료
								, 지급율
								, 금액
								, 등록자
								, 등록일자
								, 수정자
								, 수정일자)
				
				VALUES		( @점포코드
								, @이번달		--고정
								, '999912'		--고정
								, @구분
								, @등급타입
								, @업적구간시작
								, @업적구간종료
								, @지급율
								, 0
								, @등록자
								, GETDATE()
								, @등록자
								, GETDATE()
								)

			END
		ELSE
			BEGIN

			SELECT	@수정년월 = 적용년월시작
			FROM		FAV5_OV_PAYRATE
			WHERE	점포코드 = @점포코드 
			AND		일련번호 = @SEQNO

			IF @수정년월 <> @이번달
			   BEGIN
					-- /// 기존거 날짜변경하고..
					UPDATE	FAV5_OV_PAYRATE
					SET		적용년월종료	= @전달
					,		수정자			= @등록자
					,		수정일자		= GETDATE()
					WHERE	일련번호		= @SEQNO

				   INSERT INTO	FAV5_OV_PAYRATE
								( 점포코드
								, 적용년월시작
								, 적용년월종료
								, 구분
								, 등급타입
								, 업적구간시작
								, 업적구간종료
								, 지급율
								, 금액
								, 등록자
								, 등록일자
								, 수정자
								, 수정일자)
				
					VALUES		( @점포코드
								, @이번달
								, '999912'
								, @구분
								, @등급타입
								, @업적구간시작
								, @업적구간종료
								, @지급율
								, 0
								, @등록자
								, GETDATE()
								, @등록자
								, GETDATE()
								)
				END
			ELSE
				BEGIN
					UPDATE	FAV5_OV_PAYRATE
					SET		구분			= @구분
					,		등급타입		= @등급타입
					,		업적구간시작	= @업적구간시작
					,		업적구간종료	= @업적구간종료
					,		지급율			= @지급율
					,		금액			= 0
					,		수정자			= @등록자
					,		수정일자		= GETDATE()
					WHERE	일련번호		= @SEQNO
				END
		END
	ELSE IF @MOD = 'D'
		BEGIN
			 SELECT	@수정년월 = 적용년월시작
			   FROM		FAV5_OV_PAYRATE
			   WHERE	점포코드 = @점포코드 
			   AND		일련번호 = @SEQNO
		END
END
