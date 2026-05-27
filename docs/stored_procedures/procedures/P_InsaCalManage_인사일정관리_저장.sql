-- =============================================
-- Author:		김진영
-- Create date: <Create Date,,>
-- Description:SELECT * FROM 사원_인사일정표	


-- SELECT * FROM SY_HRCODE WHERE CL_CODE = 'HU267' -- 일정구분
-- =============================================
CREATE PROCEDURE [dbo].[P_InsaCalManage_인사일정관리_저장]
	@구분			VARCHAR(2)		= ''
,	@일련번호		INT				= 0
,	@일정구분		VARCHAR(10)		= '' 
,	@일정년월		VARCHAR(6)		= ''
,	@보험사코드		VARCHAR(10)		= ''
,	@차수			INT				= 0
,	@처리일자		VARCHAR(8)		= ''
,	@신청시작일자	VARCHAR(8)		= ''
,	@신청종료일자	VARCHAR(8)		= ''
,	@접수명			VARCHAR(100)	= ''
,	@달력표기일자	VARCHAR(8)		= ''
,	@달력표기		VARCHAR(60)		= ''
,	@비고			VARCHAR(300)	= ''
,	@본사서류도착일	VARCHAR(8)		= ''
,	@이사회승인일	VARCHAR(8)		= ''
,	@등록수정사번	VARCHAR(10)		= ''


AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE
        @S메세지 VARCHAR(MAX) = ''

    SET @S메세지 = ''

    -- 에러메세지 처리 시작 ****************************************************

    -- 위촉인경우 위촉관리프로그램 체크
    IF EXISTS(SELECT 'X' FROM 사원_위촉관리_신청 WITH(NOLOCK) WHERE 신청일련번호 = @일련번호)
    BEGIN
        IF @구분 = 'A'
        BEGIN
            SET @S메세지 = '해당 위촉정보로 진행된 내용이 존재하여 삭제할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        END 
        
        -- 일정구분 변경여부 체크
        IF @일정구분 <> (SELECT 일정구분 FROM 사원_인사일정표 WITH(NOLOCK) WHERE 일련번호 = @일련번호)
        BEGIN
            SET @S메세지 = '해당 위촉정보로 진행된 내용이 존재하여 일정구분을 변경할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        END 
    END -- END OF IF

	-- 보험사소속이동신청 보험사소속이동신청프로그램 체크
    IF EXISTS(SELECT 'X' FROM 사원_보험사소속이동상세 WITH(NOLOCK) WHERE 신청일련번호 = @일련번호)
    BEGIN
        IF @구분 = 'C'
        BEGIN
            SET @S메세지 = '해당 보험사정보로 진행된 내용이 존재하여 삭제할 수 없습니다.'+CHAR(13)+'[접수명 : '+@접수명+']'
        END 
        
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

    -- 에러메세지 처리 종료 ****************************************************

	IF @구분 = 'IU'
	BEGIN
		UPDATE	사원_인사일정표
		SET		처리일자			= @처리일자		
		,		신청시작일자		= @신청시작일자	
		,		신청종료일자		= @신청종료일자	
		,		접수명				= @접수명			
		,		달력표기일자		= @달력표기일자	
		,		달력표기			= @달력표기
		,		비고				= @비고		
		,		본사서류도착일		= @본사서류도착일	
		,		이사회승인일		= @이사회승인일	

		,		수정사원코드		= @등록수정사번          
		,		수정일자			= GETDATE()

		WHERE	일련번호 = @일련번호
		AND		일정구분 = @일정구분
		AND		일정년월 = @일정년월
		AND		보험사코드 = @보험사코드
		AND		차수 = @차수

		IF @@ROWCOUNT <= 0 
		BEGIN
			INSERT INTO 사원_인사일정표 (
				일정구분		
				, 일정년월		
				, 보험사코드		
				, 차수			
				, 처리일자		
				, 신청시작일자	
				, 신청종료일자	
				, 접수명			
				, 달력표기일자	
				, 달력표기
				, 비고		
				, 본사서류도착일	
				, 이사회승인일	

				, 등록사원코드		
				, 등록일자       	
				, 수정사원코드		
				, 수정일자				
			) VALUES (
				@일정구분		
				, @일정년월		
				, @보험사코드		
				, @차수			
				, @처리일자		
				, @신청시작일자	
				, @신청종료일자	
				, @접수명			
				, @달력표기일자	
				, @달력표기	
				, @비고	
				, @본사서류도착일	
				, @이사회승인일	
				         	
				, @등록수정사번		
				, GETDATE()         	
				, @등록수정사번		
				, GETDATE()
				
			)
		END

	END -- END OF IU

	IF @구분 = 'D'

		DELETE FROM 사원_인사일정표
		WHERE	일련번호 = @일련번호
		AND		일정구분 = @일정구분
		AND		일정년월 = @일정년월
		AND		보험사코드 = @보험사코드
		AND		차수 = @차수	

END
