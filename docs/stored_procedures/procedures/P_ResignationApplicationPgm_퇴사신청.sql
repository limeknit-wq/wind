-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.25
-- Description:	퇴사신청
-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_퇴사신청]
 @MOD					AS NVARCHAR(1)
, @일련번호				AS BIGINT
, @신청일자				AS NVARCHAR(8)
, @신청자사번			AS NVARCHAR(10)
, @신청자소속지점코드	AS NVARCHAR(10)
, @퇴사자사번			AS NVARCHAR(10)
, @퇴사자직책			AS NVARCHAR(10)
, @퇴사자주민번호		AS NVARCHAR(13)
, @퇴사자소속지점코드	AS NVARCHAR(10)
, @퇴사일				AS NVARCHAR(8)
, @생보협회말소일		AS NVARCHAR(8)
, @손보협회말소일		AS NVARCHAR(8)

, @말소신청서확인여부	AS NVARCHAR(1)
, @해촉증명서확인여부	AS NVARCHAR(1)
, @내용증명서확인여부	AS NVARCHAR(1)

, @처리상태				AS NVARCHAR(10)
, @승인처리사원번호		AS NVARCHAR(10)
, @승인처리일자			AS NVARCHAR(8)

, @결재라인				AS NVARCHAR(10) -- 승인테이블에 넣을 값
, @원결재사번			AS NVARCHAR(10) -- 승인테이블에 넣을 값
, @원결재자직책			AS NVARCHAR(10) -- 승인테이블에 넣을 값
, @실결재자직책			AS NVARCHAR(10) -- 승인테이블에 넣을 값

, @확인여부						AS NVARCHAR(1)
, @확인값						AS NVARCHAR(2)

,@등록수정사번			AS	NVARCHAR(10)
AS

DECLARE @MSG			AS  NVARCHAR(200)
,		@DT_REORG		AS	NVARCHAR(6)
,		@DT_TODAY		AS	NVARCHAR(8)
,		@시작전월		AS	NVARCHAR(6)
;

BEGIN
 
	
	SET NOCOUNT ON;

	if isnull(@퇴사자소속지점코드,'') = '' begin
	 
	   select @퇴사자소속지점코드 = 지점 from 사원마스터v where 사원코드 = @퇴사자사번
	  
	end


	IF @MOD = 'I'
	BEGIN
		INSERT INTO 사원_퇴사신청서요청
				(	신청일자
					, 신청자사번
					, 신청자소속지점코드
					, 퇴사자사번
					, 퇴사자주민번호
					, 퇴사자소속지점코드
					, 퇴사일 
					, 생보협회말소일
					, 손보협회말소일

					, 블랙리스트대상여부
					, 블랙리스트대상사유

					, 말소신청서확인여부
					, 해촉증명서확인여부
					, 내용증명서확인여부

					, 처리상태
					, 승인처리사원번호
					, 승인처리일자
					, 논리삭제여부
					, 삭제자사번
					, 등록사원코드
					, 등록일자
					, 수정사원코드
					, 수정일자
				)
		VALUES	(	 @신청일자
					, @신청자사번
					, @신청자소속지점코드

					, @퇴사자사번
					, @퇴사자주민번호
					, @퇴사자소속지점코드
					, @퇴사일
					, @생보협회말소일
					, @손보협회말소일

					, ''
					, ''
				
					, CASE WHEN @말소신청서확인여부 = 1 THEN 'T' ELSE 'F' END
					, CASE WHEN @해촉증명서확인여부 = 1 THEN 'T' ELSE 'F' END
					, CASE WHEN @내용증명서확인여부 = 1 THEN 'T' ELSE 'F' END

					, '00'					--@처리상태
					, @승인처리사원번호
					, @승인처리일자

					,	'F'					--@논리삭제여부
					,	''					--@삭제자사번

					,	@등록수정사번
					,	GETDATE()
					,	@등록수정사번
					,	GETDATE()
					)
		;
	END

	IF @MOD = 'U'
	BEGIN
		IF @처리상태 = '00' AND  @확인여부 = 'T' -- 지점장확인, 지사장확인
			BEGIN
			 

							insert into	사원_증명서발급승인
										(발급일련번호,발급구분, 결재라인, 원결재사원코드,원결재자직책,실결재사원코드,실결재자직책,결재상태,결재일자,등록사원코드,등록일자,수정사원코드,수정일자)
							select		@일련번호,'A03', @결재라인, @원결재사번,@원결재자직책,@승인처리사원번호,@실결재자직책,@확인값,@승인처리일자,@등록수정사번,GETDATE(),@등록수정사번,GETDATE()
			END

		ELSE IF @처리상태 = '05'  -- 반려 
			BEGIN
				UPDATE 사원_퇴사신청서요청
			
				SET		  처리상태						= @처리상태
						, 승인처리사원번호				= @승인처리사원번호 -- 지점(사)장확인자코드, 지점(사)장확인일자, 본사
						, 승인처리일자					= @승인처리일자		-- 지점(사)장확인자코드, 지점(사)장확인일자, 본사
						 
						, 수정사원코드					= @등록수정사번
						, 수정일자						= GETDATE()
				
				WHERE	일련번호						= @일련번호

					-- 증명서발급승인
					if @@ROWCOUNT > 0
						insert into	사원_증명서발급승인
									(발급일련번호,발급구분, 결재라인, 원결재사원코드,원결재자직책,실결재사원코드,실결재자직책,결재상태,결재일자,등록사원코드,등록일자,수정사원코드,수정일자)
						select		@일련번호,'A03', @결재라인, @원결재사번,@원결재자직책,@승인처리사원번호,@실결재자직책,'05',@승인처리일자,@등록수정사번,GETDATE(),@등록수정사번,GETDATE()	

			END

		 
		ELSE IF	@처리상태 = '04' and @결재라인 = '04' -- 최종(본사)승인시 ..
			BEGIN
			--승인 처리인 경우 인사정보에 등록 가능 여부 체크 후 처리

			--등록일 현재일
			SET @DT_TODAY = CONVERT(NVARCHAR(8), GETDATE(), 112);

			--인사기본정보
			UPDATE	사원마스터
			SET		퇴직여부		= 'T'
			,		퇴직일자		= @퇴사일
			
			,		수정사원코드	= @등록수정사번
			,		수정일자		= GETDATE()
			WHERE	사원코드		= @퇴사자사번
			;
			

		/*	--인사기본상세 정보2 사용X
			UPDATE	사원_상세2
			SET		퇴사신청일자	= @퇴사일
			
			,		수정자ID		= @등록수정사번
			,		수정일자		= GETDATE()
			WHERE	사원코드		= @퇴사자사번
			AND		ISNULL(입사신청일자, '') <> ''
			AND		ISNULL(퇴사신청일자, '') = ''
			;*/

			SET	@시작전월 = CONVERT(VARCHAR(6), DATEADD(MM,-1,@퇴사일), 112)	-- 전년


			 -- 사원_직급변경이력 ----------------------------------------
			UPDATE	사원_직급변경이력 
			SET		종료일자 = @시작전월
			WHERE	사원코드 = @퇴사자사번
			AND		종료일자 = '999912'

			INSERT 사원_직급변경이력
			   (사원코드,
			    시작일자,
			    종료일자,
			    재직구분,
			    변경구분,
			    직급코드,
			    등록사원코드,
			    등록일자,
			    수정사원코드,
			    수정일자)
			VALUES
				(@퇴사자사번,
				 left(@퇴사일,6),
				 '999912',
				 '퇴직',
				 '퇴직등록',
				 @퇴사자직책,
				 @등록수정사번,
				 GETDATE(),
				 @등록수정사번,
				 GETDATE()
				 )



			IF ISNULL(@생보협회말소일,'') <> ''
			BEGIN
				--생보협회 말소정보 등록
				UPDATE	SE
				SET		SE.협회말소일자 = @생보협회말소일
				FROM	사원_생손보협회등록말소이력									SE
						INNER JOIN F_FP별협회최종등록말소조회(@퇴사자사번,'','')	SR
							ON	SE.사원코드 = SR.사원코드
							AND SE.협회등록일자 = SR.생보협회등록일자
							AND	ISNULL(SR.생보협회등록일자, '') <> ''
							AND	ISNULL(SR.생보협회말소일자, '') = ''
				WHERE	SE.사원코드 = @퇴사자사번
				AND		SE.협회구분 = 'H01'
				;
			END
			
			IF ISNULL(@손보협회말소일,'') <> ''
			BEGIN			
				--손보협회 말소정보 등록
				UPDATE	SE
				SET		SE.협회말소일자 = @손보협회말소일
				FROM	사원_생손보협회등록말소이력										SE
						INNER JOIN F_FP별협회최종등록말소조회(@퇴사자사번,'','')	SR
							ON	SE.사원코드 = SR.사원코드
							AND SE.협회등록일자 = SR.손보협회등록일자
							AND	ISNULL(SR.손보협회등록일자, '') <> ''
							AND	ISNULL(SR.손보협회말소일자, '') = ''
				WHERE	SE.사원코드 = @퇴사자사번
				AND		SE.협회구분 = 'H02'
				;
			END

			-- 사원사용인코드 해촉일자 반영처리
			UPDATE	사원_사용인코드
			SET		해촉일자		= @퇴사일
			
			,		수정사원코드		= @등록수정사번
			,		수정일자		= GETDATE()
			WHERE	사원코드 = @퇴사자사번

			;
			-- 로그인 정보
			UPDATE	SY_SYSUSER
			SET		YN_USE			= 'F'
			,		CD_AUTHORITY	= 'Z01'		--도입가망고객으로 권한 변경
			
			,		NO_MODIST		= @등록수정사번
			,		DT_MODIFY		= GETDATE()
			WHERE	NO_EMP = @퇴사자사번
			;
			

			/*--사원변경 이력
			INSERT INTO HU_EMPLOYE_HISTORY
					(	NO_RES
					,	GB_HISTORY
					,	BF_NO_EMP
					,	BF_NM_KORNAME
					,	BF_CD_COMPANY
					,	BF_CD_BRANCH
					,	BF_CD_TEAM
					,	BF_CD_JOBRES
					,	BF_CD_AUTORITY
					,	HISTORY_DATE
					
					,	AF_NO_EMP
					,	AF_NM_KORNAME
					,	AF_CD_COMPANY
					,	AF_CD_BRANCH
					,	AF_CD_TEAM
					,	AF_CD_JOBRES
					,	AF_CD_AUTORITY

					,	ETC_MEMO
					
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			SELECT	CONVERT(nvarchar, DecryptByKey(HU.ENCRYPT_RES))
			,		'C'					--퇴사
			,		HU.NO_EMP
			,		HU.NM_KORNAME
			,		HU.CD_COMPANY
			,		HU.CD_DEPT
			,		HU.BR_TEAMCODE
			,		HU.CD_JOBRES
			,		SY.CD_AUTHORITY
			,		@DT_TODAY
			
			,		HU.NO_EMP
			,		HU.NM_KORNAME
			,		HU.CD_COMPANY
			,		HU.CD_DEPT
			,		HU.BR_TEAMCODE
			,		HU.CD_JOBRES
			,		SY.CD_AUTHORITY

			,		'퇴사신청 승인'
			
			,		@NO_REGIST
			,		GETDATE()
			,		@NO_REGIST
			,		GETDATE()
			FROM	HU_PERSON					HU
					LEFT OUTER JOIN SY_SYSUSER	SY	ON	HU.NO_EMP = SY.NO_EMP
			WHERE	1=1
			AND		HU.NO_EMP = @RTE_NO_EMP
			;

			--시점별 인사정보 변경
			SET @DT_REORG = CONVERT(NVARCHAR(6), GETDATE(), 112);
			EXEC USP_OG_DEPTCLASSEMP_CREATE_BATCH01 @DT_REORG, @NO_REGIST
			;*/


			UPDATE 사원_퇴사신청서요청
			
				SET		  처리상태				= '04'
						, 승인처리사원번호		= @승인처리사원번호 -- 지점(사)장확인자코드, 지점(사)장확인일자, 본사
						, 승인처리일자			= @승인처리일자		-- 지점(사)장확인자코드, 지점(사)장확인일자, 본사

						, 말소신청서확인여부	= CASE WHEN @말소신청서확인여부 = 1 THEN 'T' ELSE 'F' END	
						, 해촉증명서확인여부	= CASE WHEN @해촉증명서확인여부 = 1 THEN 'T' ELSE 'F' END
						, 내용증명서확인여부	= CASE WHEN @내용증명서확인여부 = 1 THEN 'T' ELSE 'F' END
 
						, 수정사원코드			= @등록수정사번
						, 수정일자				= GETDATE()
				
				WHERE	일련번호				= @일련번호



			-- 증명서발급승인
				if @@ROWCOUNT > 0
					insert into	사원_증명서발급승인
								(발급일련번호,발급구분, 결재라인, 원결재사원코드,원결재자직책,실결재사원코드,실결재자직책,결재상태,결재일자,등록사원코드,등록일자,수정사원코드,수정일자)
					select		@일련번호,'A03', @결재라인, @원결재사번,@원결재자직책,@승인처리사원번호,@실결재자직책,'04',@승인처리일자,@등록수정사번,GETDATE(),@등록수정사번,GETDATE()	
		END 


		ELSE IF @처리상태 = '00' and @확인여부 = 'F' --승인전 업데이트
			BEGIN
			--승인전 데이터 업데이트 및 승인 시 인사기본정보 등록 후 업데이트
			UPDATE	사원_퇴사신청서요청
			SET		신청일자			= @신청일자
			,		신청자사번			= @신청자사번
			,		신청자소속지점코드	= @신청자소속지점코드

			,		퇴사자사번			= @퇴사자사번
			,		퇴사자주민번호		= @퇴사자주민번호		
			,		퇴사자소속지점코드	= @퇴사자소속지점코드	
			,		퇴사일				= @퇴사일
					
			,		생보협회말소일		= @생보협회말소일		
			,		손보협회말소일		= @손보협회말소일		
 

			,		말소신청서확인여부	= CASE WHEN @말소신청서확인여부 = 1 THEN 'T' ELSE 'F' END	
			,		해촉증명서확인여부	= CASE WHEN @해촉증명서확인여부 = 1 THEN 'T' ELSE 'F' END
			,		내용증명서확인여부	= CASE WHEN @내용증명서확인여부 = 1 THEN 'T' ELSE 'F' END


			--,		처리상태			= @처리상태		
			,		승인처리사원번호	= @승인처리사원번호
			,		승인처리일자		= @승인처리일자	

			,		수정사원코드		= @등록수정사번
			,		수정일자			= GETDATE()
			WHERE	일련번호			= @일련번호
			END
	END

	IF  @MOD = 'D' 
	BEGIN
		--논리삭제 처리
		UPDATE	사원_퇴사신청서요청
		SET		논리삭제여부			= 'T'
		,		삭제자사번				= @등록수정사번

		,		수정사원코드			= @등록수정사번
		,		수정일자				= GETDATE()
		WHERE	일련번호				= @일련번호
		;
	END
    
END


