-- =============================================
-- Author:		김진영
-- Create date: 2019.11.07
-- Description:	산재보험 신청관리 - 저장
-- EXEC P_BranchCodeApplication_지점코드신청_저장 'IU','','01','20191107','0000001068','1234','01','','admin',getDate(),getDate()
-- SELECT * FROM 점포_보험사지점코드신청_마스터
-- SELECT * FROM 점포_보험사지점코드신청_상세
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchCodeApplication_지점코드신청_저장]
	@구분				varchar(2)		= ''
,	@일련번호           int 
,	@신청구분           varchar(10)		= '' 
,	@신청일자           varchar(8)		= ''
,	@점포코드           varchar(10)		= ''
,	@협회등록코드       varchar(10)		= ''
,	@지점장사원코드     varchar(10)		= ''
,	@비고               varchar(100)	= ''
,	@등록수정사번       varchar(10) 	= ''


AS
BEGIN
	
	SET NOCOUNT ON;
	
	DECLARE @SCOPE_일련번호 BIGINT

	IF @구분 = 'IU'
	BEGIN
		UPDATE	점포_보험사지점코드신청_마스터
		SET		점포코드			= @점포코드
		,		협회등록코드    	= @협회등록코드
		,		지점장사원코드		= @지점장사원코드
		,		비고        		= @비고    

		,		수정사원코드		= @등록수정사번          
		,		수정일자			= GETDATE()


		WHERE	일련번호 = @일련번호

		IF @@ROWCOUNT <= 0 
		BEGIN
			INSERT INTO 점포_보험사지점코드신청_마스터 (
				 점포코드
				, 협회등록코드 
				, 비고
				, 지점장사원코드
				, 등록사원코드		
				, 등록일자       	
				, 수정사원코드		
				, 수정일자				
			) VALUES (
				 @점포코드   
				, @협회등록코드    
				, @비고	
				, @지점장사원코드
				, @등록수정사번		
				, GETDATE()         	
				, @등록수정사번		
				, GETDATE()
				
			)

--			SELECT @SCOPE_일련번호 = SCOPE_IDENTITY()
--	
--			INSERT INTO 점포_보험사지점코드신청_상세 (
--				신청일련번호
--				, 보험사코드
--				, 보험사별상세
--				, 지점장위촉코드
--				, 본사처리상태
--	
--			) SELECT
--				B.일련번호
--			,	ICD.CD_CODE
--			,	ICD.STR_RELATION8
--			,	JM.협회등록지점장코드
--			,	'03' -- HU262 03:신청
--
--
--			FROM 점포_보험사지점코드신청_마스터 B
--			INNER JOIN SY_HRCODE ICD ON ICD.CL_CODE = 'IS01'
--			INNER JOIN 점포마스터 JM ON JM.점포코드 = B.점포코드 
--			
--			WHERE	ICD.YN_USE = 'T'
--			AND		B.일련번호 = @SCOPE_일련번호
--		--	AND		ICD.STR_RELATION2 = 'L'
--			AND CD_CODE <> '*'
				
		END 


	END

END
