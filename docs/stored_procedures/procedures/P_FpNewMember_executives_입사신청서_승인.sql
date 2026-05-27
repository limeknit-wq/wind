-- =============================================
-- Author:		김정기
-- Create date: 2019.10.16
-- Description:	임직원등록및승인 - 승인처리

-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewMember_executives_입사신청서_승인]
	@일련번호							BIGINT		= 0		
	, @신청일자							VARCHAR(8)	= ''	
	, @입사일자							VARCHAR(8)	= ''	
	, @사원코드							VARCHAR(10)	= ''	
	, @승인상태							VARCHAR(10)	= ''	
	, @본사_미승인사유					VARCHAR(80) = ''	
	, @장애인구분						VARCHAR(2)	= ''	
	, @구비서류_윤리준법서약서			VARCHAR(1)	= 'F'	
	, @구비서류_보안서약서				VARCHAR(1)	= 'F'	
	, @구비서류_메가넷권한생성신청서	VARCHAR(1)	= 'F'	
	, @구비서류_주민등록등본			VARCHAR(1)	= 'F'	
	, @구비서류_자격증사본				VARCHAR(1)	= 'F'	
	, @구비서류_최종학력증명서			VARCHAR(1)	= 'F'	
	, @구비서류_근로계약서				VARCHAR(1)	= 'F'	
	, @구비서류_급여항목엑셀파일		VARCHAR(1)	= 'F'	
	, @구비서류_차량등록증				VARCHAR(1)	= 'F'	
	, @구비서류_가족관계증명서			VARCHAR(1)	= 'F'	
	, @구비서류_장애인증명서			VARCHAR(1)	= 'F'	
	, @등록사원코드						VARCHAR(10)	= ''	

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE   
		@MSG	VARCHAR(500)

	if @승인상태 = '02' -- 승인시
	BEGIN

		--IF NOT EXISTS (SELECT 'X' FROM 사원_내근상세정보 WHERE 사원코드 = @사원코드 AND ISNULL(구비서류_근로계약서,'F') = 'F')
		--BEGIN 
		--	SET @MSG = '근로계약서가 없습니다. [승인불가]';
		--
		--	RAISERROR(@MSG,16,-1);
		--	RETURN;
		--END

		--IF NOT EXISTS (SELECT 'X' FROM 사원_입사관련서류 WHERE 사원코드 = @사원코드 AND 입사서류코드 = '102' AND 제출여부 = '1')
		--BEGIN 
		--	SET @MSG = '신분증이 없습니다. [승인불가]';
		--
		--	RAISERROR(@MSG,16,-1);
		--	RETURN;
		--END

		--IF NOT EXISTS (SELECT 'X' FROM 사원_입사관련서류 WHERE 사원코드 = @사원코드 AND 입사서류코드 = '103' AND 제출여부 = '1')
		--BEGIN 
		--	SET @MSG = '통장사본이 없습니다. [승인불가]';
		--
		--	RAISERROR(@MSG,16,-1);
		--	RETURN;
		--END

		--IF NOT EXISTS (SELECT 'X' FROM 사원_내근상세정보 WHERE 사원코드 = @사원코드 AND ISNULL(구비서류_급여항목엑셀파일,'F') = 'F')
		--BEGIN 
		--	SET @MSG = '급여항목 엑셀파일이 없습니다. [승인불가]';
		--
		--	RAISERROR(@MSG,16,-1);
		--	RETURN;
		--END
		--
		--IF @장애인구분 <> '00'
		--BEGIN
		--	IF NOT EXISTS (SELECT 'X' FROM 사원_내근상세정보 WHERE 사원코드 = @사원코드 AND ISNULL(구비서류_장애인증명서,'F') = 'F')
		--	BEGIN 
		--		SET @MSG = '장애인증명서가 없습니다. [승인불가]';
		--	
		--		RAISERROR(@MSG,16,-1);
		--		RETURN;
		--	END
		--END

		UPDATE	A
		SET		진행상태		 = @승인상태
				,본사_승인완료일 = CONVERT(VARCHAR(10), GETDATE(),112)
				,본사_승인자	 = @등록사원코드 
				,본사_미승인사유 = ''
				,수정사원코드	 = @등록사원코드
				,수정일자		 = GETDATE()
		FROM	사원_후보자_임직원 AS A
		WHERE	일련번호 = @일련번호
		AND		신청일자 = @신청일자
		AND		사원코드 = @사원코드
		
		UPDATE	A
		SET		재직구분		 = '100'
				,입사일자		 = @입사일자
				,수정사원코드	 = @등록사원코드
				,수정일자		 = GETDATE()
		FROM	사원마스터$$ AS A
		WHERE	사원코드 = @사원코드
		
		UPDATE	A
		SET		A.CD_AUTHORITY = '00090'
		FROM	SY_SYSUSER A
		WHERE	A.NO_EMP = @사원코드

		UPDATE	A
		SET		내근여부		 = 'T'
				,수정사원코드	 = @등록사원코드
				,수정일자		 = GETDATE()
		FROM	사원_상세1 AS A
		WHERE	사원코드 = @사원코드

		UPDATE	A
		SET		  구비서류_윤리준법서약서		= @구비서류_윤리준법서약서
				, 구비서류_보안서약서			= @구비서류_보안서약서
				, 구비서류_메가넷권한생성신청서 = @구비서류_메가넷권한생성신청서
				, 구비서류_주민등록등본			= @구비서류_주민등록등본
				, 구비서류_자격증사본			= @구비서류_자격증사본
				, 구비서류_최종학력증명서		= @구비서류_최종학력증명서
				, 구비서류_근로계약서			= @구비서류_근로계약서
				, 구비서류_급여항목엑셀파일		= @구비서류_급여항목엑셀파일
				, 구비서류_차량등록증			= @구비서류_차량등록증
				, 구비서류_가족관계증명서		= @구비서류_가족관계증명서
				, 구비서류_장애인증명서			= @구비서류_장애인증명서
				, 수정사원코드					= @등록사원코드
				, 수정일자						= GETDATE()
		FROM	사원_내근상세정보 AS A
		WHERE	사원코드 = @사원코드

		UPDATE 사원점포변경이력
		SET		시작년월 = @입사일자
		WHERE	사원코드 = @사원코드
		AND		종료년월 = '99991231'

		UPDATE 사원_직급변경이력
		SET		시작일자 = @입사일자
		WHERE	사원코드 = @사원코드
		AND		종료일자 = '99991231'
	

	END ELSE -- 승인이 아니면
	BEGIN
		UPDATE	A
		SET		진행상태		 = @승인상태
				,본사_승인완료일 = CONVERT(VARCHAR(10), GETDATE(),112)
				,본사_승인자	 = @등록사원코드 
				,본사_미승인사유 = @본사_미승인사유
				,수정사원코드	 = @등록사원코드
				,수정일자		 = GETDATE()
		FROM	사원_후보자_임직원 AS A
		WHERE	일련번호 = @일련번호
		AND		신청일자 = @신청일자
		AND		사원코드 = @사원코드
	END

   
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
