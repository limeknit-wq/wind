-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.14
-- Description:	점포_자산비품관리_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_자산비품관리_저장]
  @작업구분		AS VARCHAR(2)	= ''
, @일련번호		AS BIGINT		= 0
, @구분			AS VARCHAR(10)	= ''
, @구분상세		AS VARCHAR(10)	= ''
, @구분상세2	AS VARCHAR(10)	= ''  --추가
, @항목			AS VARCHAR(10)	= ''
, @자산번호		AS VARCHAR(20)	= ''
, @구입년월		AS VARCHAR(10)	= ''
, @사용부서		AS VARCHAR(20)	= ''
, @사용사원코드 AS VARCHAR(10)  = ''
, @상태			AS VARCHAR(10)	= ''
, @담당사원코드 AS VARCHAR(10)  = ''
, @비고			AS VARCHAR(200)	= ''
, @등록사원코드 AS VARCHAR(10)  = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	IF @작업구분 = 'I'
	BEGIN
		
		UPDATE	A
		SET		  구분			= @구분
				, 구분상세		= @구분상세
				, 구분상세2		= @구분상세2
				, 항목			= @항목
				, 자산번호		= @자산번호
				, 구입년월		= @구입년월
				, 사용부서		= @사용부서
				, 사용사원코드	= @사용사원코드
				, 상태			= @상태
				, 담당사원코드	= @담당사원코드
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	점포_자산비품관리 A
		WHERE	일련번호 = @일련번호

		IF @@ROWCOUNT = 0
		BEGIN
			
			IF @구분상세 = '본사'
			BEGIN
				DECLARE  @MaxNum int = 0
					,@구입순서 VARCHAR(4) = ''

				SET @MaxNum = isnull((SELECT MAX(CONVERT(INT,RIGHT(자산번호,4))) 
									  FROM	점포_자산비품관리 
									  WHERE 구분 = '본사' 
									  AND	LEN(자산번호) = 16 ),0)+1;

				IF @MAXNUM > 9999
				BEGIN
					RAISERROR('구입순서는 최대 9999입니다.',16, 1, '', '', '')
					RETURN
				END

				SET @구입순서 = RIGHT('0000'+CONVERT(VARCHAR(4),@MAXNUM),4);

				SET @자산번호 = 'MEGA-'+LEFT(@구입년월,4)+'-'+@항목+'-'+@구입순서;
			END
			
			INSERT INTO 점포_자산비품관리(
				구분, 구분상세, 구분상세2, 항목, 자산번호, 구입년월, 사용부서, 사용사원코드, 상태, 담당사원코드, 비고, 등록사원코드
			)
			VALUES(
				@구분, @구분상세, @구분상세2, @항목, @자산번호, @구입년월, @사용부서, @사용사원코드, @상태, @담당사원코드, @비고, @등록사원코드
			)
		END

	END

	IF @작업구분 = 'D'
	BEGIN
		DELETE	A
		FROM	점포_자산비품관리 A
		WHERE	일련번호 = @일련번호
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
    
END
