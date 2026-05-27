


/***********************************************************************
                         GA규정 자료 저장

 1.내용 : 지급기준 환경 설정(본사) - 저장(수수료별 시책기준지급율)
 2.기준 테이블 : 
 3.타켓 테이블 : 

 9.작업일자/자 : 2019.02.26 백성흠

 10.기타 참고사항
 -- select *  from Pay_수수료시책기준지급율
 
 -- EXEC P_PayStandardSetPgm_지급기준환경설정_본사_저장_F6_MFS
************************************************************************/
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_F6_MFS]
  @MOD			    AS NVARCHAR(2) 
 ,@일련번호		    AS BIGINT
 ,@점포코드		    AS	NVARCHAR(10)
 ,@적용년월시작		AS	NVARCHAR(6)
 ,@적용년월종료		AS	NVARCHAR(6)
 ,@수수료코드		AS	NVARCHAR(10) 
 ,@업적구간시작     AS NUMERIC(18, 0)
 ,@업적구간종료     AS NUMERIC(18, 0) 
 ,@업적차월시작     AS NUMERIC(10, 0)
 ,@업적차월종료     AS NUMERIC(10, 0) 
 ,@지급액			AS NUMERIC(10, 0) 
 ,@변경여부		    AS NVARCHAR(1)
 ,@등록자		    AS NVARCHAR(10)

AS
BEGIN

DECLARE	@수정년월	AS NVARCHAR(6)
,		@이번달		AS NVARCHAR(6)
,		@전달		AS NVARCHAR(6)
	 
	SET NOCOUNT ON;

	SET @이번달 = CONVERT(CHAR(6),GETDATE(),112);
	SET @전달   = CONVERT(CHAR(6),DATEADD(MONTH,-1,GETDATE()),112);

	IF @MOD = 'IU'
		IF ISNULL(@일련번호,'') = ''
			BEGIN
				-- 신규들어오는거 등록.
				INSERT INTO	Pay_수수료시책기준지급율
								( 점포코드
								, 적용년월시작
								, 적용년월종료
								, 수수료코드
								, 업적구간시작
								, 업적구간종료
								, 업적차월시작
								, 업적차월종료
								, 지급액
								, 등록자
								, 등록일자
								)				
				VALUES		( @점포코드
							, @적용년월시작
							, @적용년월종료
							, @수수료코드
							, @업적구간시작
							, @업적구간종료
                            , @업적차월시작
                            , @업적차월종료
							, @지급액						
							, @등록자
							, GETDATE()
							)

			END
		ELSE
			BEGIN
					UPDATE	Pay_수수료시책기준지급율
					SET		점포코드		= @점포코드					
					,		적용년월시작	= @적용년월시작
					,		적용년월종료	= @적용년월종료
					,		수수료코드		= @수수료코드
					,		업적구간시작	= @업적구간시작
					,		업적구간종료	= @업적구간종료
					,		업적차월시작	= @업적차월시작
					,		업적차월종료	= @업적차월종료
					,		지급액			= @지급액
					,		수정자			= @등록자
					,		수정일자		= GETDATE()
					WHERE	일련번호		= @일련번호
		END
END


