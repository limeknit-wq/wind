-- =============================================
-- Author:		김정기
-- Create date: 2019-12-17
-- Description:	보험사소속이동신청 디테일 저장

--		update a
--		set		사업단_처리상태 = '01'
--				,사업단_처리내용 = ''
--				,사업단_처리상태일자 = ''
--				,본사_처리상태 = ''
--				,본사_처리내용 = ''
--				,본사_처리상태일자 = ''
--		from 사원_보험사소속이동상세 as a
--		where 사원코드 = 'M830537'




-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_디테일_저장]	--					exec P_boheomsaOrgMove_보험사소속이동_디테일_저장
	@구분					VARCHAR(1)	 = ''							--	 'u'			'u'
	, @일련번호				INT			 = 0							--	,14				,14
	, @신청일련번호			INT			 = 0							--	,15				,15
	, @신청일자				VARCHAR(8)	 = ''							--	,N'20200319'	,N'20200319'
	, @사원코드				VARCHAR(10)	 = ''							--	,N'M830537'		,N'M830537'
	, @현소속지점코드		VARCHAR(10)	 = ''							--	,N'0000000280'	,N'0000000280'
	, @변경후지점코드		VARCHAR(10)	 = ''							--	,N'3031'		,N'3031'
	, @동일사업단여부		VARCHAR(2)	 = ''							--	,NULL			,NULL
	, @동일사업단사유		VARCHAR(100) = ''							--	,NULL			,NULL
	, @사업단_처리상태		VARCHAR(10)	 = ''							--	,N'01'			,N'01'
	, @사업단_처리상태일자	VARCHAR(8)	 = ''							--	,N'20200324'	,N''
	, @사업단_처리내용		VARCHAR(100) = ''							--	,N''			,N''
	, @본사_처리상태		VARCHAR(10)	 = ''							--	,N'02'			,N'02'
	, @본사_처리상태일자	VARCHAR(8)	 = ''							--	,N'20200324'	,N''
	, @본사_처리내용		VARCHAR(100) = ''							--	,N''			,N''
	, @등록사원코드			VARCHAR(10)	 = ''							--	,N'admin'		,N'admin'
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@조직권한코드 VARCHAR(10) = ''

	SELECT @조직권한코드 = 조직권한코드 FROM 사원마스터V WHERE 사원코드 = @등록사원코드

	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세
					WHERE	일련번호	 = @일련번호
					AND		신청일련번호 = @신청일련번호
					AND		신청일자	 = @신청일자
					AND		사원코드	 = @사원코드
					AND		본사_처리상태	<> ''
		)
		AND
		@조직권한코드 <> '00' --본사아니면
		BEGIN
			RAISERROR('이미 본사에서 처리 된 사원은 불가능합니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세
					WHERE	일련번호			= @일련번호
					AND		신청일련번호		= @신청일련번호
					AND		신청일자			= @신청일자
					AND		사원코드			= @사원코드
					AND		사업단_처리상태		= '01'
					AND		본사_처리상태		<> ''
		) AND		ISNULL(@본사_처리상태,'') <> ''
		BEGIN
			RAISERROR('사업단 처리상태가 "신청" 중이라 불가능합니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END
		
		--IF EXISTS ( SELECT	'X' 
		--			FROM	사원_보험사소속이동상세
		--			WHERE	일련번호		= @일련번호
		--			AND		신청일련번호	= @신청일련번호
		--			AND		신청일자		= @신청일자
		--			AND		사원코드		= @사원코드
		--			AND		본사_처리상태	= '02'
		--)BEGIN
		--	RAISERROR('본사에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
		--	RETURN;
		--END

		UPDATE	A
		SET		현소속지점코드			= @현소속지점코드
				, 변경후지점코드		= @변경후지점코드
				, 동일사업단여부		= @동일사업단여부
				, 동일사업단사유		= @동일사업단사유
				, 사업단_처리상태		= @사업단_처리상태
				, 사업단_처리상태일자	= CONVERT(VARCHAR(8),GETDATE(),112)
				, 사업단_처리내용		= @사업단_처리내용
				, 본사_처리상태			= @본사_처리상태 
				, 본사_처리상태일자		= CONVERT(VARCHAR(8),GETDATE(),112)
				, 본사_처리내용			= @본사_처리내용
				, 수정사원코드			= @등록사원코드
				, 수정일자				= GETDATE()
		FROM	사원_보험사소속이동상세 AS A
		WHERE	일련번호	 = @일련번호
		AND		신청일련번호 = @신청일련번호
		AND		신청일자	 = @신청일자
		AND		사원코드	 = @사원코드

		
		--IF @사업단_처리상태 <> ''-- AND @본사_처리상태 = ''  -- 사업단 승인처리
		--BEGIN
		--
		--	UPDATE	A
		--	SET		사업단_처리상태			= @사업단_처리상태
		--			, 사업단_처리상태일자	= CONVERT(VARCHAR(8),GETDATE(),112)
		--			, 사업단_처리내용		= @사업단_처리내용
		--			, 수정사원코드			= @등록사원코드
		--			, 수정일자				= GETDATE()
		--	FROM	사원_보험사소속이동상세 AS A
		--	WHERE	일련번호	 = @일련번호
		--	AND		신청일련번호 = @신청일련번호
		--	AND		신청일자	 = @신청일자
		--	AND		사원코드	 = @사원코드
		--END
		--
		--IF @본사_처리상태 <> '' -- 본사 승인처리
		--BEGIN
		--	--최종승인
		--	UPDATE	A
		--	SET		본사_처리상태		= @본사_처리상태 
		--			, 본사_처리상태일자	= CONVERT(VARCHAR(8),GETDATE(),112)
		--			, 본사_처리내용		= @본사_처리내용
		--			, 수정사원코드		= @등록사원코드
		--			, 수정일자			= GETDATE()
		--	FROM	사원_보험사소속이동상세 AS A
		--	WHERE	일련번호	 = @일련번호
		--	AND		신청일련번호 = @신청일련번호
		--	AND		신청일자	 = @신청일자
		--	AND		사원코드	 = @사원코드
		--
		--END

	END

	IF @구분 = 'I'
	BEGIN
		--IF EXISTS ( SELECT	'X' 
		--			FROM	사원_보험사소속이동상세
		--			WHERE	신청일련번호 = @신청일련번호
		--			AND		사원코드	 = @사원코드
		--)BEGIN
		--	RAISERROR('[보험사 소속이동신청 리스트]에 중복된 사원이 있습니다. [등록불가]',16, 1, '', '', '')
		--	RETURN;
		--END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세 A
					INNER JOIN 
							사원_인사일정표 B
					ON		A.신청일련번호 = B.일련번호
					WHERE	A.사원코드	 = @사원코드
					AND		B.일정구분 = 'C'
					AND		B.일련번호 = @신청일련번호
		) BEGIN
			RAISERROR('[보험사 소속이동신청 리스트]에 중복된 사원이 있습니다. [등록불가]',16, 1, '', '', '')
			RETURN;
		END
		
		INSERT INTO 사원_보험사소속이동상세(
			신청일련번호, 신청일자, 사원코드, 현소속지점코드, 변경후지점코드, 동일사업단여부, 동일사업단사유
			, 사업단_처리상태, 사업단_처리상태일자, 사업단_처리내용
			, 본사_처리상태, 본사_처리상태일자, 본사_처리내용, 등록사원코드, 등록일자
		)
		VALUES(
			@신청일련번호, @신청일자, @사원코드, @현소속지점코드, @변경후지점코드, @동일사업단여부, @동일사업단사유
			, @사업단_처리상태, @사업단_처리상태일자, @사업단_처리내용
			, @본사_처리상태, @본사_처리상태일자, @본사_처리내용, @등록사원코드, GETDATE()
		)

	END

	IF @구분 = 'D'
	BEGIN	
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세
					WHERE	일련번호	 = @일련번호
					AND		신청일련번호 = @신청일련번호
					AND		신청일자	 = @신청일자
					AND		사원코드	 = @사원코드
					AND		ISNULL(본사_처리상태,'') <> ''
		)
		BEGIN
			RAISERROR('이미 본사 처리 된 사원은 삭제불가능합니다.',16, 1, '', '', '')
			RETURN;
		END
		
		DELETE	A
		FROM	사원_보험사소속이동상세 AS A
		WHERE	일련번호	 = @일련번호
		AND		신청일련번호 = @신청일련번호
		AND		신청일자	 = @신청일자
		AND		사원코드	 = @사원코드

	END


    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
