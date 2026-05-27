-- =============================================
-- Author:		김진영
-- Create date: 2019.11.07
-- Description:	산재보험 신청관리 - 저장
-- SELECT * FROM 점포_보험사지점코드신청_마스터
-- SELECT * FROM 점포_보험사지점코드신청_상세
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchCodeApplication_지점코드신청_상세저장]
	@구분				varchar(2)		= ''
,	@상세일련번호       int 
,	@신청일련번호       int
,	@보험사코드			varchar(10)		= ''
,	@보험사별상세		varchar(50)		= ''
,	@지점코드           varchar(20)		= ''
,	@지점장명	        varchar(50)		= ''
,	@지점장사원코드		varchar(10)		= ''
,	@신청구분			varchar(2)		= ''

,	@신청여부			varchar(1)		= ''	   -- YN
,	@서류제출여부		varchar(1)		= ''	   -- YN
,	@비고				varchar(100)	= ''
,	@본사처리상태		varchar(10)		= ''
,	@본사처리내용		varchar(100)	= ''
,	@본사처리완료예정일	varchar(8)		= ''
,	@신청일자			varchar(8)		= ''

,	@등록수정사번       varchar(10) 	= ''



AS
BEGIN
	
	SET NOCOUNT ON;

	IF @구분 = 'IU'
	BEGIN
		UPDATE	점포_보험사지점코드신청_상세
		SET		보험사별상세		= @보험사별상세		
		,		지점코드           	= @지점코드           
		,		지점장명	        = @지점장명	        
		,		지점장사원코드		= @지점장사원코드		
		,		신청구분			= @신청구분			
		,		신청여부			= @신청여부			
		,		서류제출여부		= @서류제출여부		
		,		비고				= @비고				
		,		본사처리상태		= @본사처리상태		
		,		본사처리내용		= @본사처리내용		
		,		본사처리완료예정일  = @본사처리완료예정일 
		,		신청일자			= @신청일자 

		,		수정사원코드		= @등록수정사번          
		,		수정일자			= GETDATE()


		WHERE	상세일련번호	= @상세일련번호
		AND		보험사코드		= @보험사코드

		IF @@ROWCOUNT <= 0 
		BEGIN
			IF @신청구분 = '02' 
			AND NOT EXISTS (
				SELECT 등록지사코드 
				FROM 점포_원수사등록지사코드 A
				INNER JOIN 점포_보험사지점코드신청_마스터 B ON A.점포코드 = B.점포코드
				WHERE A.보험사코드 = @보험사코드
				AND A.점포코드 = B.점포코드
			) 
			BEGIN
				DECLARE @보험사명 VARCHAR(MAX)
				SELECT @보험사명 = NM_CODE + '의 지점코드가 존재하지 않습니다' FROM SY_HRCODE 
				WHERE CL_CODE = 'IS01'
				AND CD_CODE = @보험사코드
				RAISERROR(@보험사명, 16, 1)
				RETURN;
			END

			INSERT INTO 점포_보험사지점코드신청_상세 (
				신청일련번호
				, 보험사코드
				, 보험사별상세
				, 신청구분
				, 신청여부
				, 지점장사원코드
				, 지점장명
				, 지점코드
	--			, 본사처리상태
				, 서류제출여부
				, 신청일자
				, 비고
				, 등록사원코드
			
			) SELECT
				B.일련번호
			,	@보험사코드
			,	ICD.STR_RELATION8
			,	@신청구분
			,	@신청여부
			,	@지점장사원코드
			,	@지점장명
			,	@지점코드
	--		,	'03' -- HU262 03:신청
			,	@서류제출여부
			,	@신청일자
			,	@비고
			,	@등록수정사번
			
			FROM 점포_보험사지점코드신청_마스터 B
			INNER JOIN SY_HRCODE ICD ON ICD.CL_CODE = 'IS01' 
			INNER JOIN 점포마스터 JM ON JM.점포코드 = B.점포코드 
			
			WHERE	ICD.YN_USE = 'T'
			AND		B.일련번호 = @신청일련번호 -- 마스터일련번호
			AND		ICD.CD_CODE = @보험사코드
		--	AND		ICD.STR_RELATION2 = 'L'

		END

		
	END -- IU

	IF @구분 = 'D'
	BEGIN
		DELETE	FROM 점포_보험사지점코드신청_상세
		WHERE	상세일련번호	= @상세일련번호
		AND		신청일련번호	= @신청일련번호
	END
	
END
