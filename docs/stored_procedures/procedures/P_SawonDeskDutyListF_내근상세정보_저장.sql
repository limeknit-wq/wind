-- =============================================
-- Author:		김정기
-- Create date: 2019.01.17
-- Description:	<Description,,>

--select * from 사원_내근상세정보

-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_내근상세정보_저장]			--				exec P_SawonDeskDutyListF_내근상세정보_저장
	@구분								VARCHAR(1)	= 'I'				--	 ''i''		'i'
	, @사원코드							VARCHAR(10) = ''				--	, @P0		,N'M000016'
	, @사원명							VARCHAR(40) = ''				--	, @P1 		,N'공통사원'
	, @휴대폰							VARCHAR(20)	= ''				--	, @P2 		,NULL
	, @휴대폰1							VARCHAR(3)	= ''				--				,N'010'
	, @휴대폰2							VARCHAR(4)	= ''				--				,N'5555'
	, @휴대폰3							VARCHAR(4)	= ''				--				,N'4444'
	, @주민번호							VARCHAR(20)	= ''				--	, @P3		,N''
	, @입사일자							VARCHAR(8)	= ''				--	, @P4		,N'20140409'
	, @퇴직일자							VARCHAR(8)	= ''				--	, @P5		,NULL
	, @주민등록지우편번호				VARCHAR(6)	= ''				--	, @P6		,N''
	, @주민등록지주소1					VARCHAR(200)= ''				--	, @P7		,N''
	, @주민등록지주소2					VARCHAR(60)	= ''				--	, @P8		,N''
																		--				
	, @현주소우편번호					VARCHAR(6)	= ''				--	, @P9		,N''
	, @현주소1							VARCHAR(200)= ''				--	, @P10		,N''
	, @현주소2							VARCHAR(60)	= ''				--	, @P11		,N''
	, @이메일							VARCHAR(100) = ''				--	, @P12		,N''
																		--				
	, @휴직기간_시작일					VARCHAR(8)	= ''				--	, @P13		,NULL
	, @휴직기간_종료일					VARCHAR(8)	= ''				--	, @P14		,NULL
	, @휴직사유							VARCHAR(100)= ''				--	, @P15		,NULL
	, @형태								VARCHAR(2)	= ''				--	, @P16		,NULL
	, @직군코드							VARCHAR(2)	= ''				--	, @P17		,NULL
	, @승진직급코드						VARCHAR(2)	= ''				--	, @P18		,NULL
	, @승진일자							VARCHAR(8)	= ''				--	, @P19		,NULL
	, @계약기간1_시작일					VARCHAR(8)	= ''				--	, @P20		,NULL
	, @계약기간1_종료일					VARCHAR(8)	= ''				--	, @P21		,NULL
	, @계약기간1_재계약일				VARCHAR(8)	= ''				--	, @P22		,NULL
	, @계약기간2_시작일					VARCHAR(8)	= ''				--	, @P23		,NULL
	, @계약기간2_종료일					VARCHAR(8)	= ''				--	, @P24		,NULL
	, @계약기간2_재계약일				VARCHAR(8)	= ''				--	, @P25		,NULL
	, @계약기간3_시작일					VARCHAR(8)	= ''				--	, @P26 		,NULL
	, @계약기간3_종료일					VARCHAR(8)	= ''				--	, @P27		,NULL
	, @계약기간3_재계약일				VARCHAR(8)	= ''				--	, @P28		,NULL
	, @정규직전환일						VARCHAR(8)	= ''				--	, @P29		,NULL
	, @급여								NUMERIC(13, 0) = 0				--	, @P30		,NULL
	, @구비서류_윤리준법서약서			VARCHAR(1) = ''					--	, @P31		,NULL
	, @구비서류_보안서약서				VARCHAR(1) = ''					--	, @P32		,NULL
	, @구비서류_메가넷권한생성신청서	VARCHAR(1) = ''					--	, @P33		,NULL
	, @구비서류_주민등록등본			VARCHAR(1) = ''					--	, @P34		,NULL
	, @구비서류_자격증사본				VARCHAR(1) = ''					--	, @P35		,NULL
	, @구비서류_최종학력증명서			VARCHAR(1) = ''					--	, @P36		,NULL
	, @구비서류_회사정보서약서			VARCHAR(1) = ''					--	, @P37		,NULL
	, @구비서류_원천징수영수증			VARCHAR(1) = ''					--	, @P38		,NULL
	, @구비서류_개인정보처리동의서		VARCHAR(1) = ''					--	, @P39		,NULL
	, @최종학교							VARCHAR(50) = ''				--	, @P40		,NULL
	, @전공								VARCHAR(50) = ''				--	, @P41		,NULL
	, @최종경력회사						VARCHAR(50) = ''				--	, @P42		,NULL
	, @경력기간_시작일					VARCHAR(8)  = ''				--	, @P43		,NULL
	, @경력기간_종료일					VARCHAR(8)  = ''				--	, @P44		,NULL
	, @법인급여코드						VARCHAR(10) = ''				--	, @P45		,NULL
	, @등록사원코드						VARCHAR(10) = ''				--	, @P46		,N'admin'
AS
BEGIN

	SET NOCOUNT ON;
			
	-- 암호화처리를 위해 대칭키 오픈
	OPEN SYMMETRIC KEY metlife_DBFieldSymmetricKey                -- 대칭 Key
	DECRYPTION BY CERTIFICATE metlife_DBFieldCertificate          -- 인증 Key 명칭
	WITH PASSWORD = 'metlifefs_0501_Cert';

	DECLARE @CNT int;

	IF @구분 = 'i'
	BEGIN
	
		IF NOT EXISTS( SELECT 'X' FROM 사원_내근상세정보 WHERE 사원코드 = @사원코드 )
		BEGIN
			IF NOT EXISTS( SELECT 'X' FROM 사원마스터V WHERE 사원코드 = @사원코드 AND 내근여부 = 'T')
			BEGIN

				RAISERROR('내근 사원이 아닙니다. 인사관리에서 확인부탁드립니다.',16, 1, '', '', '')
				RETURN

			END
				INSERT INTO 사원_내근상세정보(
					사원코드, 휴직기간_시작일, 휴직기간_종료일, 휴직사유, 형태, 직군코드, 승진직급코드, 승진일자, 계약기간1_시작일, 계약기간1_종료일
					, 계약기간1_재계약일, 계약기간2_시작일, 계약기간2_종료일, 계약기간2_재계약일, 계약기간3_시작일, 계약기간3_종료일, 계약기간3_재계약일
					, 정규직전환일, 급여
					, 구비서류_윤리준법서약서
					, 구비서류_보안서약서
					, 구비서류_메가넷권한생성신청서
					, 구비서류_주민등록등본
					, 구비서류_자격증사본
					, 구비서류_최종학력증명서
					, 구비서류_회사정보서약서
					, 구비서류_원천징수영수증
					, 구비서류_개인정보처리동의서
					, 최종학교, 전공, 최종경력회사, 경력기간_시작일, 경력기간_종료일, 법인급여코드, 등록사원코드, 등록일자
				)
				VALUES(
					@사원코드, @휴직기간_시작일, @휴직기간_종료일, @휴직사유, @형태, @직군코드, @승진직급코드, @승진일자, @계약기간1_시작일, @계약기간1_종료일
					, @계약기간1_재계약일, @계약기간2_시작일, @계약기간2_종료일, @계약기간2_재계약일, @계약기간3_시작일, @계약기간3_종료일, @계약기간3_재계약일
					, @정규직전환일, @급여
					, @구비서류_윤리준법서약서
					, @구비서류_보안서약서
					, @구비서류_메가넷권한생성신청서
					, @구비서류_주민등록등본
					, @구비서류_자격증사본
					, @구비서류_최종학력증명서
					, @구비서류_회사정보서약서
					, @구비서류_원천징수영수증
					, @구비서류_개인정보처리동의서
					, @최종학교, @전공, @최종경력회사, @경력기간_시작일, @경력기간_종료일, @법인급여코드, @등록사원코드, GETDATE()
				)
					 
				UPDATE	A
				SET		휴대폰1$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰1)
						,휴대폰2$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰2)
						,휴대폰3$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰3)
						,현주소우편번호 = @현주소우편번호
						,현주소1		= @현주소1
						,현주소2		= @현주소2
						,이메일			= @이메일
				FROM	사원마스터 AS A
				WHERE	사원코드 = @사원코드

		END ELSE
		BEGIN
		
			UPDATE	A
			SET		A.휴직기간_시작일					= @휴직기간_시작일
					, A.휴직기간_종료일					= @휴직기간_종료일
					, A.휴직사유						= @휴직사유
					, A.형태							= @형태
					, A.직군코드						= @직군코드
					, A.승진직급코드					= @승진직급코드
					, A.승진일자						= @승진일자
					, A.계약기간1_시작일				= @계약기간1_시작일
					, A.계약기간1_종료일				= @계약기간1_종료일
					, A.계약기간1_재계약일				= @계약기간1_재계약일
					, A.계약기간2_시작일				= @계약기간2_시작일
					, A.계약기간2_종료일				= @계약기간2_종료일
					, A.계약기간2_재계약일				= @계약기간2_재계약일
					, A.계약기간3_시작일				= @계약기간3_시작일
					, A.계약기간3_종료일				= @계약기간3_종료일
					, A.계약기간3_재계약일				= @계약기간3_재계약일
					, A.정규직전환일					= @정규직전환일
					, A.급여							= @급여
					, A.구비서류_윤리준법서약서			= @구비서류_윤리준법서약서
					, A.구비서류_보안서약서				= @구비서류_보안서약서
					, A.구비서류_메가넷권한생성신청서	= @구비서류_메가넷권한생성신청서
					, A.구비서류_주민등록등본			= @구비서류_주민등록등본
					, A.구비서류_자격증사본				= @구비서류_자격증사본
					, A.구비서류_최종학력증명서			= @구비서류_최종학력증명서
					, A.구비서류_회사정보서약서			= @구비서류_회사정보서약서
					, A.구비서류_원천징수영수증			= @구비서류_원천징수영수증
					, A.구비서류_개인정보처리동의서		= @구비서류_개인정보처리동의서
					, A.최종학교						= @최종학교
					, A.전공							= @전공
					, A.최종경력회사					= @최종경력회사
					, A.경력기간_시작일					= @경력기간_시작일
					, A.경력기간_종료일					= @경력기간_종료일
					, A.법인급여코드					= @법인급여코드
					, A.수정사원코드					= @등록사원코드
					, A.수정일자						= GETDATE()
			FROM	사원_내근상세정보 AS A
			WHERE	사원코드 = @사원코드

			UPDATE	A
			SET		휴대폰1$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰1)
					,휴대폰2$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰2)
					,휴대폰3$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰3)
					,현주소우편번호 = @현주소우편번호
					,현주소1		= @현주소1
					,현주소2		= @현주소2
					--,직군코드		= @직군코드
					,이메일			= @이메일
			FROM	사원마스터 AS A
			WHERE	사원코드 = @사원코드

		END  -- END OF IF @구분 : 'i'
	END

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	사원_내근상세정보 AS A
		WHERE	사원코드 = @사원코드


	END -- END OF IF @구분 : 'd'
END
