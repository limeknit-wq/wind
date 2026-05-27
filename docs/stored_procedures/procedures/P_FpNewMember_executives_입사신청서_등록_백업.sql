/*

-- Desc : 사원 입사신청서 등록 proc
-- 2019.02.22
-- made by IC,Kim

select * from 사원_입사신청서

declare @사원코드 varchar(10) = '002005' 

select * from 사원마스터$$ where 사원코드 = @사원코드
select * from 사원점포변경이력  where 사원코드 = @사원코드
select * from 사원_직급변경이력  where 사원코드 = @사원코드
select * from 사원_상세1  where 사원코드 = @사원코드
select * from 사원_상세2  where 사원코드 = @사원코드
select * from SY_SYSUSER$$ where no_emp = @사원코드

delete from 사원마스터$$ where 사원코드 = @사원코드
delete from 사원점포변경이력  where 사원코드 = @사원코드
delete from 사원_직급변경이력  where 사원코드 = @사원코드
delete from 사원_상세1  where 사원코드 = @사원코드
delete from 사원_상세2  where 사원코드 = @사원코드
delete from SY_SYSUSER$$ where no_emp = @사원코드

*/


               

CREATE proc [dbo].[P_FpNewMember_executives_입사신청서_등록_백업] 
  @일련번호					BIGINT		= 0
	, @신청일자				VARCHAR(8)	= ''
	, @신청자_사원코드		VARCHAR(10)	= ''
	, @신청자_직상점포코드	VARCHAR(10)	= ''
	, @진행상태				VARCHAR(10)	= ''
	, @사업단_승인완료일	VARCHAR(8)	= ''
	, @사업단_승인자		VARCHAR(10)	= ''
	, @사업단_미승인사유	VARCHAR(80)	= ''
	, @본사_승인완료일		VARCHAR(8)	= ''
	, @본사_승인자			VARCHAR(10)	= ''
	, @본사_미승인사유		VARCHAR(80)	= ''
	, @직상점포				VARCHAR(10)	= ''
	, @성명					VARCHAR(50)	= ''
	, @사원코드				VARCHAR(10)	= ''
	, @주민번호앞			VARCHAR(6)	= ''
	, @주민번호뒤			VARCHAR(7)	= ''
	, @증명사진_파일명		VARCHAR(100)= ''
	, @증명사진_파일경로	VARCHAR(200)= ''
	, @영문명				VARCHAR(50)	= ''
	, @직급코드				VARCHAR(10)	= ''
	, @직책코드				VARCHAR(10)	= ''
	, @권한코드				VARCHAR(10)	= ''
	, @우편번호				VARCHAR(6)	= ''
	, @주소					VARCHAR(200)= ''
	, @주소상세				VARCHAR(200)= ''
	, @휴대폰1				VARCHAR(3)	= ''
	, @휴대폰2				VARCHAR(4)	= ''
	, @휴대폰3				VARCHAR(4)	= ''
	, @이메일				VARCHAR(100)= ''
	, @소득구분				VARCHAR(10)	= ''
	, @유치사원				VARCHAR(10)	= ''
	, @실제생일				VARCHAR(8)	= ''
	, @생일음양				VARCHAR(1)	= ''
	, @내외국인				VARCHAR(1)	= ''
	, @국적					VARCHAR(80)	= ''
	, @체류정보				VARCHAR(100)= ''
	, @개명여부				VARCHAR(1)	= ''
	, @개명전이름			VARCHAR(50)	= ''
	, @장애인구분			VARCHAR(10)	= ''

	, @은행코드				VARCHAR(10) = ''
	, @계좌번호				VARCHAR(50) = ''
	, @예금주				VARCHAR(30) = ''
	, @등록사원코드			VARCHAR(10)	= ''
as
 
  set nocount on;

  DECLARE   
	  @본사승인사원코드			AS VARCHAR(10)				
	, @본사승인일				AS VARCHAR(8)
	, @사원코드2                VARCHAR(10)
	, @SCOPE_일련번호           BIGINT
	, @조직권한코드             VARCHAR(2) 
	, @주민번호                 VARCHAR(13)		= @주민번호앞+@주민번호뒤 
	, @성별                     VARCHAR(1)		= LEFT(@주민번호뒤,1) 
	, @발령월                   VARCHAR(6)		-- = LEFT(@위촉예정일,6) 
	, @위촉예정일2              VARCHAR(8)
	, @MSG                      VARCHAR(100)
	, @교육년월                 VARCHAR(6)
	, @직책코드_new             VARCHAR(10)

	SET @신청자_사원코드 = @등록사원코드 
	----/*
	------ 직책(권한)에 따른 직급자동셋팅
	----select	@입사자_직급 = case when cd_code is null then 'F01' else cd_code end
	----		,@조직권한코드 = isnull(b.권한분류,'99')
	----from sy_hrcode a 
	----left outer join sy_권한관리 b on a.str_relation5 = b.권한코드 
	----where cl_code='IS10' 
	----and str_relation5 =  @입사자_직책 
    ----*/
	----
	------select distinct 권한코드,권한명 from 사원마스터V
	------select distinct 직급코드_new,직급명_new from 사원마스터V
	------select distinct 직책코드_new,직책명_new from 사원마스터V
	------
	------select * from sy_hrcode where cl_code = 'IS10'
	----
	----/*
	----set @입사자_직급 = isnull(@입사자_직급,'F01')
	----set @조직권한코드= isnull(@조직권한코드,'99')
	----*/
	----
	----/*
	----set @신청일자 = convert(varchar(8),getdate(),112)
	----if (isnull(@위촉예정일,'') = '' ) begin
	----	set @교육년월 = convert(varchar(6),dateadd(M,1,@신청일자),112) 
	----	set @발령월   = convert(varchar(6),dateadd(M,1,@신청일자),112) 
	----end
	----else begin
	----	set @교육년월 = left(@위촉예정일,6)
	----	set @발령월   = left(@위촉예정일,6)
	----end
	----*/

	/*  
	select @조직권한코드 = 권한분류 
	from sy_권한관리
	where 권한코드 = @입사자_직책 
	*/


	-- 암호화처리를 위해 대칭키 오픈
	OPEN SYMMETRIC KEY metlife_DBFieldSymmetricKey                -- 대칭 Key
	DECRYPTION BY CERTIFICATE metlife_DBFieldCertificate          -- 인증 Key 명칭
	WITH PASSWORD = 'metlifefs_0501_Cert';
  

	IF ( ISNULL(@일련번호,0) NOT IN (0) )
	BEGIN -- 자료수정...-------------------------------------------------------------------------------------
    	    
		SELECT	@사원코드2 = 신청자_사원코드 
		FROM	사원_후보자_임직원 A
		LEFT OUTER JOIN 사원마스터V B ON A.신청자_사원코드 = B.사원코드 
		WHERE	일련번호 = @일련번호

		-- 기본 후보자 상태로 처리....
		UPDATE	A 
		SET		재직구분 = CASE WHEN ISNULL(재직구분,'') = '' THEN '102' ELSE 재직구분 END   -- 위촉대기
		--		, 재직상세 = CASE WHEN ISNULL(재직상세,'') = '' THEN '108' ELSE 재직상세 END   -- 후보자
		FROM	사원마스터$$ A
		WHERE	사원코드 = @사원코드2 
	

 -- @입사자_직급
		begin tran
  
		update	a 
		set		신청자_사원코드		= @신청자_사원코드
				, 진행상태			= @진행상태
				, 사업단_승인완료일 = @사업단_승인완료일
				, 사업단_승인자		= @사업단_승인자
				, 사업단_미승인사유 = @사업단_미승인사유
				, 본사_승인완료일	= @본사_승인완료일
				, 본사_승인자		= @본사_승인자
				, 본사_미승인사유	= @본사_미승인사유
				, 직상점포			= @직상점포
				, 성명				= @성명
				, 사원코드			= @사원코드
				, 주민번호앞		= @주민번호앞
				, 주민번호뒤		= @주민번호뒤
				, 증명사진_파일명	= @증명사진_파일명
				, 증명사진_파일경로 = @증명사진_파일경로
				, 영문명			= @영문명
				, 직급코드			= @직급코드
				, 직책코드			= @직책코드
				, 권한코드			= @권한코드
				, 우편번호			= @우편번호
				, 주소				= @주소
				, 주소상세			= @주소상세
				, 휴대폰1			= @휴대폰1
				, 휴대폰2			= @휴대폰2
				, 휴대폰3			= @휴대폰3
				, 이메일			= @이메일
				, 소득구분			= @소득구분
				, 유치사원			= @유치사원
				, 실제생일			= @실제생일
				, 생일음양			= @생일음양
				, 내외국인			= @내외국인
				, 국적				= @국적
				, 체류정보			= @체류정보
				, 개명여부			= @개명여부
				, 개명전이름		= @개명전이름
				, 장애인구분		= @장애인구분
				, 수정사원코드		= @등록사원코드
				, 수정일자			= getdate()
		from	사원_후보자_임직원 a
		where	일련번호 = @일련번호
  

		-- 사원마스터 필요항목 업데이트..
		update	a 
		set		사원명   =  @성명 
				, 주민번호$$ = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @주민번호앞+@주민번호뒤)     
				--, 입사구분 =  @입사자_경력여부

				, 직책코드 =  @직급코드
				, 직위코드 =  @직책코드

				--, 재직구분 = '003'   -- 위촉대기
				--, 재직상세 = '108'   -- 후보자
				, 주민등록지우편번호 = @우편번호
				, 주민등록지주소1    = @주소
				, 주민등록지주소2    = @주소상세
				, 현주소우편번호     = @우편번호
				, 현주소1            = @주소
				, 현주소2            = @주소상세

				, 휴대폰1$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰1)  
				, 휴대폰2$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰2)  
				, 휴대폰3$$		= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰3)  
				, 이메일			= @이메일 
				--, 도입자사원코드	= @소개자_사원코드
						 
				--, 출신회사   = @입사자_출신회사
				, 국적       = 국적
				, 외국인여부 = 외국인여부	
						 
				, 직상점포 = @신청자_직상점포코드    
				, 점포코드 = @신청자_직상점포코드
		from	사원마스터$$ a
		where	사원코드 = @사원코드2 
		  
		update	a 
		set		장애인여부			=  @장애인구분
				--,결혼여부			= @입사자_결혼여부
				,외국인_체류코드	= @체류정보
		from	사원_상세1 a
		where	사원코드 = @사원코드2

		-- 입사자 직책변경시....
		UPDATE	a 
		SET		직급코드		= @직급코드
				,권한코드		= @직책코드
				,변경구분		= '위촉신청서수정'
				,수정사원코드	= @등록사원코드
				,수정일자		= getdate()
		FROM	사원_직급변경이력 AS A
		WHERE	사원코드 = @사원코드2
		and		종료일자 = '999912'
		
		-- 입사자 권한변경         
		update	a
		set		cd_authority     = @직책코드
				,cd_org_authority = @조직권한코드
		from	sy_sysuser AS a 
		where	no_emp = @사원코드2
			
		-- 점포코드 변경...
		declare 
			@변경_본부코드	varchar(10)
			,@변경_지점코드 varchar(10)
			,@변경_팀코드   varchar(10)

		select	@변경_본부코드 = 본부
				,@변경_지점코드 = 지점
				,@변경_팀코드 = 팀
		from	점포마스터v 
		where	점포코드 = @신청자_직상점포코드
			
		update	a
		set		본부			= @변경_본부코드
				,지점			= @변경_지점코드
				,팀				= @변경_팀코드
				,직상점포코드	= @신청자_직상점포코드
				,직책코드		= @직책코드
		from	사원점포변경이력 a
		where	사원코드 = @사원코드2
		and		종료년월 = '999912'
		
		
		-- 계좌정보 어떻게 할지 몰라 잠시 주석 임직원 테이블에도 쌓을지 안쌓을지 선택해야함
		-- 은행계좌 관련사항..
		if not exists( select 'x' from 사원_계좌정보 where 사원코드 = @사원코드2 and 계좌구분 = '01' )
		begin
			if( isnull(@계좌번호,'') <> '' ) begin

				insert into 사원_계좌정보$$(사원코드, 계좌구분, 시작일자, 종료일자,은행코드,계좌번호$$,예금주,비고,등록사원코드)
				select @사원코드2, '01',@신청일자,'99991231',@은행코드, EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), convert(nvarchar,@계좌번호))  ,@예금주,'위촉시등록',@등록사원코드
					 
			end
		end else 
		begin
			if (isnull(@은행코드,'') <> '' ) 
			begin
				update	a 
				set		은행코드		= @은행코드
						, 예금주		= @예금주
						, 계좌번호$$	= EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'),convert(nvarchar, @계좌번호))
						, 비고			= '위촉등록시'
						, 수정사원코드	= @등록사원코드
						, 수정일자		= getdate()
				from	사원_계좌정보$$ a 
				where	사원코드 = @사원코드2 
				and	계좌구분 = '01'
			end   
		end
		


		IF @@ERROR > 0 
			ROLLBACK TRAN 
		ELSE 
			COMMIT TRAN  
		END

	ELSE BEGIN  -- 신규등록   ------------------------------------------------------------
	BEGIN TRAN
    
		DECLARE @MSG1 VARCHAR(100) 

		--IF (@입사구분 = '0') 
		--BEGIN
		   -- 신규일때, 기 등록된 사원여부 체크 
		   IF EXISTS( SELECT 'X' FROM 사원_후보자_임직원 A WHERE 주민번호앞 = @주민번호앞 AND 주민번호뒤 = @주민번호뒤)
		   BEGIN

			     SET @MSG1 = '[' + @성명 +  '] 이미 후보자로 등록되었던 사원입니다.';

				 RAISERROR(@MSG1,16,-1)
				 RETURN 
		   END

		    IF EXISTS( SELECT 'X' FROM 사원마스터 A WHERE 주민번호 = @주민번호앞 +  @주민번호뒤) 
			BEGIN

			     SET @MSG1 = '[' + @성명 +  '] 이미 임직원로 등록되어 있는 사원입니다.';

				 RAISERROR(@MSG1,16,-1)
				 RETURN 
			END
		--END  -- END OF    IF (@입사구분 = '0') BEGIN


		--  사번생성... 
		declare @rtnNum varchar(10)--, @사원코드 varchar(10)
		exec P_채번 '사번' ,@rtnNum out
		select @사원코드 = @rtnNum
      
			INSERT INTO 사원_후보자_임직원( 
				일련번호, 신청일자, 신청자_사원코드, 진행상태, 사업단_승인완료일, 사업단_승인자, 사업단_미승인사유, 본사_승인완료일, 본사_승인자, 본사_미승인사유
				, 직상점포, 성명, 사원코드, 주민번호앞, 주민번호뒤, 증명사진_파일명, 증명사진_파일경로, 영문명, 직급코드, 직책코드, 권한코드, 우편번호, 주소, 주소상세
				, 휴대폰1, 휴대폰2, 휴대폰3, 이메일, 소득구분, 유치사원, 실제생일, 생일음양, 내외국인, 국적, 체류정보, 개명여부, 개명전이름, 장애인구분
				, 등록사원코드, 등록일자
			) select  
				@일련번호, @신청일자, @신청자_사원코드, @진행상태, @사업단_승인완료일, @사업단_승인자, @사업단_미승인사유, @본사_승인완료일, @본사_승인자, @본사_미승인사유
				, @직상점포, @성명, @사원코드, @주민번호앞, @주민번호뒤, @증명사진_파일명, @증명사진_파일경로, @영문명, @직급코드, @직책코드, @권한코드, @우편번호, @주소, @주소상세
				, @휴대폰1, @휴대폰2, @휴대폰3, @이메일, @소득구분, @유치사원, @실제생일, @생일음양, @내외국인, @국적, @체류정보, @개명여부, @개명전이름, @장애인구분
				, @등록사원코드, GETDATE()

		-- 입사신청서 등록후, 일련번호 
		SELECT @SCOPE_일련번호 = SCOPE_IDENTITY()

 
  -- 사원마스터에 반영....
  exec P_사원마스터
     'I',
	@사원코드 ,        
    @주민번호 ,               --	@주민번호           nvarchar(20)   = '',    
	@성명 , 
	'',                  -- @사원명_한자        nvarchar(40)   = '',
	'',               -- @사원명_영문        nvarchar(60)   = '',
	@성별 ,               ---              nvarchar(10)   = '',
	'',							-- @사진               nvarchar(100)  = '',
	'',                          -- @출신회사           nvarchar(10)   = '',
	'',				-- @입사일자           nvarchar(8)    = '',
    '',             -- 입사구분 @입사자_경력여부
	@이메일 ,
	@주소,				--@주민등록지주소1    nvarchar(60)   = '',
	@주소상세,			---- @주민등록지주소2    nvarchar(60)   = '',
	@우편번호,			--@주민등록지우편번호 nvarchar(6)    = '',
	@주소,				-- @현주소1            nvarchar(60)   = '',
	@주소상세,           -- @현주소2            nvarchar(60)   = '',
	@우편번호,           -- @현주소우편번호     nvarchar(6)    = '',
	'',							-- @전화번호	        nvarchar(11)   = '',
	@휴대폰1,              -- @휴대폰			    nvarchar(11)   = '',
	@휴대폰2,
	@휴대폰3,
	@신청자_직상점포코드 ,             --      nvarchar(10)   = '',
	@신청자_직상점포코드,                         -- @점포코드           nvarchar(10)   = '',
	'',                         -- @직위코드           nvarchar(10)   = '',
	@직급코드 ,						--          nvarchar(10)   = '',
	@발령월 ,                  --            nvarchar(6)    = '',
	'' ,                       --@발령전월           nvarchar(6)    = '',
	'',							--@직무코드           nvarchar(10)   = '',
	'',							--,@직군코드           nvarchar(10)   = '',   
	@직책코드,    --- @권한코드           nvarchar(10)   = '',
	
	@조직권한코드 ,  

	@계좌번호 ,
	@은행코드 ,
	@예금주  ,
	'F' ,   --   @퇴직여부           nvarchar(1)    = '',
	'',    -- @퇴직일자           nvarchar(8)    = '',
	'',   -- @계약시작일자       nvarchar(8)    = '',
	'',   -- @계약종료일자       nvarchar(8)    = '',
	@내외국인,  -- @외국인여부         nvarchar(1)    = '',
	@국적,   -- @국적               nvarchar(30)   = '',
	'',   -- @정산대상     nvarchar(1)   = '',
	'',  -- @분급대상여부       nvarchar(1)    = '',
	'T',   -- @활동여부           nvarchar(1)    = '',
	'',     --@협회등록상태       nvarchar(10)   = '',
	'',     --@협회고유번호		nvarchar(20)   = '',
	'',     --@교육이수여부       nvarchar(1)    = '',
	'',     --@생보모집정지대상   nvarchar(1)    = '',
	'',     --@손보모집정지대상   nvarchar(1)    = '',
	'0000000001',					 --- @회사코드           nvarchar(10)   = '',
	@신청일자 ,				 -- @최종조직변경일     nvarchar(8)    = '',	 
	'' ,				-- @도입자사원코드     nvarchar(10)   = '',
	'',									--@도입자수수료지급여부  nvarchar(1) = '',
	 
	'', -- @고유번호           nvarchar(20)   = '',
	'', -- @논리삭제여부       nvarchar(1)    = '',
	'', --@삭제사유           nvarchar(100)  = '',
	@등록사원코드 ,--      nvarchar(10)   = '',

	'',   --- @위촉일자           nvarchar(8)    = '',
	'',            -- @해촉일자           nvarchar(8)    = '',
	'001',          -- 설계사, 002:임직원,  @사원구분           nvarchar(10)    = '',
	'003',         -- @재직구분 : 위촉대기.           nvarchar(10)    = '',
	'',  --   @생보사             nvarchar(10)    = '',
	'',   -- @생보사자격         nvarchar(10)    = '',
	'',   -- @손보사             nvarchar(10)    = '',
	'', --@손보협회_구분,  -- @손보사자격         nvarchar(10)    = '',
    '' ,  --                 text='',
	'',  -- @변액자격           varchar(10) = '',
	'', --@변액합격번호,  -- @변액번호           varchar(50) = '',
	'', --@변액합격일,  -- @변액일자           varchar(8)=''   ,
	'' -- @재직상세           varchar(3)=''

     
	INSERT INTO 사원_상세1(사원코드, 장애인여부, 결혼여부, 외국인_체류코드 ) 
	SELECT @사원코드, @장애인구분,'', @체류정보

	-- 기본 로그인 사용 안되게.
	UPDATE	A 
	SET		YN_USE = 'F'
	FROM	SY_SYSUSER A
	WHERE	NO_EMP = @사원코드

	INSERT INTO 사원_입사신청서_승인이력(입사신청서_일련번호,승인상태,처리사원코드,처리일자,등록사원코드,수정사원코드)
	SELECT @SCOPE_일련번호, '01' AS 신청,@등록사원코드,CONVERT(VARCHAR(8),GETDATE(),112),@등록사원코드,@등록사원코드
	 
	 
	-- 대칭키, 닫아줘야 함....
	CLOSE ALL SYMMETRIC KEYS


	IF @@ERROR > 0 
		ROLLBACK TRAN 
	ELSE 
		COMMIT TRAN
 END



