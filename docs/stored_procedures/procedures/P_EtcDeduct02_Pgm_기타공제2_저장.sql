-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.07
-- Description:	기타공제2 조회

-- EXEC P_EtcDeduct02_Pgm_기타공제2_조회 '','','','',''

-- DROP PROCEDURE P_EtcDeduct02_Pgm_기타공제2_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_EtcDeduct02_Pgm_기타공제2_저장]
@MOD		AS NVARCHAR(2)
,@업적년월	AS NVARCHAR(8)
,@일련번호	AS BIGINT
,@점포코드	AS NVARCHAR(10)
,@항목구분  AS NVARCHAR(10)
,@입력구분	AS NVARCHAR(10) 
,@회차		AS INT
,@공제금액	AS NUMERIC(18,0)
,@공제내용	AS NVARCHAR(100)
,@비고		AS NVARCHAR(100)
,@상태		AS NVARCHAR(10)

,@NO_REGIST AS NVARCHAR(10)
AS
BEGIN

	SET NOCOUNT ON;
	
	IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
								SELECT	1
								FROM	지사공제_기타공제2
								WHERE	업적년월	=	@업적년월
			        			AND		일련번호	=	@일련번호
								)
					INSERT INTO 지사공제_기타공제2( 
			            		 업적년월, 점포코드, 항목구분, 입력구분, 회차, 공제금액, 공제내용, 비고, 상태, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
						 VALUES ( 
								@업적년월
								, @점포코드
								, @항목구분
								, @입력구분
								, @회차
								, @공제금액	
								, @공제내용
								, @비고
								, @상태
								, @NO_REGIST
								, GETDATE()
								, @NO_REGIST
								, GETDATE()
								)
			
				 ELSE
					UPDATE	지사공제_기타공제2
					   SET	 회차			=	@회차
					        , 점포코드      =   @점포코드
							, 공제금액		=	@공제금액
							, 공제내용		=	@공제내용
							, 비고			=	@비고
							, 상태			=	@상태
							, 수정사원코드	=	@NO_REGIST
							, 수정일자		=	GETDATE()
					
					WHERE	업적년월	=	@업적년월
					AND		일련번호	=	@일련번호
			END
			
	IF @MOD = 'D'
		BEGIN
			DELETE FROM 지사공제_기타공제2
			WHERE 
				 업적년월		= @업적년월
				 AND 일련번호	= @일련번호
		END
		
    
END

