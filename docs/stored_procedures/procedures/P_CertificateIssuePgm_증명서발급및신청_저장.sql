-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.11
-- Description:	증명서발급및신청 & 증명서 승인
-- exec [P_CertificateIssuePgm_증명서발급및신청_저장] 'I','','C101',NULL,'20160530','201155','100063','서기열',NULL,'F01','20120901','경기 고양시 덕양구 행신2동 소만마을7단지아파트 (701~705동)',NULL,'발급용도','1','제출처','00',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'201155'
-- exec [P_CertificateIssuePgm_증명서발급및신청_저장] 

-- =============================================

--'21335',N'C101',N'201702130026',N'20170213',N'213274',N'219409',N'박재호',N'9101031632016',N'F01',N'20161013',N'광주광역시 서구 풍금로 117(금호동) 106-1201',NULL,N'제출용',N'금융기관',N'04',N'207896',N'20170213',N'F',NULL,N'ㅇㅇ',NULL,NULL,N'',NULL,N'',N'G01',NULL,NULL,NULL,N'ADMIN'
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_증명서발급및신청_저장] 
@MOD					AS  NVARCHAR(1)		
,@일련번호				AS  BIGINT			
,@증명서종류			AS  NVARCHAR(10)	
,@문서번호				AS  NVARCHAR(12)	
,@신청일자				AS  NVARCHAR(8)		
,@신청자사번			AS  NVARCHAR(10)	
,@발급대상사번			AS  NVARCHAR(10)	
,@발급대상성명			AS  NVARCHAR(30)	
,@발급대상주민번호		AS  NVARCHAR(13)	
,@발급대상직책			AS  NVARCHAR(10)	
,@발급대상입사일자		AS  NVARCHAR(8)		
,@발급대상주소			AS  NVARCHAR(100)	
,@발급대상퇴사일자		AS  NVARCHAR(8)		
,@발급용도				AS  NVARCHAR(50)	
 											
,@발급수신처			AS  NVARCHAR(50)	
,@신청및승인상태		AS  NVARCHAR(10)	
,@승인_담당사번			AS  NVARCHAR(10)	
,@승인일자				AS  NVARCHAR(8)		
,@발행여부				AS  NVARCHAR(1)		
,@발행일자				AS  NVARCHAR(8)		
,@비고					AS  NVARCHAR(50)	
,@삭제여부				AS  NVARCHAR(1)		
,@삭제자사번			AS  NVARCHAR(10)	
											
,@결재라인				AS NVARCHAR(10) 	
,@원결재사번			AS NVARCHAR(10) 	
,@원결재자직책			AS NVARCHAR(10) 	
,@실결재자직책			AS NVARCHAR(10) 	
											
,@확인여부				AS NVARCHAR(1)		
,@확인값				AS NVARCHAR(2)		
											
,@재발행여부			AS NVARCHAR(1) 		
											
,@등록수정사번			AS  NVARCHAR(10)	

AS

DECLARE @NEW_문서번호	AS  NVARCHAR(12)
;
BEGIN
	
	SET NOCOUNT ON;

	IF (ISNULL(@실결재자직책,'') ='' )
	BEGIN
	   SELECT	@실결재자직책 = ISNULL(직책코드,'G04') 
	   FROM		사원마스터V (NOLOCK)
	   WHERE	사원코드 = @등록수정사번 
	END

    IF (ISNULL(@발급대상입사일자,'')='')
	BEGIN
	   SELECT	@발급대상입사일자= 입사일자
				,@발급대상퇴사일자=퇴직일자
	   FROM		사원마스터V (NOLOCK)
	   WHERE	사원코드 =@발급대상사번 
	END

	IF @MOD = 'I'
	BEGIN
		     --신규 문서번호 생성
		 SELECT  @NEW_문서번호		= CONVERT(NVARCHAR(8), GETDATE(), 112)
		                             + DBO.UFN_LPAD('',4-LEN(CAST(ISNULL(MAX(SUBSTRING(문서번호, 9, 4)), '0') AS NUMERIC(10)) + 1),'0')
		                             + CAST(CAST(ISNULL(MAX(SUBSTRING(문서번호, 9, 4)), '0') AS NUMERIC(10)) + 1 AS NVARCHAR(10))
		 FROM    사원_증명서발급신청
		 WHERE   1=1
		 AND     LEFT(문서번호, 8) = CONVERT(NVARCHAR(8), GETDATE(), 112)
		 
		INSERT INTO 사원_증명서발급신청
					( 증명서종류, 문서번호, 신청일자, 신청자사번, 발급대상사번, 발급대상성명, 발급대상주민번호, 발급대상직책, 발급대상입사일자
					, 발급대상주소, 발급대상퇴사일자, 발급용도, 발급수신처, 신청및승인상태, 발행여부, 발행일자, 비고, 삭제여부, 등록사원코드, 등록일자
					, 수정사원코드, 수정일자)
		VALUES		( @증명서종류, @NEW_문서번호, @신청일자, @신청자사번, @발급대상사번, @발급대상성명, @발급대상주민번호, @발급대상직책, @발급대상입사일자
					, @발급대상주소, @발급대상퇴사일자, @발급용도, @발급수신처, @신청및승인상태, 'F', @발행일자, @비고, 'F', @등록수정사번, GETDATE()
					, @등록수정사번, GETDATE()
					)
	
	END	ELSE IF @MOD = 'U'
	BEGIN
		-- 출력했을시..
		IF @발행여부 = 'T' or @재발행여부 = 'T'
		BEGIN
			UPDATE	A
			SET		발행여부	= @발행여부
					,발행일자	= GETDATE()
			FROM	사원_증명서발급신청 AS A
			WHERE	일련번호	= @일련번호
			AND		문서번호	= @문서번호
		END	

		ELSE IF @신청및승인상태 = '00' AND @발행여부 = 'F' AND @확인여부 = 'T'  -- 지점장 지사장 확인시
			BEGIN
				 IF NOT EXISTS(SELECT 1 
							   FROM 사원_증명서발급승인 
							   WHERE 발급일련번호 = @일련번호
							   AND 발급구분 = 'A01'
							   AND 결재라인 = @결재라인
							   AND 결재상태 = @확인값
							   )
					INSERT INTO	사원_증명서발급승인
								(발급일련번호,발급구분, 결재라인, 원결재사원코드,원결재자직책,실결재사원코드,실결재자직책,결재상태
								,결재일자,등록사원코드,등록일자,수정사원코드,수정일자)
					SELECT		@일련번호,'A01', @결재라인, @원결재사번,@원결재자직책,@등록수정사번,@실결재자직책,@확인값
								,@승인일자,@등록수정사번,GETDATE(),@등록수정사번,GETDATE()					 
			END

		ELSE IF @발행여부 = 'F' AND @재발행여부 = 'F' AND (@신청및승인상태 = '04' OR @신청및승인상태 = '05')   
					-- 본사 승인, 반려시...
			BEGIN
				UPDATE	A
				   SET	신청및승인상태	= @신청및승인상태
						, 승인_담당사번	= @승인_담당사번
				    	, 승인일자		= @승인일자
						, 비고			= @비고
						, 수정사원코드	= @등록수정사번
						, 수정일자		= GETDATE()
				FROM	사원_증명서발급신청 AS A
				 WHERE  일련번호		= @일련번호
				   AND	문서번호		= @문서번호

				-- 증명서발급승인
				IF @@ROWCOUNT > 0
					INSERT INTO	사원_증명서발급승인
								(발급일련번호,발급구분, 결재라인, 원결재사원코드,원결재자직책,실결재사원코드,실결재자직책,결재상태
								,결재일자,등록사원코드,등록일자,수정사원코드,수정일자)
					SELECT		@일련번호,'A01', @결재라인, @원결재사번,@원결재자직책,@등록수정사번,@실결재자직책,@신청및승인상태
								,@승인일자,@등록수정사번,GETDATE(),@등록수정사번,GETDATE()
			END
		
		-- 단순 수정..
		ELSE IF ISNULL(@확인여부,'F') = 'F' -- @신청및승인상태 = '00' AND @발행여부 = 'F' AND @확인여부 = 'F' 
			BEGIN
				UPDATE	A	
				SET		발급용도			=	@발급용도
		 		    	, 발급수신처		=	@발급수신처
						, 비고				=	@비고
						, 수정사원코드		=	@등록수정사번
						, 수정일자			=	GETDATE()
				FROM	사원_증명서발급신청 AS A
				WHERE	일련번호			=	@일련번호
				AND		문서번호			=	@문서번호
			END			
		END
	ELSE IF @MOD = 'D'
	BEGIN
		--논리삭제 처리
		UPDATE  A
		SET     삭제여부        = 'T'
				,삭제자사번     = @등록수정사번
				,수정사원코드   = @등록수정사번
				,수정일자		= GETDATE()
		FROM	사원_증명서발급신청 AS A
		WHERE   일련번호		= @일련번호
	END
END

