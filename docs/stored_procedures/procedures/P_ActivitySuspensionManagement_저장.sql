-- =============================================
-- Author:		김정기
-- Create date: 2019.01.14
-- Description:	활동중지대상자관리

-- exec P_ActivitySuspensionManagement_저장  'I', '09012004', '20190115', '01', 'Y', '01', '3', '20190115', '02', '비고', 'admin', 'admin'
			
-- =============================================
CREATE PROCEDURE [dbo].[P_ActivitySuspensionManagement_저장]
	 @구분				VARCHAR (1)	= 'I'	
	, @사원코드			VARCHAR(10)	= ''	
	, @신청일자			VARCHAR(8)	= ''	
	, @영업정지여부		VARCHAR(1)	= ''	
	, @활동중지사유		VARCHAR(2)	= ''	
	, @활동중지개월		VARCHAR(3)	= ''	
	, @활동중지시작일	VARCHAR(8)	= ''	
	, @활동중지종료일	VARCHAR(8)	= ''	
	, @강제해제일자		VARCHAR(8)	= ''	
	, @강제해제처리자	VARCHAR(10)	= ''	
	, @연장신청일자		VARCHAR(8)	= ''	
	, @연장신청자		VARCHAR(10)	= ''	
	, @첨부파일명		VARCHAR(50)	= ''	
	, @첨부파일경로		VARCHAR(100)= ''	
	, @활동중지해제일자	VARCHAR(8)	= ''	
	, @승인상태			VARCHAR(2)	= ''	
	, @승인사원코드		VARCHAR(10) = ''
	, @비고				VARCHAR(100)= ''	
	, @등록사원코드		VARCHAR(10)	= ''	
	, @수정사원코드		VARCHAR(10)	= ''	

AS
BEGIN

   -- alert : 활동중지 해제월이 동일한 자료가 있습니다.  select * FROM 사원_활동중지관리 WHERE	사원코드 = @사원코드 and left(활동중지해제일자,6) = left(@활동중지해제일자,6)  

	SET NOCOUNT ON;

	SET	@사원코드			= ISNULL(@사원코드,'')	
	SET	@신청일자			= ISNULL(@신청일자,'')	
	SET	@영업정지여부		= ISNULL(@영업정지여부,'')	
	SET	@활동중지사유		= ISNULL(@활동중지사유,'')	
	SET	@활동중지개월		= ISNULL(@활동중지개월,'')
	SET	@활동중지시작일		= ISNULL(@활동중지시작일,'')
	SET	@활동중지종료일		= ISNULL(@활동중지종료일,'')	
	SET	@강제해제일자		= ISNULL(@강제해제일자,'')	
	SET	@강제해제처리자		= ISNULL(@강제해제처리자,'')		
	SET	@연장신청일자		= ISNULL(@연장신청일자,'')		
	SET	@연장신청자			= ISNULL(@연장신청자,'')	
	SET	@첨부파일명			= ISNULL(@첨부파일명,'')	
	SET	@첨부파일경로		= ISNULL(@첨부파일경로,'')	
	SET	@활동중지해제일자	= ISNULL(@활동중지해제일자,'')	
	SET	@승인상태			= ISNULL(@승인상태,'')
	SET	@승인사원코드		= ISNULL(@승인사원코드,'')
	SET	@비고				= ISNULL(@비고,'')		
	
	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_활동중지관리
					WHERE	사원코드 = @사원코드
					AND		신청일자 = @신청일자
					AND		승인상태 = '02'
					AND		강제해제일자 <> ''
		)BEGIN
			RAISERROR('승인 된 사원은 수정불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		영업정지여부		= @영업정지여부
				, 활동중지사유		= @활동중지사유
				, 활동중지개월		= @활동중지개월
				, 활동중지시작일	= @활동중지시작일
				, 활동중지종료일	= @활동중지종료일
				, 첨부파일명		= @첨부파일명
				, 첨부파일경로		= @첨부파일경로
				, 활동중지해제일자	= @활동중지해제일자
				, 승인상태			= @승인상태
				, 승인사원코드		= @승인사원코드
				, 비고				= @비고
				, 수정사원코드		= @수정사원코드
				, 수정일자			= GETDATE()
		FROM	사원_활동중지관리 AS A
		WHERE	사원코드 = @사원코드
		AND		신청일자 = @신청일자

		IF @강제해제일자 <> ''
		BEGIN
			UPDATE	A
			SET		활동중지해제일자 = @강제해제일자
					,강제해제일자	 = @강제해제일자
					,강제해제처리자	 = @강제해제처리자
					, 수정사원코드		= @수정사원코드
					, 수정일자			= GETDATE()
			FROM	사원_활동중지관리 AS A
			WHERE	사원코드 = @사원코드
			AND		신청일자 = @신청일자
		END

		IF @승인상태 = '02'
		BEGIN
			UPDATE	A
			SET		승인상태		= '02'
					, 승인사원코드	= @수정사원코드
					, 수정사원코드		= @수정사원코드
					, 수정일자			= GETDATE()
			FROM	사원_활동중지관리 AS A
			WHERE	신청일자 = @신청일자
			AND		사원코드 = @사원코드
		END

	END -- END OF IF @구분 : 'U'

	IF @구분 = 'I'
	BEGIN
		IF EXISTS ( SELECT	'X' 
					FROM	사원_활동중지관리
					WHERE	사원코드 = @사원코드
					AND		신청일자 = @신청일자
		)BEGIN
			RAISERROR('신청일자가 동일한 사원이 있습니다.',16, 1, '', '', '')
			RETURN;
		END

		INSERT INTO 사원_활동중지관리(
			사원코드, 신청일자, 영업정지여부, 활동중지사유, 활동중지개월, 활동중지시작일, 활동중지종료일, 강제해제일자, 강제해제처리자
			, 첨부파일명, 첨부파일경로, 활동중지해제일자, 승인상태, 승인사원코드, 비고, 등록사원코드, 수정사원코드
		)
		VALUES(
			@사원코드, @신청일자, @영업정지여부, @활동중지사유, @활동중지개월, @활동중지시작일, @활동중지종료일, '', ''
			, @첨부파일명, @첨부파일경로, @활동중지해제일자, @승인상태, @승인사원코드, @비고, @등록사원코드, @수정사원코드
		)
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_활동중지관리 AS A
					WHERE	사원코드 = @사원코드
					AND		신청일자 = @신청일자
					AND		승인상태 = '02'
		)BEGIN
			RAISERROR('승인 된 사원은 삭제불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_활동중지관리 AS A
		WHERE	사원코드 = @사원코드
		AND		신청일자 = @신청일자
    END

END
