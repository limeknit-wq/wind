


/*========================================================*/
-- 작성일	:	2016.02.21
-- 작성자	:	ic,kim
-- 설명		:	인사마스터 저장 

/*========================================================*/
 CREATE PROC [dbo].[P_사원마스터]
    @MOD				NVARCHAR(1)   ='I',
    @사원코드           nvarchar(10)  = '',

	@주민번호           varchar(20)   = '',    
	@사원명             nvarchar(40)   = '',
	@사원명_한자        nvarchar(40)   = '',
	@사원명_영문        nvarchar(60)   = '',
	@성별               nvarchar(10)   = '',
	@사진               nvarchar(100)  = '',
	@출신회사           nvarchar(10)   = '',
	@입사일자           nvarchar(8)    = '',
	@입사구분           nvarchar(10)   = '',
	--@사대보험가입일		nvarchar(8)    = '',
	@이메일             nvarchar(60)   = '',
	@주민등록지주소1    nvarchar(60)   = '',
	@주민등록지주소2    nvarchar(60)   = '',
	@주민등록지우편번호 nvarchar(6)    = '',
	@현주소1            nvarchar(60)   = '',
	@현주소2            nvarchar(60)   = '',
	@현주소우편번호     nvarchar(6)    = '',
	@전화번호	        nvarchar(11)   = '',
	--@휴대폰			    nvarchar(11)   = '',
	@휴대폰1            varchar(3) = '',
	@휴대폰2            varchar(4) = '',
	@휴대폰3            varchar(4) = '',
	@직상점포코드			varchar(10)   = '',
	@점포코드           nvarchar(10)   = '',
	@직위코드           nvarchar(10)   = '',
	@직책코드           nvarchar(10)   = '',
	@발령월             nvarchar(6)    = '',
	@발령전월           nvarchar(6)    = '',
	@직무코드           nvarchar(10)   = '',
	@직군코드           nvarchar(10)   = '',   
	@권한코드           nvarchar(10)   = '',
	
	@조직권한코드       nvarchar(10)   = '',

	@계좌번호           nvarchar(20)   = '',
	@은행               nvarchar(30)   = '',
	@예금주             nvarchar(30)   = '',
	@퇴직여부           nvarchar(1)    = '',
	@퇴직일자           nvarchar(8)    = '',
	@계약시작일자       nvarchar(8)    = '',
	@계약종료일자       nvarchar(8)    = '',
	@외국인여부         nvarchar(1)    = '',
	@국적               nvarchar(30)   = '',
	@정산대상			nvarchar(1)   = '',
	@분급대상여부       nvarchar(1)    = '',
	@활동여부           nvarchar(1)    = '',
	@협회등록상태       nvarchar(10)   = '',
	@협회고유번호		nvarchar(20)   = '',
	@교육이수여부       nvarchar(1)    = '',
	@생보모집정지대상   nvarchar(1)    = '',
	@손보모집정지대상   nvarchar(1)    = '',
	@회사코드           nvarchar(10)   = '',
	@최종조직변경일     nvarchar(8)    = '',	 
	@도입자사원코드     nvarchar(10)   = '',
	@도입자수수료지급여부  nvarchar(1) = '',

	--@팀장등급           nvarchar(10)   = '',
	--@팀장등급적용년월   nvarchar(6)    = '',

	@고유번호           nvarchar(20)   = '',
	@논리삭제여부       nvarchar(1)    = '',
	@삭제사유           nvarchar(100)  = '',
	@등록사원코드       nvarchar(10)   = '',

	@위촉일자           nvarchar(8)    = '',
	@해촉일자           nvarchar(8)    = '',
	@사원구분           nvarchar(10)    = '',
	@재직구분           nvarchar(10)    = '',
	@생보사             nvarchar(10)    = '',
	@생보사자격         nvarchar(10)    = '',
	@손보사             nvarchar(10)    = '',
	@손보사자격         nvarchar(10)    = '',
	@비고               text='',
	@변액자격           varchar(10) = '',
	@변액번호           varchar(50) = '',
	@변액일자           varchar(8)=''   ,
	@재직상세           varchar(3)=''  ,
	@직책위임월         varchar(6) = '',
	
	@협회지점번호	    varchar(10) = '', -- 20191218 김진영 추가
	@계좌_비고		    varchar(100) = '', -- 20190102 김진영 추가
	@계좌_관계		    varchar(10) = '', -- 20190102 김진영 추가
	@변액자격증종류		varchar(10) = '', -- 20190202 김진영 추가
	@실제생일			varchar(8) = '' ,-- 20190224 김진영 추가
	@발령일자			varchar(8) = '' -- 20200602 김진영 추가
AS
  --  직급, 직책 변경관련 사항 
	--	 화면상 :  직급 : @직책코드 
	--	 화면상 :  직책 : @권한코드
	--                    @재직상세 
	--                    @발령월

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON; 

 -- 암호화처리를 위해 대칭키 오픈
 OPEN SYMMETRIC KEY metlife_DBFieldSymmetricKey                -- 대칭 Key
 DECRYPTION BY CERTIFICATE metlife_DBFieldCertificate          -- 인증 Key 명칭
 WITH PASSWORD = 'metlifefs_0501_Cert';

 
DECLARE @YN_RETIRE			AS	NVARCHAR(1);
DECLARE @COUNT				AS  INT;
DECLARE @MSG				AS  NVARCHAR(200);
DECLARE @YN_USE				AS	NVARCHAR(1);
DECLARE @DT_REORG			AS	NVARCHAR(6);	--조직개편 및 변경월
DECLARE @CHEIF_HP			AS	NVARCHAR(15);	--점포장 연락처 점포정보의 업데이트용

declare @ToDay				varchar(8)='',
      --@직책발령전월  		varchar(6)='',
		@팀장등급적용전월   varchar(6)='',

		@이전직급			varchar(10), 
        @이전재직상태		varchar(10),
		@이전_권한코드      varchar(10),
		@이전_조직권한코드  varchar(10),
		@이전_팀장등급      varchar(3),
		@이전_팀장등급적용년월 varchar(6),

		@변경후_본부   varchar(10),
		@변경후_지사   varchar(10),
		@변경후_지점   varchar(10),
		@변경후_팀     varchar(10),
		@변경후_본부명 varchar(50),          
		@변경후_지사명 varchar(50),                    
		@변경후_지점명 varchar(50),                    
		@변경후_팀명   varchar(50),
		@직급변경시_위촉차월  varchar(10) ,
		@변경전_재직상세 varchar(5)     ,
		@ERR_메시지      varchar(100)


-- 임시처리...
--if (isnull(@CD_COMPANY,'') = '') set @CD_COMPANY = '000'   -- 임시...
--if (isnull(@ACCTARGETYN,'') = '') set @ACCTARGETYN = 'T' 
--set @DIVTARGETYN   = 'F'
--set @STANDARDYN    = 'T'
--set @YN_MOVETARKET = 'F'
--set @YN_EDU        = 'F'
--set @LIFE_SUSPEND_YN = 'F'
--set @FIRE_SUSPEND_YN = 'F'
--set @NO_REGIST = 'test'
--set @DT_REGIST = 'test'
--set @NO_MODIFY = ''
--set @DT_MODIFY = ''
 --IF (@팀장등급 IS NULL) SET @팀장등급=''
 if (isnull(@최종조직변경일,'') ='') begin
    SET @최종조직변경일 = CONVERT(NVARCHAR(8), getDate(), 112)
 end

 set @주민번호 = replace(@주민번호,'-','')

--select @ToDay	= @발령일  -- CONVERT(varchar(8), getdate(), 112)
    --set @발령일_전일자	= CONVERT(nvarchar(8), DATEADD(D,-30,@발령일),112)   --CONVERT(varchar(8), getdate()-1, 112)
	--set @발령일			= CONVERT(nvarchar(8), @발령일,112)

--사원코드가 존재할 경우 업데이트로 변경
    if exists(select 'X' from 사원마스터 where 사원코드 = @사원코드 ) set @MOD = 'U' 

	-- 이전자료 체크...
    select @이전직급		  = 직책코드, 
	       @이전재직상태	  = 퇴직여부,
		   @이전_권한코드     = isnull(권한코드,''),
		   @이전_조직권한코드 = isnull(조직권한코드,'') ,
		   @직급변경시_위촉차월 = 위촉차월수,
		   @변경전_재직상세     = 재직상세

		   --@이전_팀장등급     = isnull(팀장등급,''),
		   --@이전_팀장등급적용년월 = isnull(팀장등급적용년월,'')
      from 사원마스터v  
	 where 사원코드 = @사원코드
	
	  
 -- 정산 점포코드 (지점) 찾기, 직상점포코드의 지점필드 사용.
    --SELECT @점포코드 = 지점 FROM 점포마스터 WHERE 점포코드 = @직상점포코드 
	
	if (@MOD='I' and isnull(@직상점포코드,'') ='' )
	BEGIN
			SET @MSG = '[' + @사원명 +  '] 사원의 조직이 선택 되어야 합니다.';

			RAISERROR(@MSG,16,-1)
			RETURN
	END

	SELECT @점포코드 =  @직상점포코드

	--퇴직일이 빈값이면 NULL UPDATE
	IF (@퇴직일자 = '' or @퇴직일자 is null)
		BEGIN
			SET @퇴직일자 = NULL;
			SET @퇴직여부 = 'F';
			SET @YN_USE = 'T';
		END
	ELSE 
		BEGIN 
			SET @퇴직여부 = 'T';
			SET @YN_USE = 'F';
		END

	
 IF @MOD = 'I'   -- 신규등록처리...
	BEGIN
		--임의로 주민번호 없이 등록하는 경우는 체크 안함
		--IF @NO_RES1 + @NO_RES2 <> ''
		--BEGIN
			-- 주민번호 중복확인
			-- 재직자중 주민번호 중복 시 등록 불가
			-- 후보자도 주민번호 존재여부 확인 _ 2025-12-02 김범진
			IF EXISTS(SELECT 'X' FROM 사원마스터 WHERE	주민번호 = @주민번호 AND (재직구분='001' OR 재직구분='100' OR 재직구분='003'))
			BEGIN 
			    SET @MSG = '[' + @사원명 +  '] 은 동일한 주민번호가 존재합니다.';
				RAISERROR(@MSG,16,-1)             
				RETURN  
			END
		 
			-- 재직자중 이름 주민 핸드폰이 동일한자 등록불가
		/*
			SELECT	@COUNT = COUNT(*) 
			FROM	HU_PERSON_MST					HU
					LEFT OUTER JOIN HU_PERSOND	HD	ON	HU.NO_EMP = HD.NO_EMP

			WHERE	CONVERT(nvarchar, DecryptByKey(HU.ENCRYPT_RES)) = @NO_RES1 + @NO_RES2
			AND		ISNULL(YN_RETIRE, 'F') = 'F'
			AND		HU.NM_KORNAME = @NM_KORNAME
			AND		HD.NO_HP1 + HD.NO_HP2 + HD.NO_HP3 = @NO_HP1 + @NO_HP2 + @NO_HP3
			;

			IF @COUNT > 0
			BEGIN 
				SET @MSG = '[' + @NM_KORNAME +  ']님과 동일한 주민번호, 성명, 핸드폰 정보를 가진 사원이 존재합니다.';
				RAISERROR(@MSG,16,-1)             
				RETURN       
			END
		END		
		*/
		
		--새 사번 부여 임시...			
		--SELECT @사원코드 = MAX(사원코드) + 1
		--FROM   사원마스터
		--WHERE  사원코드 <> 'ADMIN' 
		 

		if isnull(@사원코드,'') = '' begin  -- 사번없으면 신규생성... 
			-- 사번생성.. 사업단별 코드 M00 + 0000 형태임.
			 declare @rtnNum varchar(10), @사업단구분 char(3)  

		    select @사업단구분 = isnull(사업단구분코드,'M99') from 점포마스터 
			 where 점포코드 = ( select top 1 사업단 from 점포마스터v where 점포코드 = @직상점포코드)
			  
			 exec P_사번채번 '사원코드',@사업단구분,@rtnNum output  			
			 SELECT @사원코드 =  @사업단구분+ REPLICATE('0', 4 - LEN(@rtnNum)) + @rtnNum						        
        end
		  
		 -- 주민번호 중복 체크.... 
	   /*if (@주민번호중복여부 not in ('T')) begin
			 if exists(select 'x' from 사원마스터 (nolock) where 주민번호 = @주민번호)
			 begin
				   select top 1 @ERR_사원코드 = 사원코드,
								@ERR_사원명   = 사원명,
								@ERR_사업단   = isnull(본부명,''),
								@ERR_재직     = isnull(재직구분,'') 
					from 사원마스터v (nolock) where 주민번호 = @주민번호

					set @ERR_메시지 = '이미 등록된 주민번호 !! [ '+@ERR_사업단+' : '+@ERR_사원코드+' : '+@ERR_사원명+' : '+@ERR_재직+' ] 전출입동의서 필요자 메가본사문의(인사담당자)'
				
					--select 사원코드,사원명,본부명,재직구분 from 사원마스터v where 주민번호 ='2887777777777'

					--  set @ERR_메시지 =' 주민번호 중복 '
				   Raiserror(@ERR_메시지,16, 1, '', '', '')
				   return
				end
        end
		*/
		--주민번호 7번째 수가 (1 ~ 6) 아닌 경우 에러 발생 (※2017.09.07 백성흠 추가)
		--메가 GA : 백지수 과장 요청에 의함.
		-- 주민번호 7번째 수 7~8인 경우도 제한 해제 (2022-05-17 박수경님 요청)
		IF SUBSTRING(@주민번호,7,1) IN ('0','9') 
		BEGIN
			   SET @ERR_메시지 = '주민번호 오류 !! [ 주민번호 7번째 수 : '+SUBSTRING(@주민번호,7,1)+' ] 관리자에게 문의하세요!'
				
			   Raiserror(@ERR_메시지,16, 1, '', '', '')
			   return   
		END


		 
    begin Tran
		-- 1. 인사기본정보  ======================================================================================================
		-- 20170324 s 정산대상, 분급대상여부, 활동여부에 초기값 등록
		IF ISNULL(@정산대상, '') = ''
		BEGIN
			SET @정산대상 = 'T';
		END

		IF ISNULL(@분급대상여부, '') = ''
		BEGIN
			SET @분급대상여부 = 'F';
		END

		IF ISNULL(@활동여부, '') = ''
		BEGIN
			SET @활동여부 = 'F';
		END

		INSERT INTO 사원마스터
					(	 
					 사원코드      
					,주민번호$$    
					,사원명       ,사원명_한자      ,사원명_영문       ,성별             ,사진             ,출신회사         ,입사구분   
					,입사일자	   ,이메일           ,주민등록지주소1  ,주민등록지주소2  ,주민등록지우편번호, 실제생일
					,현주소1      ,현주소2			,현주소우편번호    ,전화번호		 
					,휴대폰1$$    ,휴대폰2$$        ,휴대폰3$$    
					,직상점포     ,점포코드         ,직위코드
					,직책코드     ,직무코드  		,직군코드 		   , 퇴직여부 -- ,계좌번호		 ,은행 		       ,예금주			 ,퇴직여부           
					,퇴직일자	  ,계약시작일자     ,계약종료일자      ,외국인여부		 ,국적             ,정산대상		 ,분급대상여부     
					,활동여부     ,협회등록상태		,협회고유번호	   ,교육이수여부	 ,생보모집정지대상 ,손보모집정지대상 ,회사코드		-- ,채널	 
					,최종조직변경일	   ,도입자사원코드   ,도입자수수료지급여부	 
					,고유번호	  ,논리삭제여부    ,삭제사유 	       ,등록사원코드     ,등록일자         ,수정사원코드	  ,수정일자
					,위촉일자     ,해촉일자       ,사원구분            ,재직구분         ,생보사           ,생보사자격        ,손보사     ,손보사자격, 비고
					,변액자격     ,변액번호       ,변액일자           , 재직상세
					,소속지점협회코드
					,변액자격증종류
					)
        SELECT		@사원코드      
					--,@주민번호  
					,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @주민번호)   
					,@사원명       ,@사원명_한자	,@사원명_영문	   ,@성별            ,@사진            ,@출신회사        ,@입사구분   
					,@입사일자     ,@이메일          ,@주민등록지주소1 ,@주민등록지주소2  ,@주민등록지우편번호  , @실제생일
					,@현주소1      ,@현주소2		,@현주소우편번호   ,@전화번호		 
					--,@휴대폰1      ,@휴대폰2        ,@휴대폰3	
					,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰1)   
					,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰2)   
					,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰3)   	   
					,@직상점포코드 ,@점포코드		,@권한코드         
					,@직책코드     ,@직무코드  		,@직군코드 	  	   ,@퇴직여부 --,@계좌번호		 ,@은행 		   ,@예금주		      ,@퇴직여부           
					,@퇴직일자	   ,@계약시작일자   ,@계약종료일자     ,@외국인여부		 ,@국적            ,@정산대상         ,@분급대상여부     
					,@활동여부     ,@협회등록상태   ,@협회고유번호	   ,@교육이수여부	 ,@생보모집정지대상,@손보모집정지대상 ,@회사코드		 -- ,채널 
				    ,@최종조직변경일   ,@도입자사원코드  ,@도입자수수료지급여부		 
					,@고유번호     ,@논리삭제여부   ,@삭제사유 	    ,@등록사원코드     ,GETDATE()		 ,@등록사원코드    ,GETDATE()
					,@위촉일자     ,@해촉일자       ,@사원구분      ,@재직구분         ,@생보사          ,@생보사자격      ,@손보사     ,@손보사자격 , @비고
					,@변액자격     ,@변액번호       ,@변액일자      , @재직상세
					,@협회지점번호
					,@변액자격증종류
					  
		--FROM	점포마스터
		--WHERE	점포코드 = @직상점포코드

		-- 변경하려는 조직의 조직시작일자 체크... 2022.03.16 추가
		if not exists(  select 'x'
						FROM	점포마스터_현시점V
						where	점포코드 = @직상점포코드
						and		left(@입사일자,6) between 시작년월 and 종료년월)
		begin  
		    set @ERR_메시지 = ' 조직변경월('+left(@입사일자,6)+') 보다 상위조직중, 조직변경 시작일자가 더 큰조직이 존재합니다.[변경불가] 업무팀에 문의해주세요.!! ' 
		   Raiserror(@ERR_메시지,16, 1, '', '', '')
		   return 
		end  

          -- 2. 사원점포 변경이력 신규등록 ========================================================================================
		INSERT	사원점포변경이력
				(사원코드,	시작년월,					종료년월,	변경일자,								변경구분, 변경사유,
				회사코드,	채널,	본부,	사업단,	지사,	지점,	팀,
				점포코드01,	점포코드02,		점포코드03,		점포코드04,  직상점포코드, 직급코드, 직책코드, 
				직책위임월,
				등록사원코드,		등록일자,
				수정사원코드,		수정일자 )
		SELECT	
				@사원코드,	left(@입사일자,6)+'01',	'99991231',	CONVERT(NVARCHAR(8), getDate(), 112),	'00',	'사원신규등록', --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
				회사코드,	사업단,	본부,	'',	지점,	센터,	팀,
				점포코드01,	점포코드02,		점포코드03,		점포코드04,  @직상점포코드,@직책코드, @권한코드, 
				left(@입사일자,6) ,
				@등록사원코드,		getdate(),--@DT_REGIST,
				@등록사원코드,		getdate() --@DT_MODIFY
		FROM	점포마스터_현시점V
		where	점포코드 = @직상점포코드

          -- 3. 사원직급변경이력 ==================================================================
		INSERT	사원_직급변경이력(
				사원코드,	시작일자,	종료일자,	재직구분,	변경구분,	직급코드, 권한코드,	등록사원코드,	등록일자,	수정사원코드,	수정일자)
		VALUES	(
				@사원코드,	@입사일자,	'99991231',	@직급변경시_위촉차월,		'신규등록', @직책코드, @권한코드,	@등록사원코드,	getdate(),	@등록사원코드,	getdate())	
		
		-- 4. 은행정보 ---------------------------------------
		if (@은행 is not null ) begin
		  insert into 사원_계좌정보(사원코드, 계좌구분,관계, 시작일자, 종료일자,은행코드,계좌번호$$,비고,예금주,등록사원코드)
		  select @사원코드, '01', @계좌_관계,@입사일자,'99991231',@은행,EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @계좌번호)
		         ,@계좌_비고,@예금주,@등록사원코드
		end	 
		  -- 4. 팀장등급_변경이력 ==================================================================
       /* IF @팀장등급 <> '' BEGIN
			INSERT	사원_팀장등급_변경이력(
					사원코드,	시작일자,	종료일자,	팀장등급,	비고,  등록사원코드,	등록일자,	수정사원코드,	수정일자)
			VALUES	(
					@사원코드,	@팀장등급적용년월,	'999912',	@팀장등급,	'신규등록', @등록사원코드,	getdate(),	@등록사원코드,	getdate())	
		END
	*/	    
		  -- 5. 로그인 정보 ======================================================================================================

		
		INSERT INTO	SY_SYSUSER
					(	ID_USER	       ,NO_EMP	   ,NO_PASSWORD      ,NO_BFPASSWORD  
					   ,DT_PASSWORD
					   ,NO_PASSPERIOD  ,CD_AUTHORITY  ,CD_ORG_AUTHORITY  ,YN_ADMIN		 ,YN_USE		 ,NO_REGIST
					   ,DT_REGIST	   ,NO_MODIST	  ,DT_MODIFY , IMSI_PWD)
		  VALUES	( @사원코드	   , @사원코드
				--	, HASHBYTES('SHA2_512','Met!'+right(@주민번호,7))  --,  dbo.UFN_암호화함수(left(@주민번호,7),5897601)  
				--	, HASHBYTES('SHA2_512','Met!'+right(@주민번호,7)) --right(@주민번호,7)  --,  dbo.UFN_암호화함수(left(@주민번호,7),5897601)  
					, HASHBYTES('SHA2_512',left(@주민번호,6))  --,  dbo.UFN_암호화함수(left(@주민번호,7),5897601)  
					, HASHBYTES('SHA2_512',left(@주민번호,6)) --right(@주민번호,7)  --,  dbo.UFN_암호화함수(left(@주민번호,7),5897601)  
					, CONVERT(NVARCHAR(8), getDate(), 112)
					, '90'		,	@권한코드     ,@조직권한코드 ,'F'		    ,@YN_USE		,@등록사원코드
					, getDate()	,	@등록사원코드 ,getDate() , @사원코드
				)

		--===========================================================================================================================
		-- 6. 사원지급율(표준) 생성
		-- EXEC P_사원마스터_유지규정생성 @직상점포코드,@사원코드,@등록사원코드

		 

		-- 조직정보셋팅...
		select @변경후_본부 = 사업단,     @변경후_지사 = 본부,     @변경후_지점 = 지점,     @변경후_팀 = 팀,
		       @변경후_본부명 = 사업단명, @변경후_지사명 = 본부명, @변경후_지점명 = 지점명, @변경후_팀명 = 팀명 
		FROM	점포마스터v
		WHERE	점포코드 = @직상점포코드

       -- A:입사 ,  
	   exec	P_SY_사원정보변경이력_등록 
			  'A'                   
			, @최종조직변경일               
			, @주민번호                
			, ''         
			, ''           

			, ''             
			, ''             
			, ''             
			, ''               
			, ''           
			, ''           
			, ''           
			, ''
			, ''         
			, ''
			         
			, @사원코드         
			, @사원명           

			, @변경후_본부             
			, @변경후_지사             
			, @변경후_지점             
			, @변경후_팀               

			, @변경후_본부명           
			, @변경후_지사명           
			, @변경후_지점명           
			, @변경후_팀명             

			, @직책코드         
			, @권한코드         
			, '사원신규등록'
			, @등록사원코드 
			, @변경전_재직상세 
			, @재직상세    
			      

		IF @@ERROR > 0 
		 ROLLBACK TRAN 
		ELSE 
		 COMMIT TRAN
		   
    END
    
	IF @MOD = 'U'   -- 수정 처리...
	BEGIN
        -- 조직정보셋팅...
		select @변경후_본부 = 사업단,     @변경후_지사 = 본부,     @변경후_지점 = 지점,     @변경후_팀 = 팀,
		       @변경후_본부명 = 사업단명, @변경후_지사명 = 본부명, @변경후_지점명 = 지점명, @변경후_팀명 = 팀명 
		FROM	점포마스터v
		WHERE	점포코드 = @직상점포코드

		IF @이전재직상태 = 'F' AND @퇴직여부 = 'T'  ---------------------------------------------------------------------
				BEGIN
				/*	IF EXISTS   (
								SELECT  1
								FROM    사원_생손보협회등록말소이력
								WHERE   사원코드 = @사원코드
								AND     (
										(ISNULL(협회등록일자, '') <> '' AND ISNULL(협회말소일자, '') = '')
										)
								)
					BEGIN
						SET @MSG = '[' + @사원명 +  '] 은 퇴직전 협회말소 처리를 하셔야 합니다.';

						RAISERROR(@MSG,16,-1)
						RETURN
					END
                 */
				 /*
					IF EXISTS   (
								SELECT  1
								FROM    사원_사용인코드 
								WHERE   사원코드 = @사원코드
								AND     ISNULL(해촉일자, '') = ''
								)
					BEGIN
						SET @MSG = '[' + @사원명 +  '] 은 퇴직전 원수사 FP코드를 해촉 처리를 하셔야 합니다.';

						RAISERROR(@MSG,16,-1)
						RETURN
					END
                */
					
					-- C:퇴사 ,  --------------------------------
				   exec	P_SY_사원정보변경이력_등록 
						  'C'                   
						, @최종조직변경일               
						, @주민번호                
						, @사원코드         
						, @사원명
						, @변경후_본부             
						, @변경후_지사             
						, @변경후_지점             
						, @변경후_팀               

						, @변경후_본부명           
						, @변경후_지사명           
						, @변경후_지점명           
						, @변경후_팀명    

						, @직책코드       
						, @권한코드
			         
						, @사원코드         
						, @사원명           

						, ''             
						, ''             
						, ''             
						, ''               

						, ''           
						, ''           
						, ''           
						, ''             

						, ''         
						, ''         
						,  @퇴직일자 
						, @등록사원코드 
						, @변경전_재직상세 
			            , @재직상세        
                      -------------------------------------------

				END

			 UPDATE 사원마스터
			 SET 		
				-- 주민번호             = @주민번호    
				 주민번호$$ = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @주민번호) 
				,사원명               = @사원명             
				,사원명_한자          = @사원명_한자        
				,사원명_영문          = @사원명_영문        
				,성별                 = @성별       
				,@실제생일			  = @실제생일
				,사진                 = @사진               
				,출신회사             = @출신회사           
				,입사일자             = @입사일자           
				,입사구분             = @입사구분           
				--,사대보험가입일       = @사대보험가입일 
				,이메일               = @이메일             
				,주민등록지주소1      = @주민등록지주소1    
				,주민등록지주소2      = @주민등록지주소2    
				,주민등록지우편번호   = @주민등록지우편번호 
				,현주소1              = @현주소1            
				,현주소2              = @현주소2            
				,현주소우편번호       = @현주소우편번호
				,전화번호             = @전화번호
				 
				,휴대폰1$$			  = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰1) 
				,휴대폰2$$            = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰2)  
				,휴대폰3$$            = EncryptByKey(Key_GUID('metlife_DBFieldSymmetricKey'), @휴대폰3)    
				   
				,점포코드             = @점포코드           
				,직위코드             = @권한코드           
				,직책코드             = @직책코드           
				,직무코드             = @직무코드           
				,직군코드             = @직군코드 
				--,권한코드             = @권한코드       
				--,계좌번호             = @계좌번호           
				--,은행                 = @은행               
				--,예금주               = @예금주             
				,퇴직여부             = @퇴직여부           
				,퇴직일자             = @퇴직일자           
				,계약시작일자         = @계약시작일자       
				,계약종료일자         = @계약종료일자       
				,외국인여부           = @외국인여부         
				,국적                 = @국적     
				,정산대상			  = @정산대상  
				,분급대상여부         = @분급대상여부       
				,활동여부             = @활동여부           
				,협회등록상태         = @협회등록상태 
				,협회고유번호		  = @협회고유번호      
				,교육이수여부         = @교육이수여부       
				,생보모집정지대상     = @생보모집정지대상   
				,손보모집정지대상     = @손보모집정지대상   
				,회사코드             = @회사코드           
				,최종조직변경일       = @최종조직변경일     
				,도입자사원코드       = @도입자사원코드     
				,도입자수수료지급여부 = @도입자수수료지급여부 
				,고유번호			  = @고유번호           
				,논리삭제여부         = @논리삭제여부       
				,삭제사유             = @삭제사유           
				,수정사원코드         = @등록사원코드
				,수정일자             = getdate()  
				,위촉일자             = @위촉일자     
				,해촉일자             = @해촉일자       
				,사원구분             = @사원구분      
				,재직구분             = @재직구분         
				,생보사               = @생보사          
				,생보사자격           = @생보사자격      
				,손보사               = @손보사     
				,손보사자격           = @손보사자격  
				,비고                 = @비고 
				,변액자격             = @변액자격
				,변액번호             = @변액번호
				,변액일자             = @변액일자
				,변액자격증종류		  = @변액자격증종류
				,재직상세             = @재직상세
				,소속지점협회코드	  = @협회지점번호
			 WHERE
				사원코드 = @사원코드

             -- fp수수료환경셋팅의 정산대상자 처리... 2017.03.09 변경
             -- update a 
			 --    set ACCTARGETYN = @정산대상  -- F, T
			 --	from FI_FP_ACCOUNT a			    
             --  where no_emp = @사원코드 
              ------------------------------------------


	 -- select * from 사원점포변경이력 where 사원코드 ='000904' 


	   IF @@ROWCOUNT > 0
       BEGIN			

	   
		   declare @이전발령년월 varchar(8) , @이전직책위임월 varchar(8), @조직시작년월 varchar(8), @현재일자 varchar(8)
		   set @현재일자 = convert(varchar(8),getdate(),112)

			IF	(@이전직급 <> @직책코드) --or (@이전_권한코드 <> @권한코드 ) -- or @이전재직상태 <> @재직구분  
				BEGIN

				   select @이전발령년월 = max(시작일자) from 사원_직급변경이력 			    
				   WHERE 사원코드 =   @사원코드
				  	 and 종료일자 = '99991231'	
				 
					/* 
				  select @이전발령년월 =  max(시작년월) , @이전직책위임월 = max(직책위임월) 
				    from 사원점포변경이력 			    
				   WHERE 사원코드 =   @사원코드
				  	 and 종료년월 = '999912'	
					 	*/			
						 
				-- if ( @현재일자 <> @이전발령년월 ) begin
				--     set @발령전월 =   convert(varchar(8),dateadd(d,-1,@현재일자),112)
				--	 set @조직시작년월 = @현재일자 
				-- end
                 --else begin 
				    --  set @이전발령년월 =   convert(varchar(8),dateadd(d,-1,@발령일자),112)
				      set @이전발령년월 =   convert(varchar(8),dateadd(d,-1,@현재일자),112) -- 변경일자 이전일로 변경 2023-02-08
					  set @조직시작년월 =  convert(varchar(8), getdate(),112)
				-- end
/*  
				  if (isnull(@발령월,'') = '' or @이전발령년월 = @발령월)  begin
				        SET @MSG = ' 직책변경을 하실려면, 발령월을 정확히 선택하셔야 합니다.';
						RAISERROR(@MSG,16,-1)
						RETURN
				  end
*/ 
			 -- 직급이력, 이전직급을 어제일자료, 변경된직급등록 ----------------------------------------
			/* if (@발령월 = @이전발령년월 ) begin
			     
					 UPDATE 사원_직급변경이력 
						SET 직급코드 = @직책코드,
							권한코드 = @권한코드,
							변경구분 = '수정변경',
							수정사원코드 =@등록사원코드,
							수정일자 = getdate()
					  WHERE	사원코드 = @사원코드
						and 종료일자 = '99991231'
                  */ /*
                    update a
					  set 직급코드 = @직책코드,
					      직책코드 = @권한코드,
						  수정사원코드 =@등록사원코드,
						  수정일자 = getdate()
					 from 사원점포변경이력 a
					where 사원코드 = @사원코드
					  and 종료년월 = '999912'
					  */
            --   end

			-- else  -- 새롭게 직책 바뀐거 반영..

			 --  begin
			   /*
			       UPDATE 사원점포변경이력 
					SET 종료년월 = @발령전월,
					    변경구분 = '수정변경',
						수정사원코드 =@등록사원코드,
						수정일자 = getdate()
					WHERE	사원코드 = @사원코드
							and 종료년월 = '999912'
                    
					INSERT	사원점포변경이력
							(사원코드,	시작년월,종료년월,	변경일자,	변경구분, 변경사유,
							회사코드,	채널,	본부,	사업단,	지사,	지점,	팀,
							점포코드01,	점포코드02,		점포코드03,		점포코드04,  직상점포코드, 직급코드, 직책코드, 직책위임월,
							등록사원코드,		등록일자,
							수정사원코드,		수정일자 )
					SELECT	
							@사원코드,	@조직시작년월,	'999912',	CONVERT(NVARCHAR(8), getDate(), 112),	'00',	'사원수정', --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
							회사코드,	사업단,	본부,	'',	지점,	센터,	팀,
							점포코드01,	점포코드02,		점포코드03,		점포코드04,  @직상점포코드,@직책코드, @권한코드, @직책위임월,
							@등록사원코드,		getdate(),--@DT_REGIST,
							@등록사원코드,		getdate() --@DT_MODIFY
					FROM	점포마스터_현시점V
					where	점포코드 = @직상점포코드
                 */
               
					UPDATE 사원_직급변경이력 
					SET 종료일자 = @이전발령년월,
					    변경구분 = '수정변경',
						수정사원코드 =@등록사원코드,
						수정일자 = getdate()
					WHERE	사원코드 = @사원코드
							and 종료일자 = '99991231'

					INSERT 사원_직급변경이력
					   (사원코드,
						시작일자,
						종료일자,
						재직구분,
						변경구분,
						직급코드,
						권한코드,
						등록사원코드,
						등록일자,
						수정사원코드,
						수정일자)
					VALUES
						(@사원코드,
						 @조직시작년월, --@발령일자,
						 '99991231',
						 @재직구분,
						-- @직급변경시_위촉차월 ,  --case when @퇴직여부='T' then '퇴직' else '재직' end,
						 '수정변경',
						 @직책코드,
						 @권한코드,
						 @등록사원코드,
						 GETDATE(),
						 @등록사원코드,
						 GETDATE()
						 ) 
						 
             --   end

				-- sy_sysuser$$ 권한 변경하기... 권한이 변경된경우.
				if (@이전_권한코드 <> @권한코드 ) begin
				   
				  update a 
					 set CD_AUTHORITY     = @권한코드,
					     CD_ORG_AUTHORITY = (select 권한분류 from SY_권한관리(nolock) where 권한코드 = @권한코드)
					from sy_sysuser$$ a 
					where no_emp = @사원코드

					/* 2020.06.12 손혜진 주석처리 : 백지수 과장 요청 - 소속조직레벨과 권한레벨이 안맞을 수 있음, 사업단에서 관리할 사항
					-- 2020.06.09 손혜진추가 : 권한보다 상위 조직인 경우 해당 하위 조직 전체가 조회 가능해지는 문제로 강등처리
					-- 1. 권한은 팀레벨, 소속은 지점이상 => 강제로 FC 로 강등.------------------
					 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
					update a2 
					  set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
					from 사원마스터v a
					 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
					 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
					where a.권한코드 in ('00060','00061','00062','00063')  -- 팀레벨
					  and b.점포레벨 < 6  -- 지점이상인 경우...
					  and a.사원코드 = @사원코드


					-- 2. 권한은 센터레벨, 소속은 지점이상 => 강제로 FC 로 강등. --------------
					 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY 
					 update a2 
						set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
					   from 사원마스터v a
						 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
						 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
					 where a.권한코드 in ('00050','00051','00052','00053')  -- 센터레벨
					   and b.점포레벨 < 5  -- 지점이상인 경우...
					   and a.사원코드 = @사원코드

  
					 -- 3. 권한은 지점레벨, 소속은 본부이상 => 강제로 FC 로 강등.--------------
					 -- select a2.CD_AUTHORITY, a2.CD_ORG_AUTHORITY ,a.*
						update a2 
						   set  CD_AUTHORITY= '00090' , CD_ORG_AUTHORITY = '99'
					   from 사원마스터v a
						 inner join SY_SYSUSER$$ a2 on a.사원코드 = a2.ID_USER
						 inner join 점포마스터v b on a.직상점포코드 = b.점포코드 
						where a.권한코드 in ('00040','00041','00042','00043')  -- 지점레벨
						  and b.점포레벨 < 4  -- 지점이상인 경우...
						  and a.사원코드 = @사원코드
					  -- 지점스탭이라 놔둠...M430309 : 송미숙 , 지점스텝
				    */

				end
				-- 비밀번호가 없는경우 강제셋팅..
				/*if exists(select 1 from sy_sysuser where no_emp = @사원코드 and isnull(NO_PASSWORD,'') = '' ) begin

				       update a 
					      set NO_PASSWORD = right(b.주민번호,7)  
                         from sy_sysuser a
                        inner join 사원마스터 b on a.no_emp = b.사원코드 
                        where isnull(NO_PASSWORD,'') =''
					      and 사원코드 = @사원코드 
						 
				end
				*/
					-- G: 직책변경,  IF @OLD_CD_JOBRES <> @CD_JOBRES

					
				   exec	P_SY_사원정보변경이력_등록 
						  'G'                   
						, @최종조직변경일              
						, @주민번호                
						, @사원코드         
						, @사원명
						, @변경후_본부             
						, @변경후_지사             
						, @변경후_지점             
						, @변경후_팀               

						, @변경후_본부명           
						, @변경후_지사명           
						, @변경후_지점명           
						, @변경후_팀명    

						, @이전직급       
						, @권한코드
			         
						, @사원코드         
						, @사원명           

						, ''             
						, ''             
						, ''             
						, ''               

						, ''           
						, ''           
						, ''           
						, ''             

						, @직책코드         
						, @권한코드         
						, '변경된직급등록'
						, @등록사원코드 
						, @변경전_재직상세 
			            , @재직상세       
			 ------------------------------------------------------------------------------------  		 
				END

				
            -- 팀장등급 변경이력
           /* IF	@이전_팀장등급 <> @팀장등급 -- or @이전재직상태 <> @재직구분
				BEGIN
				   
                   select @팀장등급적용전월 = convert(varchar(6),dateadd(m,-1,@팀장등급적용년월+'01'),112)
				   if @이전_팀장등급적용년월 >= @팀장등급적용전월 begin 
					   Raiserror('  팀장등급 적용년월이 이전 적용년월 이후가 아닙니다. 다시 확인하세요 !! ' ,16, -1, '', '', '')
					   return -1 
				   end
				 -- 팀장변경이력을 어제일자료, 변경된직급등록 ----------------------------------------
					UPDATE 사원_팀장등급_변경이력 
					   SET 종료일자 = @팀장등급적용전월
					 WHERE 사원코드 = @사원코드
					   and 종료일자 = '999912'

					INSERT 사원_팀장등급_변경이력
					   (사원코드, 시작일자, 종료일자, 팀장등급, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
					VALUES
						(@사원코드,	 @팀장등급적용년월, '999912',@팀장등급, '수정변경', @등록사원코드,	 GETDATE(), @등록사원코드, GETDATE() )
				 ------------------------------------------------------------------------------------  		
				 
						 
				END
			*/

				BEGIN
					-- 사용자관리(SY_SYSUSER)에 사용유무 업데이트
					UPDATE  SY_SYSUSER$$
					SET     YN_USE          = @YN_USE

					,       NO_MODIST       = @등록사원코드
					,       DT_MODIFY       = GETDATE()
					WHERE   ID_USER = @사원코드
					;
				END

		END
        
       -- 사용자 권한변경...
       if ( (@이전_권한코드  <> @권한코드) or (@이전_조직권한코드 <> @조직권한코드)) begin
	       update SY_SYSUSER$$ 
		      set CD_AUTHORITY = @권한코드,
			      CD_ORG_AUTHORITY = @조직권한코드,
				  YN_USE          = @YN_USE,
				  DT_MODIFY = getdate()
		   where ID_USER = @사원코드 		   
	       
				 -- F: 권한변경, IF @OLD_CD_AUTHORITY <> @CD_AUTHORITY
				   exec	P_SY_사원정보변경이력_등록 
						  'F'                   
						, @최종조직변경일             
						, @주민번호                
						, @사원코드         
						, @사원명
						, @변경후_본부             
						, @변경후_지사             
						, @변경후_지점             
						, @변경후_팀               

						, @변경후_본부명           
						, @변경후_지사명           
						, @변경후_지점명           
						, @변경후_팀명    

						, @이전직급       
						, @이전_권한코드
			         
						, @사원코드         
						, @사원명           

						, ''             
						, ''             
						, ''             
						, ''               

						, ''           
						, ''           
						, ''           
						, ''             

						, @직책코드         
						, @권한코드         
						, '변경된권한등록'
						, @등록사원코드  
						, @변경전_재직상세 
			            , @재직상세      
	   end 

		-- 20170206 S 사원마스터 변경시 점포의 지점장으로 등록되신분의 휴대폰 번호를 변경해 준다.
		/*IF @휴대폰1 IS NOT NULL AND LEN(@휴대폰1+@휴대폰2+@휴대폰3) >= 8
		BEGIN
			UPDATE 점포마스터 SET 휴대폰 = @휴대폰1+@휴대폰2+@휴대폰3 WHERE 협회등록지점장코드 = @사원코드
		END
		*/
	END
	
  -- 닫아줘야 함....
  CLOSE ALL SYMMETRIC KEYS
END

 
