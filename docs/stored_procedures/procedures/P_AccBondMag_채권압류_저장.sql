





-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.22
-- Description:	채권압류 내역 저장

-- P_AccBondMag_채권압류_저장 '','','','','','','','','','',
-- =============================================
CREATE PROCEDURE [dbo].[P_AccBondMag_채권압류_저장]
@MOD					AS VARCHAR(2)
,@gbn					AS VARCHAR(2)	--M: 메인, DT:상세
--경리_외부채권압류관리
, @기준년월				AS VARCHAR(6)
, @사원코드				AS VARCHAR(10)
, @사건번호				AS VARCHAR(30)
, @접수일자				AS VARCHAR(8)
, @청구금액				AS NUMERIC(18, 0)
, @압류상태				AS VARCHAR(3)		--IS1424(채권압류상태, 01:압류진행,02:압류해제)
, @압류구분				AS VARCHAR(3)		--IS1425(채권압류구분, 01:전액공제,02:정액공제,03:최저생계비)
, @월정액대상액			AS NUMERIC(18, 0)
, @당월차인지급액		AS NUMERIC(18, 0)
, @압류누계				AS NUMERIC(18, 0)
, @압류잔액				AS NUMERIC(18, 0)
, @해제일자				AS VARCHAR(8)
, @지급일자				AS VARCHAR(8)
, @지급금액				AS NUMERIC(18, 0)
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME

--경리_외부채권압류관리_상세
, @압류일련번호			AS INT
, @압류년월				AS VARCHAR(6)
, @수수료발생액			AS NUMERIC(18, 0)
, @당월청구금액			AS NUMERIC(18, 0)
, @당월압류금액			AS NUMERIC(18, 0)
, @처리일자				AS VARCHAR(8)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
	declare @error varchar(200)
		IF @gbn = 'M'
		BEGIN
			IF NOT EXISTS (	--중복체크
						SELECT '1'
						FROM 경리_외부채권압류관리
						WHERE 기준년월 = @기준년월
						  AND 사원코드 = @사원코드 
						  AND 사건번호 = @사건번호
			)
			BEGIN
				INSERT INTO 
					경리_외부채권압류관리 
				( 
					기준년월		, 사원코드	, 사건번호		, 접수일자			, 청구금액		
					, 압류상태		, 압류구분	, 월정액대상액	, 당월차인지급액	, 압류누계		
					, 압류잔액		, 해제일자	, 지급일자		, 지급금액			, 등록사원코드	
					, 등록일자	
				) VALUES (
					@기준년월		, @사원코드	, @사건번호			, @접수일자			, @청구금액		
					, @압류상태		, @압류구분	, @월정액대상액		, @당월차인지급액	, @압류누계		
					, @압류잔액		, @해제일자	, @지급일자			, @지급금액			, @등록사원코드	
					, GETDATE()
				)
			END--IF NOT EXISTS

			ELSE IF EXISTS (
						SELECT '1'
						FROM 경리_외부채권압류관리
						WHERE 기준년월 = @기준년월
						  AND 사원코드 = @사원코드 
						  AND 사건번호 = @사건번호
			)
			BEGIN
				SET @error = '이미 등록되어있는 채권압류 정보입니다.'
				RAISERROR(@error,16,1)
			END--ELSE IF EXISTS
		END--IF @gbn = 'M'

		IF @gbn = 'DT'
		BEGIN
			IF NOT EXISTS ( --중복체크
						SELECT '1'
						FROM 경리_외부채권압류관리_상세
						WHERE 압류년월		= @압류년월
						  AND 압류구분		= @압류구분 
						  AND 사원코드		= @사원코드
						  AND 압류일련번호	= @압류일련번호
			)
			BEGIN
				INSERT INTO 
					경리_외부채권압류관리_상세 
				( 
					압류일련번호	, 사원코드		, 압류년월		, 압류구분		, 수수료발생액	
					, 당월청구금액	, 당월압류금액	, 처리일자		, 등록사원코드	, 등록일자
				) VALUES (
					@압류일련번호	,@사원코드		, LEFT(@압류년월,6)	, @압류구분		, @수수료발생액
					, @당월청구금액	, @당월압류금액	, @처리일자			, @등록사원코드	, GETDATE()
				)
			END--IF NOT EXISTS

			ELSE IF EXISTS ( --중복체크
						SELECT '1'
						FROM 경리_외부채권압류관리_상세
						WHERE 압류년월		= @압류년월
						  AND 압류구분		= @압류구분 
						  AND 사원코드		= @사원코드
						  AND 압류일련번호	= @압류일련번호
			)
			BEGIN
				SET @error = '이미 등록되어있는 채권압류 상세정보입니다.'
				RAISERROR(@error,16,1)
			END--ELSE IF EXISTS
		END--IF @gbn = 'DT'
	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		IF @gbn = 'M'
		BEGIN
			UPDATE 
				경리_외부채권압류관리
			SET 
				접수일자 = @접수일자			, 청구금액 = @청구금액				, 압류상태 = @압류상태		, 압류구분 = @압류구분			
				, 월정액대상액 = @월정액대상액	, 당월차인지급액 = @당월차인지급액	, 압류누계 = @압류누계		, 압류잔액 = @압류잔액			
				, 해제일자 = @해제일자			, 지급일자 = @지급일자				, 지급금액 = @지급금액		, 수정사원코드 = @수정사원코드	
				, 수정일자 = GETDATE()
			WHERE 기준년월 = @기준년월
			  AND 사원코드 = @사원코드 
			  AND 사건번호 = @사건번호
		END

		IF @gbn = 'DT'
		BEGIN
			UPDATE 
				경리_외부채권압류관리_상세
			SET 
				수수료발생액 = @수수료발생액	, 당월청구금액 = @당월청구금액	, 당월압류금액 = @당월압류금액
				, 처리일자 = @처리일자			, 수정사원코드 = @수정사원코드	, 수정일자 = GETDATE()
			WHERE 압류년월 	= @압류년월
			  AND 압류구분 	= @압류구분 
			  AND 사원코드 	= @사원코드
			  AND 압류일련번호	= @압류일련번호
		END
	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN
		IF @gbn = 'M'
		BEGIN
			BEGIN
				IF EXISTS (	--메인 데이터 삭제시 상세 삭제 후 메인삭제 진행
						SELECT '1'
						FROM 경리_외부채권압류관리_상세
						WHERE 압류일련번호	= @압류일련번호
				)
				DELETE 
				경리_외부채권압류관리_상세 
				WHERE 압류일련번호	= @압류일련번호
			END
			
			BEGIN
				DELETE 
					경리_외부채권압류관리 
				WHERE 압류일련번호	= @압류일련번호
			END
			
		END
		
		IF @gbn = 'DT'
		BEGIN
			DELETE 
				경리_외부채권압류관리_상세 
			WHERE 압류년월 	= @압류년월
			  AND 압류구분 	= @압류구분 
			  AND 사원코드 	= @사원코드
			  AND 압류일련번호	= @압류일련번호
		END
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
