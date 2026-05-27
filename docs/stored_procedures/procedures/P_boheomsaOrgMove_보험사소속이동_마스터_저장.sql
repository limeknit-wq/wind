-- =============================================
-- Author:		김정기
-- Create date: 2019-12-03
-- Description:	보험사소속이동신청 마스터 저장

-- exec P_boheomsaOrgMove_보험사소속이동_마스터_저장 3,NULL,N'201912',N'ISR101',1
-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_마스터_저장]
	@구분				VARCHAR(1)	 = ''	
	, @일련번호			INT			 = 0
	, @일정구분			VARCHAR(10)	 = ''
	, @일정년월			VARCHAR(6)	 = ''
	, @보험사코드		VARCHAR(10)	 = ''
	, @차수				INT			 = 0
	, @처리일자			VARCHAR(8)	 = ''
	, @신청시작일자		VARCHAR(8)	 = ''
	, @신청종료일자		VARCHAR(8)	 = ''
	, @접수명			VARCHAR(100) = ''
	, @달력표기일자		VARCHAR(8)	 = ''
	, @달력표기			VARCHAR(10)	 = ''
	, @비고				VARCHAR(300) = ''
	, @본사서류도착일	VARCHAR(8)	 = ''
	, @이사회승인일		VARCHAR(8)	 = ''
	, @등록사원코드		VARCHAR(10)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
        @S메세지 VARCHAR(MAX) = ''

    SET @S메세지 = ''

    -- 에러메세지 처리 시작 ****************************************************
	-- 보험사소속이동신청 보험사소속이동신청프로그램 체크
    IF EXISTS(SELECT 'X' FROM 사원_보험사소속이동상세 WITH(NOLOCK) WHERE 신청일련번호 = @일련번호)
    BEGIN

	--	SET @S메세지 = '해당 보험사정보로 진행된 내용이 존재하여 삭제할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        
        -- 일정구분 변경여부 체크
        IF @일정구분 <> (SELECT 일정구분 FROM 사원_인사일정표 WITH(NOLOCK) WHERE 일련번호 = @일련번호)
        BEGIN
            SET @S메세지 = '해당 보험사정보로 진행된 내용이 존재하여 일정구분을 변경할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        END

    END -- END OF IF

    IF @S메세지 <> ''
    BEGIN
        RAISERROR(@S메세지,16, 1, '', '', '')
        RETURN
    END -- END OF IF


	IF @구분 = 'U'
	BEGIN
		
		UPDATE	A
		SET		처리일자			= @처리일자
				, 신청시작일자		= @신청시작일자
				, 신청종료일자		= @신청종료일자
				, 접수명			= @접수명
				, 달력표기일자		= @달력표기일자
				, 달력표기			= @달력표기
				, 비고				= @비고
				, 본사서류도착일	= @본사서류도착일
				, 이사회승인일		= @이사회승인일
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_인사일정표 AS A
		WHERE	일련번호 = @일련번호
		AND		일정구분 = @일정구분
		AND		일정년월 = @일정년월
		AND		보험사코드 = @보험사코드
		AND		차수 = @차수
		
	END

	IF @구분 = 'I'
	BEGIN			
		
		INSERT INTO 사원_인사일정표(
			일정구분, 일정년월, 보험사코드, 차수, 처리일자, 신청시작일자, 신청종료일자, 접수명
			, 달력표기일자, 달력표기, 비고, 본사서류도착일, 이사회승인일, 등록사원코드, 등록일자
		)
		VALUES(
			'C', @일정년월, @보험사코드, @차수, @처리일자, @신청시작일자, @신청종료일자, @접수명
			, @달력표기일자, @달력표기, @비고, @본사서류도착일, @이사회승인일, @등록사원코드, GETDATE()
		)

	END

	IF @구분 = 'D'
	BEGIN		
		--IF EXISTS ( SELECT	'X' 
		--			FROM	사원_인사일정표
		--			WHERE	신청일련번호 = @신청일련번호
		--			AND		신청년월	 = @신청년월
		--			AND		보험사코드	 = @보험사코드
		--			AND		신청차수	 = @신청차수
		--)BEGIN
		--	RAISERROR('마감된 데이터 입니다. [삭제불가]',16, 1, '', '', '')
		--	RETURN;
		--END
		IF EXISTS(SELECT 'X' FROM 사원_보험사소속이동상세 WITH(NOLOCK) WHERE 신청일련번호 = @일련번호)
		BEGIN

			SET @S메세지 = '해당 보험사정보로 진행된 내용이 존재하여 삭제할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        END
		DELETE	A
		FROM	사원_인사일정표 AS A
		WHERE	일련번호 = @일련번호
		AND		일정구분 = 'C'
		AND		일정년월 = @일정년월
		AND		보험사코드 = @보험사코드
		AND		차수 = @차수

	END


    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
