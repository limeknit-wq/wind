-- =============================================
-- Author:		김진영
-- Create date: 2019.12.18
-- Description:	후보자등록  - 승인처리
-- SELECT * FROM 사원_후보자_영업사원 WHERE 일련번호 =18
-- 	P_FpNewMember_입사신청서_승인 17,'20200103','M431752','02','','A',NULL,NULL,NULL,'admin','Y','test','20200110',NULL,NULL,'Y','Y','N','N','Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewMember_입사신청서_승인]
	@일련번호					BIGINT		= 0
	, @신청일자					VARCHAR(8)	= ''
	, @사원코드					VARCHAR(10)	= ''
	, @사업단_진행상태			VARCHAR(10)	= ''
	, @본사_진행상태			VARCHAR(10)	= ''
	, @승인구분					VARCHAR(2)	= ''
	, @사업단_미승인사유		VARCHAR(80) = ''
	, @본사_미승인사유			VARCHAR(80) = ''
	, @장애인구분				VARCHAR(2)	= ''
	, @생보협회_등록일자		VARCHAR(8)	= ''	
	, @손보협회_등록일자		VARCHAR(8)	= ''		
	, @등록사원코드				VARCHAR(10)	= ''

	, @상벌사항_유무			varchar(1)		= ''
	, @상벌사항_제재사항		varchar(100)  	= ''
	, @상벌사항_제재일자		varchar(8)		= ''
	, @상벌사항_사고시작일		varchar(8)		= ''
	, @상벌사항_사고종료일		varchar(8)		= ''
	, @상벌사항_사고사항  		varchar(5)	   	= ''
	, @위촉제한_신용리스크		varchar(1)     	= ''
	, @위촉제한_보험법위반		varchar(1)   	= ''
	, @위촉제한_이적횟수초과	varchar(1)		= ''
	, @위촉제한_보증보험		varchar(1)		= ''
	, @위촉제한_보험사기		varchar(1)		= ''	-- 20240116 추가
    , @위촉제한_제재이력        varchar(1)		= ''	-- 2025.02.19 추가
    , @위촉제한_이클린미제공    varchar(1)		= ''	-- 2025.02.19 추가

	, @협회_고유번호			VARCHAR(20)	= ''	
	, @생보협회_보험사			VARCHAR(8)	= ''	
	, @손보협회_보험사			VARCHAR(8)	= ''	
	, @생보협회_자격			VARCHAR(8)	= ''	
	, @손보협회_자격			VARCHAR(8)	= ''	
	, @생보협회_신청여부		VARCHAR(8)	= ''	
	, @손보협회_신청여부		VARCHAR(8)	= ''	
AS														
BEGIN											

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE   
		@MSG	VARCHAR(500)
	
	if @승인구분 = 'A' --사업단
	BEGIN
		if @사업단_진행상태 = '02' -- 승인시
		BEGIN

		
			UPDATE	A
			SET		A.사업단_진행상태		= @사업단_진행상태
					,A.사업단_승인완료일	= CONVERT(VARCHAR(10), GETDATE(),112)
					,A.사업단_승인자		= @등록사원코드 
					,A.사업단_미승인사유	= @사업단_미승인사유
					,A.상벌사항_유무		= @상벌사항_유무		
					,A.상벌사항_제재사항	= @상벌사항_제재사항	
					,A.상벌사항_제재일자	= @상벌사항_제재일자	
					,A.상벌사항_사고시작일	= @상벌사항_사고시작일	
					,A.상벌사항_사고종료일	= @상벌사항_사고종료일	
					,A.상벌사항_사고사항  	= @상벌사항_사고사항  	
					,A.위촉제한_신용리스크	= @위촉제한_신용리스크	
					,A.위촉제한_보험법위반	= @위촉제한_보험법위반	
					,A.위촉제한_이적횟수초과= @위촉제한_이적횟수초과
					,A.위촉제한_보증보험	= @위촉제한_보증보험
					,A.위촉제한_보험사기	= @위촉제한_보험사기	 -- 20240116 추가
                    ,A.위촉제한_제재이력	= @위촉제한_제재이력	 -- 2025.02.19 추가
                    ,A.위촉제한_이클린미제공= @위촉제한_이클린미제공 -- 2025.02.19 추가
					,A.필수서류체크			= 'Y'
					,수정사원코드			= @등록사원코드
					,수정일자				= GETDATE()
			FROM	사원_후보자_영업사원 AS A
			WHERE	일련번호 = @일련번호
			AND		신청일자 = @신청일자
			AND		사원코드 = @사원코드

		END ELSE -- 보류등
		BEGIN
			UPDATE	A
			SET		사업단_진행상태			= @사업단_진행상태
					,A.사업단_승인완료일	= CONVERT(VARCHAR(10), GETDATE(),112)
					,A.사업단_승인자		= @등록사원코드 
					,A.사업단_미승인사유	= @사업단_미승인사유
					,상벌사항_유무			= @상벌사항_유무		
					,상벌사항_제재사항		= @상벌사항_제재사항	
					,상벌사항_제재일자		= @상벌사항_제재일자	
					,상벌사항_사고시작일	= @상벌사항_사고시작일	
					,상벌사항_사고종료일	= @상벌사항_사고종료일	
					,상벌사항_사고사항  	= @상벌사항_사고사항  	
					,위촉제한_신용리스크	= @위촉제한_신용리스크	
					,위촉제한_보험법위반	= @위촉제한_보험법위반	
					,위촉제한_이적횟수초과	= @위촉제한_이적횟수초과
					,위촉제한_보증보험		= @위촉제한_보증보험
					,위촉제한_보험사기		= @위촉제한_보험사기	-- 20240116 추가
                    ,A.위촉제한_제재이력	= @위촉제한_제재이력	 -- 2025.02.19 추가
                    ,A.위촉제한_이클린미제공= @위촉제한_이클린미제공 -- 2025.02.19 추가
					,A.필수서류체크			= 'N'
					,수정사원코드			= @등록사원코드
					,수정일자				= GETDATE()
			FROM	사원_후보자_영업사원 AS A
			WHERE	일련번호 = @일련번호
			AND		신청일자 = @신청일자
			AND		사원코드 = @사원코드
		END

	END -- 사업단승인

	if @승인구분 = 'B' -- 본사
	BEGIN
		if @본사_진행상태 = '02' -- 승인시
		BEGIN
			BEGIN TRY
				BEGIN TRANSACTION;

		--		IF NOT EXISTS (SELECT 'X' FROM 사원_위촉관련서류 WHERE 사원코드 = @사원코드 AND 위촉서류코드 = '101' AND 제출여부 = '1')
		--		BEGIN 
		--			SET @MSG = '위촉계약서가 없습니다. [승인불가]';
		--
		--			RAISERROR(@MSG,16,-1);
		--			RETURN;
		--		END
		
		--
		--		IF @장애인구분 <> '00'
		--		BEGIN
		--			IF NOT EXISTS (SELECT 'X' FROM 사원_위촉관련서류 WHERE 사원코드 = @사원코드 AND 위촉서류코드 = '301' AND 제출여부 = '1')
		--			BEGIN 
		--				SET @MSG = '장애인증명서가 없습니다. [승인불가]';
		--	
		--				RAISERROR(@MSG,16,-1);
		--				RETURN;
		--			END
		--		END
	
				IF (ISNULL(@협회_고유번호,'')='' )
				BEGIN
					SET @MSG = '협회고유번호를 입력하세요. [승인불가]';
			
					RAISERROR(@MSG,16,-1);
					RETURN;
				END

				IF EXISTS (SELECT a.협회고유번호 FROM 사원마스터V A WHERE A.협회고유번호 = @협회_고유번호)
				BEGIN
					SET @MSG = '협회고유번호가 중복됩니다. [승인불가]';
			
					RAISERROR(@MSG,16,-1);
					RETURN;
				END
	
				DECLARE @협회등록일자	AS VARCHAR(8)
				DECLARE @오늘날짜		AS DATETIME
				, @입사일자_new			AS NVARCHAR(8) 

				SET		@오늘날짜 = GETDATE();
				
				IF(ISNULL(@생보협회_신청여부,'') = 'O' AND ISNULL(@손보협회_신청여부,'') ='O') BEGIN
					SET	@입사일자_new	=	CASE WHEN ISNULL(@생보협회_등록일자, '99991231') > ISNULL(@손보협회_등록일자, '99991231')
											THEN ISNULL(@손보협회_등록일자,'')
											ELSE ISNULL(@생보협회_등록일자,'')
											END
					SET	@협회등록일자 = (CASE WHEN ISNULL(@손보협회_등록일자,'99991231') > ISNULL(@생보협회_등록일자,'99991231') THEN @생보협회_등록일자
											ELSE @손보협회_등록일자
											END)

				END
				ELSE IF (ISNULL(@생보협회_신청여부,'') = 'O' AND ISNULL(@손보협회_신청여부,'')  <> 'O') BEGIN --생보협회만
					SET	@입사일자_new = @생보협회_등록일자
					SET @협회등록일자 = @생보협회_등록일자
				END
				ELSE IF (ISNULL(@생보협회_신청여부,'') <> 'O' AND ISNULL(@손보협회_신청여부,'') = 'O') BEGIN --손보협회만
					SET	@입사일자_new = @손보협회_등록일자
					SET @협회등록일자 = @손보협회_등록일자
					

				END
				
				UPDATE	A
				SET		A.생보협회_등록일자		= @생보협회_등록일자
						,A.손보협회_등록일자	= @손보협회_등록일자
						,A.생보협회_보험사		= @생보협회_보험사
						,A.손보협회_보험사		= @손보협회_보험사
						,A.협회_고유번호		= @협회_고유번호
						,A.생보협회_자격		= @생보협회_자격
						,A.손보협회_자격		= @손보협회_자격
						,A.생보협회_신청여부	= @생보협회_신청여부
						,A.손보협회_신청여부	= @손보협회_신청여부
						,A.입사일자				= @입사일자_new
						,A.본사_진행상태		= @본사_진행상태
						,본사_승인완료일		= CONVERT(VARCHAR(10), GETDATE(),112)
						,본사_승인자			= @등록사원코드 
						,본사_미승인사유		= ''
						,수정사원코드			= @등록사원코드
						,수정일자				= GETDATE()
				FROM	사원_후보자_영업사원 AS A
				WHERE	일련번호 = @일련번호
				AND		신청일자 = @신청일자
				AND		사원코드 = @사원코드 --  본사승인후 위촉처리..직급FC 권한 변경
			
				UPDATE	A
				SET		재직구분		= '001'
						,입사일자		= @입사일자_new
						,협회고유번호	= @협회_고유번호
						,수정사원코드	= @등록사원코드
						,수정일자		= GETDATE()
				FROM	사원마스터$$ AS A
				WHERE	사원코드 = @사원코드

				UPDATE A
				SET A.CD_AUTHORITY = '00090'
				FROM SY_SYSUSER A
				WHERE A.NO_EMP = @사원코드
				
				UPDATE	A
				SET		A.생보협회등록일자	= (CASE WHEN @생보협회_신청여부 = 'O' THEN @생보협회_등록일자 ELSE null END)	-- 신청완료 데이터가 아니면 날리기
						,A.손보협회등록일자	= (CASE WHEN @손보협회_신청여부 = 'O' THEN @손보협회_등록일자 ELSE null END)	-- 신청완료 데이터가 아니면 날리기
						,A.생보자격구분		= (CASE WHEN @생보협회_신청여부 = 'O' THEN @생보협회_자격 ELSE null END)
						,A.손보자격구분		= (CASE WHEN @손보협회_신청여부 = 'O' THEN @손보협회_자격 ELSE null END)
						,A.생보협회보험사	= (CASE WHEN @생보협회_신청여부 = 'O' THEN @생보협회_보험사 ELSE null END)
						,A.손보협회보험사	= (CASE WHEN @손보협회_신청여부 = 'O' THEN @손보협회_보험사 ELSE null END)
						,A.생보협회경력여부	= (CASE WHEN @생보협회_신청여부 = 'O' THEN A.생보협회경력여부 ELSE null END)
						,A.손보협회경력여부	= (CASE WHEN @손보협회_신청여부 = 'O' THEN A.손보협회경력여부 ELSE null END)
						,수정자ID			= @등록사원코드
						,수정일자			= GETDATE()
				FROM	사원_상세2 AS A
				WHERE	사원코드 = @사원코드

				UPDATE	A
				SET		시작일자		= CONVERT(VARCHAR(10), GETDATE(),112)
						,수정사원코드	= @등록사원코드
						,수정일자		= GETDATE()
				FROM	사원_계좌정보 AS A
				WHERE	사원코드 = @사원코드

				UPDATE 사원점포변경이력
				SET		시작년월 = @입사일자_new
				WHERE	사원코드 = @사원코드
				AND		종료년월 = '99991231'
	
				EXEC P_WCInsuranceS_산재보험신청관리_저장 
				'IU'				
				,	@신청일자         
				,	@사원코드         
				,	'01'         
				,	'01'         
				,	'01'         
							
				,	@협회등록일자    
				,	''     
				,	''       
				,	''       
				,	'E0912'         
				,	''       
							
				,	null
				,	null   
				,	null         
				,	null     
							
				,	null 
				,	null     
				,	null       
				,	null
				,	null
							
				,	@오늘날짜        
				,	null
				,	null
				,	null
				,	null
				
				,	@등록사원코드
			COMMIT TRAN;
			
			END TRY
			BEGIN CATCH
				IF XACT_STATE() <> 0 ROLLBACK TRAN;
				declare @dd varchar(5959);
				SELECT @dd = ERROR_MESSAGE() 
				RAISERROR(@dd,16, 1, '', '', '');
			--	RAISERROR('저장 중 오류가 발생하였습니다.',16, 1, '', '', '');
			END CATCH; --end of try~catch	

		END ELSE -- 보류등
		BEGIN
			UPDATE	A
			SET		본사_진행상태	 = @본사_진행상태
					,본사_승인완료일 = CONVERT(VARCHAR(10), GETDATE(),112)
					,본사_승인자	 = @등록사원코드 
					,본사_미승인사유 = @본사_미승인사유
					,수정사원코드	 = @등록사원코드
					,수정일자		 = GETDATE()
			FROM	사원_후보자_영업사원 AS A
			WHERE	일련번호 = @일련번호
			AND		신청일자 = @신청일자
			AND		사원코드 = @사원코드
		END

	END -- 사업단승인
	
   
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
