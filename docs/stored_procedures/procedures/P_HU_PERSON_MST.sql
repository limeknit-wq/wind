

/*
P_HU_PERSON_MST 
 'I'					
,''	
,''	
,''	
,''	
,''	
,''	
,''	 
,''			
,'홍길동'			
,''			
,''
,''				
,''				
,''
,'20160130'				
,''
,'0000001873'				
,'0000001873'				
,''			
,'02'			

 select * from hu_person_mst_v where nm_korname  like '홍길동%'  -- no_emp ='216725'

 select * from HU_PERSON_HIS where  no_emp ='216725'
	
 */
  
CREATE PROC [dbo].[P_HU_PERSON_MST]
/*========================================================*/
-- 작성일	:	2012.08.28
-- 작성자	:	OH.J.S
-- 설명		:	인사마스터 저장

-- 변경이력	: 2016.01.25 GaSys	
/*========================================================*/
 @MOD					AS	NVARCHAR(1)   ='I'
,@NO_EMP				AS	NVARCHAR(10)  ='' 

,@OLD_CD_COMPANY		AS	NVARCHAR(10) =	''--
,@OLD_CD_BRANCH			AS	NVARCHAR(10) =	''--
,@OLD_CD_TEAM			AS	NVARCHAR(10) =	''--
,@OLD_CD_AUTHORITY		AS	NVARCHAR(10) =	''--
,@OLD_CD_JOBRES			AS	NVARCHAR(10) =	''--
,@OLD_YN_RETIRE			AS	NVARCHAR(1)	 =''
										  
,@CD_COMPANY			AS	NVARCHAR(10)  =	''  --사업장(지사)코드
,@NM_KORNAME			AS	NVARCHAR(40)  =''
,@NM_CHINAME			AS	NVARCHAR(40)  =''
,@NM_ENGNAME			AS	NVARCHAR(60)  =''
										 
,@NO_RES1				AS	NVARCHAR(6)	  =''
,@NO_RES2				AS	NVARCHAR(7)	  =''
,@IM_PHOTO				AS	NVARCHAR(100) =''
										   
,@DT_COENT				AS	NVARCHAR(8)	 =	''  --입사일
,@CD_EMPLOYEE			AS	NVARCHAR(10) =	''  --입사구분
										  
,@CD_DEPT				AS	NVARCHAR(10) =	''  --부서
,@CD_TEAM				AS	NVARCHAR(10) =	''  --팀
,@BR_TEAMCODE			AS	NVARCHAR(10) =	''  --지점별 팀코드
										  
,@CD_JOBPOS				AS	NVARCHAR(10) =	''  --직위
,@CD_JOBRES				AS	NVARCHAR(10) =	''  --직책
,@CD_AUTHORITY			AS	NVARCHAR(10) =	''  --권한그룹
										 
,@CD_JOBROLE			AS	NVARCHAR(10) =	''  --직무
,@CD_JOBGROUP			AS	NVARCHAR(10) =	''  --직군
										  
,@ACCOUNTNUM			AS	NVARCHAR(30) =	''  --계좌번호
,@BANKNM				AS	NVARCHAR(20) =	''  --은행
,@DEPOSITOR				AS	NVARCHAR(20) =	''  --예금주
										  
,@DT_RETIRE				AS	NVARCHAR(8)	 =	''  --퇴직일
,@CD_PRECOMPANY			AS	NVARCHAR(8)	 =	''  --출신회사
										   
,@NM_EMAIL				AS	NVARCHAR(60)  =''
,@NM_RESADDR1			AS	NVARCHAR(160) =''
,@NM_RESADDR2			AS	NVARCHAR(160) =''
,@NO_RESZIP				AS	NVARCHAR(6)	  =''
,@NM_CURRADDR1			AS	NVARCHAR(160) =''
,@NM_CURRADDR2			AS	NVARCHAR(160) =''
,@NO_CURRZIP			AS	NVARCHAR(6)	  =''
										 
,@YN_FOREIGN			AS	NVARCHAR(1)	  =''
,@CD_NATION				AS	NVARCHAR(30)  =''
										   
,@DT_SCONTRACT			AS	NVARCHAR(8)	 ='' --계약기간시작
,@DT_ECONTRACT			AS	NVARCHAR(8)	 ='' --계약기간종료
										  
,@ACCTARGETYN			AS	NVARCHAR(1)	  ='' --정산대상
,@WORKAREA				AS	NVARCHAR(10)  ='' --근무지
,@YN_MOVETARKET			AS	NVARCHAR(1)	  ='' --조직이동대상
										  
,@YN_LIFECERTIFY		AS	NVARCHAR(1)	  ='' --생보유자격여부
,@YN_FIRECERTIFY		AS	NVARCHAR(1)	  ='' --손보유자격여부
,@YN_SPECIAL			AS	NVARCHAR(1)	  ='' --특별위촉여부
										   
,@NM_DOMADDR			AS	NVARCHAR(80)  =''
,@NO_TP1				AS	NVARCHAR(3)	  =''
,@NO_TP2				AS	NVARCHAR(4)	  =''
,@NO_TP3				AS	NVARCHAR(4)	  =''
,@NO_HP1				AS	NVARCHAR(3)	  =''
,@NO_HP2				AS	NVARCHAR(4)	  =''
,@NO_HP3				AS	NVARCHAR(4)	  =''
,@NO_EP1				AS	NVARCHAR(3)	  =''
,@NO_EP2				AS	NVARCHAR(4)	  =''
,@NO_EP3				AS	NVARCHAR(4)	  =''
										  
,@NO_MFAM				AS	INT			  = 0
,@NO_FFAM				AS	INT			  = 0
,@NO_FAMNUM				AS	INT			  = 0
										  
,@DT_BIRTHDAY			AS	NVARCHAR(8)	  =''
,@YN_POSINEGA			AS	NVARCHAR(1)	  =''
,@YN_MARRIAGE			AS	NVARCHAR(1)	  =''
,@DT_MARRIAGE			AS	NVARCHAR(8)	  =''
										  
,@NM_HOBBY				AS	NVARCHAR(100) =''
,@NM_SPECIAL			AS	NVARCHAR(100) =''
,@CD_HOUSE				AS	NVARCHAR(10)  =''
,@CD_RELIGION			AS	NVARCHAR(10)  =''
,@NO_HIGHT				AS	NUMERIC(3, 0) = 0
,@NO_WEIGHT				AS	NUMERIC(3, 0) = 0
,@NO_LEYE				AS	NUMERIC(2, 1) = 0
,@NO_REYE				AS	NUMERIC(2, 1) = 0
,@YN_COLBLINDNESS		AS	NVARCHAR(1)	  =''
,@CD_BTYPE				AS	NVARCHAR(10)  =''
,@CD_MILGBN				AS	NVARCHAR(10)  =''
,@CD_MILGBN2			AS	NVARCHAR(10)  =''
,@CD_MILRETIREGBN		AS	NVARCHAR(10)  =''
,@CD_MILPOS				AS	NVARCHAR(10)  =''
,@CD_MILRETIRE			AS	NVARCHAR(10)  =''
										  
,@CD_VETERGBN			AS	NVARCHAR(10)  =''
,@CD_VETERKIND			AS	NVARCHAR(10)  =''
,@NO_VETERANCE			AS	NVARCHAR(15)  =''
,@NM_REFVETER			AS	NVARCHAR(30)  =''
,@CD_EMPOYEEPOS			AS	NVARCHAR(10)  =''
,@NM_RECOMMENDATION		AS	NVARCHAR(20)  =''
,@NM_RECRELATION		AS	NVARCHAR(50)  =''
,@CD_HANDICAP			AS	NVARCHAR(10)  =''
,@CD_HANDICAPGRD		AS	NVARCHAR(10)  =''
,@NM_HANDICAP			AS	NVARCHAR(100) =''
,@FOURINS_YN			AS	NVARCHAR(1)	  =''
										   
,@YN_EDU				AS	NVARCHAR(1)	  =''
										   
,@SEQNO					AS	INT			  =0
,@DT_REQUEST_IN			AS	NVARCHAR(8)	  =''
,@DT_REQUEST_OUT		AS	NVARCHAR(8)	  =''
,@DT_REGIST_KLIA		AS	NVARCHAR(8)	  =''
,@DT_CANCEL_KLIA		AS	NVARCHAR(8)	  =''
,@DT_REGIST_KNIA		AS	NVARCHAR(8)	  =''
,@DT_CANCEL_KNIA		AS	NVARCHAR(8)	  =''
,@NO_CI_QUALIFY			AS	NVARCHAR(32)  =''
,@DT_CI_QUALIFY			AS	NVARCHAR(8)	  =''
,@NM_ETC_QUALIFY		AS	NVARCHAR(32)  =''
,@DT_ETC_QUALIFY		AS	NVARCHAR(8)	  =''
,@DT_CERTJOIN			AS	NVARCHAR(8)	  =''
,@DT_CERTEXPIRE			AS	NVARCHAR(8)	  =''
,@DT_APPOINTED			AS	NVARCHAR(8)	  =''
										  
,@DT_REGIST_KLIA_EDU_S	AS	NVARCHAR(10)  =''
,@DT_REGIST_KLIA_EDU_E	AS	NVARCHAR(10)  =''
,@YN_KLIA_EDU_OLD		AS	NVARCHAR(1)	  =''
,@YN_KLIA_EDU			AS	NVARCHAR(1)	  =''
,@DT_REGIST_KNIA_EDU_S	AS	NVARCHAR(10)  =''
,@DT_REGIST_KNIA_EDU_E	AS	NVARCHAR(10)  =''
,@YN_KNIA_EDU_OLD		AS	NVARCHAR(1)	  =''
,@YN_KNIA_EDU			AS	NVARCHAR(1)	  =''
										   
,@LIFE_SUSPEND_YN		AS	NVARCHAR(1)	  =''
,@FIRE_SUSPEND_YN		AS	NVARCHAR(1)	  =''
										   
,@NO_REGIST				AS	NVARCHAR(10)  =''

AS

BEGIN
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;

DECLARE @YN_RETIRE			AS	NVARCHAR(1);
DECLARE @COUNT				AS  INT;
DECLARE @MSG				AS  NVARCHAR(200);
DECLARE @YN_USE				AS	NVARCHAR(1);
DECLARE @DT_REORG			AS	NVARCHAR(6);	--조직개편 및 변경월
DECLARE @CHEIF_HP			AS	NVARCHAR(15);	--점포장 연락처 점포정보의 업데이트용

-- 임시처리...
if (isnull(@CD_COMPANY,'') = '') set @CD_COMPANY = '000'   -- 임시...
if (isnull(@ACCTARGETYN,'') = '') set @ACCTARGETYN = 'T' 
--set @DIVTARGETYN   = 'F'
--set @STANDARDYN    = 'T'
set @YN_MOVETARKET = 'F'
set @YN_EDU        = 'F'
set @LIFE_SUSPEND_YN = 'F'
set @FIRE_SUSPEND_YN = 'F'
set @NO_REGIST = 'test'
--set @DT_REGIST = 'test'
--set @NO_MODIFY = ''
--set @DT_MODIFY = ''

	--퇴직일이 빈값이면 NULL UPDATE
	IF @DT_RETIRE = ''
		BEGIN
			SET @DT_RETIRE = NULL;
			SET @YN_RETIRE = 'F';
			SET @YN_USE = 'T';
		END
	ELSE 
		BEGIN
			SET @DT_RETIRE = @DT_RETIRE;
			SET @YN_RETIRE = 'T';
			SET @YN_USE = 'F';
		END

    if exists(select 'X' from HU_PERSON_MST where NO_EMP = @NO_EMP ) set @MOD = 'U'

	IF @MOD = 'I' 
	BEGIN
		--임의로 주민번호 없이 등록하는 경우는 체크 안함
		--IF @NO_RES1 + @NO_RES2 <> ''
		--BEGIN
			-- 주민번호 중복확인
			-- 재직자중 주민번호 중복 시 등록 불가
			/*
			SELECT	@COUNT = COUNT(*) 
			FROM	HU_PERSON_MST
			WHERE	CONVERT(nvarchar, DecryptByKey(ENCRYPT_RES)) = @NO_RES1 + @NO_RES2
			AND		ISNULL(YN_RETIRE, 'F') = 'F'
			;

			IF @COUNT > 0
			BEGIN 
				SET @MSG = '[' + @NM_KORNAME +  '] 은 동일한 주민번호가 존재합니다.';

				RAISERROR(@MSG,16,-1)             
				RETURN       
			END
		*/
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
		--새 사번 부여			
		SELECT @NO_EMP = MAX(NO_EMP) + 1
		FROM   HU_PERSON_MST
		WHERE  NO_EMP <> 'ADMIN'

		--인사기본정보
		INSERT INTO HU_PERSON_MST
					(	NO_EMP
					,	CD_COMPANY

					,	ENCRYPT_RES
					,	NM_KORNAME
					,	NM_CHINAME
					,	NM_ENGNAME
					,	CD_SEX
					,	IM_PHOTO
					,	CD_PRECOMPANY
					,	DT_COENT

					,	CD_EMPLOYEE
					,	NM_EMAIL
					,	NM_RESADDR1
					,	NM_RESADDR2
					,	NO_RESZIP
					,	NM_CURRADDR1
					,	NM_CURRADDR2
					,	NO_CURRZIP

					,	CD_DEPT
					,	CD_TEAM
					,	BR_TEAMCODE
					
					,	CD_JOBPOS
					,	CD_JOBRES
					,	CD_JOBROLE
					,	CD_JOBGROUP

					,	ACCOUNTNUM
					,	BANKNM
					,	DEPOSITOR

					,	YN_RETIRE
					,	DT_RETIRE
					,	DT_SCONTRACT
					,	DT_ECONTRACT

					,	YN_FOREIGN
					,	CD_NATION

					,	ACCTARGETYN
					,	WORKAREA
					,	YN_MOVETARKET

					,	BA_DEPTCD
					,	FA_DEPTCD

					,	YN_EDU
					,	LIFE_SUSPEND_YN
					,	FIRE_SUSPEND_YN

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					-- 조직정보 추가.
					, CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10
					)
			select		@NO_EMP
					,	@CD_COMPANY

					,	convert(varbinary,'') --EncryptByKey(Key_GUID('SSN_Key'), @NO_RES1 + @NO_RES2)
					,	@NM_KORNAME
					,	@NM_CHINAME
					,	@NM_ENGNAME
					,	(CASE	WHEN SUBSTRING(@NO_RES2,1,1) IN ('1','3','5','7') 
								THEN '1' 
								WHEN SUBSTRING(@NO_RES2,1,1) IN ('2','4','6','8')
								THEN '2' 
								ELSE ' ' 
						END)
					,	@IM_PHOTO
					,	@CD_COMPANY
					,	@DT_COENT

					,	@CD_EMPLOYEE
					,	@NM_EMAIL
					,	@NM_RESADDR1
					,	@NM_RESADDR2
					,	@NO_RESZIP
					,	@NM_CURRADDR1
					,	@NM_CURRADDR2
					,	@NO_CURRZIP

					,	@CD_DEPT
					,	@CD_TEAM
					,	@BR_TEAMCODE
					
					,	@CD_JOBPOS
					,	@CD_JOBRES
					,	@CD_JOBROLE
					,	@CD_JOBGROUP

					,	@ACCOUNTNUM
					,	@BANKNM
					,	@DEPOSITOR

					,	'F'
					,	@DT_RETIRE
					,	@DT_SCONTRACT
					,	@DT_ECONTRACT

					,	'F'
					,	@CD_NATION

					,	'T'
					,	@WORKAREA
					,	@YN_MOVETARKET

					,	@CD_DEPT
					,	@CD_DEPT

					,	@YN_EDU
					,	@LIFE_SUSPEND_YN
					,	@FIRE_SUSPEND_YN

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					, CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10
			    from OG_DEPT_MST where CD_DEPT = @CD_DEPT

	     -- 인사 조직변경이력에 등록...		 
		  insert into HU_PERSON_HIS( NO_EMP,DT_FROM,DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
									 CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,
									 NO_REGIST,DT_REGIST,NO_MODIFY,DT_MODIFY )
		  select @NO_EMP,CONVERT(NVARCHAR(6), getDate(), 112),'999912',convert(varchar(8),getdate(),112),'00','사원등록', --DT_TO,DT_CHANGE,CHANGEGBN,REMARK,
				CD_DEPT00,CD_DEPT01,CD_DEPT02,CD_DEPT03,CD_DEPT04,CD_DEPT05,CD_DEPT06,CD_DEPT07,CD_DEPT08,CD_DEPT09,CD_DEPT10,
				@NO_REGIST,getdate(),--@DT_REGIST,
				@NO_REGIST, --@NO_MODIFY,
				getdate() --@DT_MODIFY
		   from OG_DEPT_MST where CD_DEPT = @CD_DEPT




		/*
		--인사기본상세 정보
		INSERT INTO HU_PERSOND
					(	NO_EMP
					,	NM_DOMADDR        
					,	NO_TP1            
					,	NO_TP2            
					,	NO_TP3            
					,	NO_HP1            
					,	NO_HP2            
					,	NO_HP3            
					,	NO_EP1            
					,	NO_EP2            
					,	NO_EP3 
					,	DT_BIRTHDAY 
					,	YN_POSINEGA
					,	NM_HOBBY          
					,	NM_SPECIAL       
					,	YN_MARRIAGE       
					,	DT_MARRIAGE        
					,	NO_MFAM           
					,	NO_FFAM           
					,	NO_FAMNUM            
					,	CD_HOUSE          
					,	CD_RELIGION       
					,	NO_HIGHT          
					,	NO_WEIGHT         
					,	NO_LEYE           
					,	NO_REYE           
					,	YN_COLBLINDNESS   
					,	CD_BTYPE          
					,	CD_MILGBN         
					,	CD_MILGBN2        
					,	CD_MILRETIREGBN   
					,	CD_MILPOS         
					,	CD_MILRETIRE               
					,	CD_VETERGBN       
					,	CD_VETERKIND      
					,	NO_VETERANCE      
					,	NM_REFVETER       
					,	CD_EMPOYEEPOS     
					,	NM_RECOMMENDATION 
					,	NM_RECRELATION    
					,	CD_HANDICAP       
					,	CD_HANDICAPGRD    
					,	NM_HANDICAP
					,	FOURINS_YN
					
					,	YN_LIFECERTIFY
					,	YN_FIRECERTIFY
					,	YN_SPECIAL

					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIFY
					,	DT_MODIFY
					)
			VALUES	(	@NO_EMP
					,	@NM_DOMADDR        
					,	@NO_TP1            
					,	@NO_TP2            
					,	@NO_TP3            
					,	@NO_HP1            
					,	@NO_HP2            
					,	@NO_HP3            
					,	@NO_EP1            
					,	@NO_EP2            
					,	@NO_EP3 
					,	@DT_BIRTHDAY 
					,	@YN_POSINEGA
					,	@NM_HOBBY          
					,	@NM_SPECIAL       
					,	@YN_MARRIAGE       
					,	@DT_MARRIAGE        
					,	@NO_MFAM           
					,	@NO_FFAM           
					,	@NO_FAMNUM            
					,	@CD_HOUSE          
					,	@CD_RELIGION       
					,	@NO_HIGHT          
					,	@NO_WEIGHT         
					,	@NO_LEYE           
					,	@NO_REYE           
					,	@YN_COLBLINDNESS   
					,	@CD_BTYPE          
					,	@CD_MILGBN         
					,	@CD_MILGBN2        
					,	@CD_MILRETIREGBN   
					,	@CD_MILPOS         
					,	@CD_MILRETIRE      
					,	@CD_VETERGBN       
					,	@CD_VETERKIND      
					,	@NO_VETERANCE      
					,	@NM_REFVETER       
					,	@CD_EMPOYEEPOS     
					,	@NM_RECOMMENDATION 
					,	@NM_RECRELATION    
					,	@CD_HANDICAP       
					,	@CD_HANDICAPGRD    
					,	@NM_HANDICAP
					,	@FOURINS_YN
					
					,	@YN_LIFECERTIFY
					,	@YN_FIRECERTIFY
					,	@YN_SPECIAL

					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
		;
		*/
		
		-- 로그인 정보
		INSERT INTO	SY_SYSUSER
					(	ID_USER
					,	NO_EMP
					,	NO_PASSWORD
					,	NO_BFPASSWORD
					,	DT_PASSWORD
					,	NO_PASSPERIOD
					,	CD_AUTHORITY
					,	YN_ADMIN
					,	YN_USE
					,	NO_REGIST
					,	DT_REGIST
					,	NO_MODIST
					,	DT_MODIFY
					)
			VALUES	(	@NO_EMP
					,	@NO_EMP
					,	'' --'encrypted:tghs2JDxyC5fGFPumYOYdA=='	--'encrypted:hPVkezLaRFzfQGqBfOe7Gg=='
					,	'' --'encrypted:tghs2JDxyC5fGFPumYOYdA=='	--'encrypted:hPVkezLaRFzfQGqBfOe7Gg=='
					,	CONVERT(NVARCHAR(8), getDate(), 112)
					,	'90'
					,	@CD_AUTHORITY
					,	'F'
					,	@YN_USE
					,	@NO_REGIST
					,	getDate()
					,	@NO_REGIST
					,	getDate()
					)
		;


		/*

		--보수교육이력(생보)
		IF ISDATE(@DT_REGIST_KLIA) = 1
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	HU_BOSU_EDUCATION
							WHERE	NO_EMP = @NO_EMP
							AND		GB_ISR = 'ED0101'
							AND		DT_EDU_S = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA), 112), 1, 8 )
							AND		DT_EDU_E = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @DT_REGIST_KLIA), 112), 1, 8 )
							)
			BEGIN
				INSERT INTO HU_BOSU_EDUCATION
							(	NO_EMP
							,	GB_ISR
							,	DT_EDU_S
							,	DT_EDU_E
							,	YN_EDU    

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@NO_EMP
							,	'ED0101'
					
							,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA), 112), 1, 8 )
							,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @DT_REGIST_KLIA), 112), 1, 8 )
							,	'F'         

							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
				;
			END
		END

		--보수교육이력(손보)
		IF ISDATE(@DT_REGIST_KNIA) = 1
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	HU_BOSU_EDUCATION
							WHERE	NO_EMP = @NO_EMP
							AND		GB_ISR = 'ED0102'
							AND		DT_EDU_S = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA), 112), 1, 8 )
							AND		DT_EDU_E = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @DT_REGIST_KNIA), 112), 1, 8 )
							)
			BEGIN
				INSERT INTO HU_BOSU_EDUCATION
							(	NO_EMP
							,	GB_ISR
							,	DT_EDU_S
							,	DT_EDU_E
							,	YN_EDU    

							,	NO_REGIST
							,	DT_REGIST
							,	NO_MODIFY
							,	DT_MODIFY
							)
					VALUES	(	@NO_EMP
							,	'ED0102'
					
							,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA), 112), 1, 8 )
							,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @DT_REGIST_KNIA), 112), 1, 8 )
							,	'F'         

							,	@NO_REGIST
							,	GETDATE()
							,	@NO_REGIST
							,	GETDATE()
							)
				;
			END
		END

		--사원변경 이력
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
		VALUES	(	@NO_RES1 + @NO_RES2
				,	'A'					--입사
				,	@NO_EMP
				,	@NM_KORNAME
				,	@CD_COMPANY
				,	@CD_DEPT
				,	@BR_TEAMCODE
				,	@CD_JOBRES
				,	@CD_AUTHORITY
				,	@DT_COENT			--입사일
				,	@NO_EMP
				,	@NM_KORNAME
				,	@CD_COMPANY
				,	@CD_DEPT
				,	@BR_TEAMCODE
				,	@CD_JOBRES
				,	@CD_AUTHORITY
				,	''
				
				,	@NO_REGIST
				,	GETDATE()
				,	@NO_REGIST
				,	GETDATE()
				)
		;
		
		--신규사원 지급규정 A 초기화
		EXEC UP_BranchBaseDataCreate_Batch06 @NO_EMP,@NO_REGIST
		;
		
		--자동차
		--2014.11.25 이일 주석처리
		--EXEC USP_HU_KCARDB_IMSI_KCAR_MEBR_Save01 @MOD, @NO_EMP, @NM_KORNAME, @NO_RES1, @NO_RES2, @DT_COENT, @CD_DEPT, @CD_JOBRES, @NM_CURRADDR1, @NM_CURRADDR2, @NO_CURRZIP, @NO_HP1, @NO_HP2, @NO_HP3, @NO_REGIST
		;

		*/
	END

	ELSE IF @MOD = 'U'
	BEGIN
		--퇴직 시 협회말소 및 FP코드 체크
		IF @YN_RETIRE = 'T' AND @OLD_YN_RETIRE = 'F'
		BEGIN
			IF EXISTS	(
						SELECT	1
						FROM	HU_PERSOND1
						WHERE	NO_EMP = @NO_EMP
						AND		(
								(ISNULL(DT_REGIST_KLIA, '') <> '' AND ISNULL(DT_CANCEL_KLIA, '') = '')
							OR	(ISNULL(DT_REGIST_KNIA, '') <> '' AND ISNULL(DT_CANCEL_KNIA, '') = '')
								)
						)
			BEGIN
				SET @MSG = '[' + @NM_KORNAME +  '] 은 퇴직전 협회말소 처리를 하셔야 합니다.';

				RAISERROR(@MSG,16,-1)             
				RETURN
			END
			
			IF EXISTS	(
						SELECT	1
						FROM	IS_JOINCODE
						WHERE	NO_EMP = @NO_EMP
						AND		ISNULL(EXPIREDT, '') = ''
						)
			BEGIN
				SET @MSG = '[' + @NM_KORNAME +  '] 은 퇴직전 원수사 FP코드를 해촉 처리를 하셔야 합니다.';

				RAISERROR(@MSG,16,-1)             
				RETURN
			END
		END
		
		--업데이트
		UPDATE	HU_PERSON_MST
		SET		ENCRYPT_RES		= EncryptByKey(Key_GUID('SSN_Key'), @NO_RES1 + @NO_RES2)
		,		CD_COMPANY		= @CD_COMPANY

		,		NM_KORNAME		= @NM_KORNAME
		,		NM_CHINAME		= @NM_CHINAME
		,		NM_ENGNAME		= @NM_ENGNAME

		,		IM_PHOTO		= @IM_PHOTO
		,		CD_PRECOMPANY	= @CD_PRECOMPANY
		,		NM_EMAIL		= @NM_EMAIL
		,		CD_SEX			= (CASE	WHEN SUBSTRING(@NO_RES2,1,1) IN ('1','3','5','7') 
									THEN '1' 
									WHEN SUBSTRING(@NO_RES2,1,1) IN ('2','4','6','8') 
									THEN '2' 
									ELSE '1' 
									END)

		,		NM_RESADDR1		= @NM_RESADDR1
		,		NM_RESADDR2		= @NM_RESADDR2
		,		NO_RESZIP		= @NO_RESZIP
		,		NM_CURRADDR1	= @NM_CURRADDR1
		,		NM_CURRADDR2	= @NM_CURRADDR2
		,		NO_CURRZIP		= @NO_CURRZIP

		,		YN_FOREIGN		= @YN_FOREIGN
		,		CD_NATION		= @CD_NATION

		,		CD_DEPT			= @CD_DEPT				--부서
		,		CD_TEAM			= @CD_TEAM				--팀
		,		BR_TEAMCODE		= @BR_TEAMCODE			--지점별 팀코드
		
		,		CD_JOBPOS		= @CD_JOBPOS			--직위
		,		CD_JOBRES		= @CD_JOBRES			--직책
		,		CD_JOBROLE		= @CD_JOBROLE			--직무
		,		CD_JOBGROUP		= @CD_JOBGROUP			--직군

		,		ACCOUNTNUM		= @ACCOUNTNUM			--계좌번호
		,		BANKNM			= @BANKNM				--은행
		,		DEPOSITOR		= @DEPOSITOR			--예금주

		,		CD_EMPLOYEE		= @CD_EMPLOYEE			--입사구분
		,		DT_COENT		= @DT_COENT				--입사일
		,		YN_RETIRE		= @YN_RETIRE			--퇴직여부
		,		DT_RETIRE		= @DT_RETIRE			--퇴직일
		,		DT_SCONTRACT	= @DT_SCONTRACT			--계약기간시작
		,		DT_ECONTRACT	= @DT_ECONTRACT			--계약기간종료

		,		ACCTARGETYN		= @ACCTARGETYN			--정산대상
		,		WORKAREA		= @WORKAREA				--근무지
		,		YN_MOVETARKET	= @YN_MOVETARKET		--조직이동대상

		,		FA_DEPTCD		= @CD_DEPT				--부서

		,		YN_EDU			= @YN_EDU			--교육이수여부
		,		LIFE_SUSPEND_YN = @LIFE_SUSPEND_YN	--생보모집정지대상
		,		FIRE_SUSPEND_YN = @FIRE_SUSPEND_YN	--손보모집정지대상

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()

		WHERE	NO_EMP = @NO_EMP
		;

/*
		--인사기본상세 정보
		IF NOT EXISTS	(	SELECT	NO_EMP
							FROM	HU_PERSOND
							WHERE	NO_EMP = @NO_EMP
						)
			INSERT INTO HU_PERSOND
						(	NO_EMP
						,	NM_DOMADDR        
						,	NO_TP1            
						,	NO_TP2            
						,	NO_TP3            
						,	NO_HP1            
						,	NO_HP2            
						,	NO_HP3            
						,	NO_EP1            
						,	NO_EP2            
						,	NO_EP3 
						,	DT_BIRTHDAY 
						,	YN_POSINEGA
						,	NM_HOBBY          
						,	NM_SPECIAL       
						,	YN_MARRIAGE       
						,	DT_MARRIAGE        
						,	NO_MFAM           
						,	NO_FFAM           
						,	NO_FAMNUM            
						,	CD_HOUSE          
						,	CD_RELIGION       
						,	NO_HIGHT          
						,	NO_WEIGHT         
						,	NO_LEYE           
						,	NO_REYE           
						,	YN_COLBLINDNESS   
						,	CD_BTYPE          
						,	CD_MILGBN         
						,	CD_MILGBN2        
						,	CD_MILRETIREGBN   
						,	CD_MILPOS         
						,	CD_MILRETIRE               
						,	CD_VETERGBN       
						,	CD_VETERKIND      
						,	NO_VETERANCE      
						,	NM_REFVETER       
						,	CD_EMPOYEEPOS     
						,	NM_RECOMMENDATION 
						,	NM_RECRELATION    
						,	CD_HANDICAP       
						,	CD_HANDICAPGRD    
						,	NM_HANDICAP
						,	FOURINS_YN
						
						,	YN_LIFECERTIFY
						,	YN_FIRECERTIFY
						,	YN_SPECIAL

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES	(	@NO_EMP
						,	@NM_DOMADDR        
						,	@NO_TP1            
						,	@NO_TP2            
						,	@NO_TP3            
						,	@NO_HP1            
						,	@NO_HP2            
						,	@NO_HP3            
						,	@NO_EP1            
						,	@NO_EP2            
						,	@NO_EP3 
						,	@DT_BIRTHDAY 
						,	@YN_POSINEGA
						,	@NM_HOBBY          
						,	@NM_SPECIAL       
						,	@YN_MARRIAGE       
						,	@DT_MARRIAGE        
						,	@NO_MFAM           
						,	@NO_FFAM           
						,	@NO_FAMNUM            
						,	@CD_HOUSE          
						,	@CD_RELIGION       
						,	@NO_HIGHT          
						,	@NO_WEIGHT         
						,	@NO_LEYE           
						,	@NO_REYE           
						,	@YN_COLBLINDNESS   
						,	@CD_BTYPE          
						,	@CD_MILGBN         
						,	@CD_MILGBN2        
						,	@CD_MILRETIREGBN   
						,	@CD_MILPOS         
						,	@CD_MILRETIRE      
						,	@CD_VETERGBN       
						,	@CD_VETERKIND      
						,	@NO_VETERANCE      
						,	@NM_REFVETER       
						,	@CD_EMPOYEEPOS     
						,	@NM_RECOMMENDATION 
						,	@NM_RECRELATION    
						,	@CD_HANDICAP       
						,	@CD_HANDICAPGRD    
						,	@NM_HANDICAP
						,	@FOURINS_YN
						
						,	@YN_LIFECERTIFY
						,	@YN_FIRECERTIFY
						,	@YN_SPECIAL

						,	@NO_REGIST
						,	GETDATE()
						,	@NO_REGIST
						,	GETDATE()
						)
			;
		ELSE
			UPDATE	HU_PERSOND
			SET		DT_BIRTHDAY			= @DT_BIRTHDAY
			,		YN_POSINEGA			= @YN_POSINEGA
			,		NM_DOMADDR			= @NM_DOMADDR
			,		NO_TP1				= @NO_TP1
			,		NO_TP2				= @NO_TP2
			,		NO_TP3				= @NO_TP3
			,		NO_HP1				= @NO_HP1
			,		NO_HP2				= @NO_HP2
			,		NO_HP3				= @NO_HP3
			,		NO_EP1				= @NO_EP1
			,		NO_EP2				= @NO_EP2
			,		NO_EP3				= @NO_EP3
			,		NO_MFAM				= @NO_MFAM
			,		NO_FFAM				= @NO_FFAM
			,		NO_FAMNUM			= @NO_FAMNUM
			,		YN_MARRIAGE			= @YN_MARRIAGE
			,		DT_MARRIAGE			= @DT_MARRIAGE
			,		NM_HOBBY			= @NM_HOBBY
			,		NM_SPECIAL			= @NM_SPECIAL
			,		CD_HOUSE			= @CD_HOUSE
			,		CD_RELIGION			= @CD_RELIGION
			,		NO_HIGHT			= @NO_HIGHT
			,		NO_WEIGHT			= @NO_WEIGHT
			,		NO_LEYE				= @NO_LEYE
			,		NO_REYE				= @NO_REYE
			,		YN_COLBLINDNESS		= @YN_COLBLINDNESS
			,		CD_BTYPE			= @CD_BTYPE
			,		CD_MILGBN			= @CD_MILGBN
			,		CD_MILGBN2			= @CD_MILGBN2
			,		CD_MILRETIREGBN		= @CD_MILRETIREGBN
			,		CD_MILPOS			= @CD_MILPOS
			,		CD_MILRETIRE		= @CD_MILRETIRE
			,		CD_VETERGBN			= @CD_VETERGBN
			,		CD_VETERKIND		= @CD_VETERKIND
			,		NO_VETERANCE		= @NO_VETERANCE
			,		NM_REFVETER			= @NM_REFVETER
			,		CD_EMPOYEEPOS		= @CD_EMPOYEEPOS
			,		NM_RECOMMENDATION	= @NM_RECOMMENDATION
			,		NM_RECRELATION		= @NM_RECRELATION
			,		CD_HANDICAP			= @CD_HANDICAP
			,		CD_HANDICAPGRD		= @CD_HANDICAPGRD
			,		NM_HANDICAP			= @NM_HANDICAP
			,		FOURINS_YN			= @FOURINS_YN

			,		YN_LIFECERTIFY		= @YN_LIFECERTIFY
			,		YN_FIRECERTIFY		= @YN_FIRECERTIFY
			,		YN_SPECIAL			= @YN_SPECIAL

			,		NO_MODIFY			= @NO_REGIST
			,		DT_MODIFY			= GETDATE()

			WHERE  NO_EMP            = @NO_EMP

		;

*/
		/*
		--보수교육이력(생보)
		IF ISDATE(@DT_REGIST_KLIA_EDU_S) = 1 AND ISDATE(@DT_REGIST_KLIA_EDU_E) = 1
		BEGIN
			UPDATE	HU_BOSU_EDUCATION
			SET		YN_EDU		= @YN_KLIA_EDU

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()

			WHERE	NO_EMP = @NO_EMP
			AND		GB_ISR = 'ED0101'
			AND		DT_EDU_S = @DT_REGIST_KLIA_EDU_S
			AND		DT_EDU_E = @DT_REGIST_KLIA_EDU_E
			;

			IF @YN_KLIA_EDU_OLD = 'F' AND @YN_KLIA_EDU = 'T'
			BEGIN
				--신규 보수교육 기간 등록
				--2년씩 증가
				IF ISDATE(@DT_REGIST_KLIA_EDU_S) = 1 AND ISDATE(@DT_REGIST_KLIA_EDU_E) = 1
				BEGIN
					IF NOT EXISTS	(
									SELECT	1
									FROM	HU_BOSU_EDUCATION
									WHERE	NO_EMP = @NO_EMP
									AND		GB_ISR = 'ED0101'
									AND		DT_EDU_S = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA_EDU_S), 112), 1, 8 )
									AND		DT_EDU_E = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA_EDU_E), 112), 1, 8 )
									)
					BEGIN
						INSERT INTO HU_BOSU_EDUCATION
									(	NO_EMP
									,	GB_ISR
									,	DT_EDU_S
									,	DT_EDU_E
									,	YN_EDU    

									,	NO_REGIST
									,	DT_REGIST
									,	NO_MODIFY
									,	DT_MODIFY
									)
							VALUES	(	@NO_EMP
									,	'ED0101'
					
									,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA_EDU_S), 112), 1, 8 )
									,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KLIA_EDU_E), 112), 1, 8 )
									,	'F'         

									,	@NO_REGIST
									,	GETDATE()
									,	@NO_REGIST
									,	GETDATE()
									)
						;
					END
				END
			END
		END
		--보수교육이력(손보)
		IF ISDATE(@DT_REGIST_KNIA_EDU_S) = 1 AND ISDATE(@DT_REGIST_KNIA_EDU_E) = 1
		BEGIN
			UPDATE	HU_BOSU_EDUCATION
			SET		YN_EDU		= @YN_KNIA_EDU

			,		NO_MODIFY	= @NO_REGIST
			,		DT_MODIFY	= GETDATE()

			WHERE	NO_EMP = @NO_EMP
			AND		GB_ISR = 'ED0102'
			AND		DT_EDU_S = @DT_REGIST_KNIA_EDU_S
			AND		DT_EDU_E = @DT_REGIST_KNIA_EDU_E
			;

			IF @YN_KNIA_EDU_OLD = 'F' AND @YN_KNIA_EDU = 'T'
			BEGIN
				--신규 보수교육 기간 등록
				--2년씩 증가
				IF ISDATE(@DT_REGIST_KNIA_EDU_S) = 1 AND ISDATE(@DT_REGIST_KNIA_EDU_E) = 1
				BEGIN
					IF NOT EXISTS	(
									SELECT	1
									FROM	HU_BOSU_EDUCATION
									WHERE	NO_EMP = @NO_EMP
									AND		GB_ISR = 'ED0102'
									AND		DT_EDU_S = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA_EDU_S), 112), 1, 8 )
									AND		DT_EDU_E = SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA_EDU_E), 112), 1, 8 )
									)
					BEGIN
						INSERT INTO HU_BOSU_EDUCATION
									(	NO_EMP
									,	GB_ISR
									,	DT_EDU_S
									,	DT_EDU_E
									,	YN_EDU    

									,	NO_REGIST
									,	DT_REGIST
									,	NO_MODIFY
									,	DT_MODIFY
									)
							VALUES	(	@NO_EMP
									,	'ED0102'
					
									,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA_EDU_S), 112), 1, 8 )
									,	SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @DT_REGIST_KNIA_EDU_E), 112), 1, 8 )
									,	'F'         

									,	@NO_REGIST
									,	GETDATE()
									,	@NO_REGIST
									,	GETDATE()
									)
						;
					END
				END
			END
		END
		*/
		IF NOT EXISTS	(
						SELECT	1
						FROM	SY_SYSUSER
						WHERE	NO_EMP = @NO_EMP
						)
		BEGIN
			-- 로그인 정보
			INSERT INTO	SY_SYSUSER
						(	ID_USER
						,	NO_EMP
						,	NO_PASSWORD
						,	NO_BFPASSWORD
						,	DT_PASSWORD
						,	NO_PASSPERIOD
						,	CD_AUTHORITY
						,	YN_ADMIN
						,	YN_USE
						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIST
						,	DT_MODIFY
						)
				VALUES	(	@NO_EMP
						,	@NO_EMP
						,	''   --'encrypted:tghs2JDxyC5fGFPumYOYdA=='	--'encrypted:hPVkezLaRFzfQGqBfOe7Gg=='
						,	''   --'encrypted:tghs2JDxyC5fGFPumYOYdA=='	--'encrypted:hPVkezLaRFzfQGqBfOe7Gg=='
						,	CONVERT(NVARCHAR(8), getDate(), 112)
						,	'90'
						,	@CD_AUTHORITY
						,	'F'
						,	@YN_USE
						,	@NO_REGIST
						,	getDate()
						,	@NO_REGIST
						,	getDate()
						)
			;
		END
		ELSE
		BEGIN
			-- 사용자관리(SY_SYSUSER)에 사용유무 업데이트
			UPDATE	SY_SYSUSER
			SET		YN_USE			= @YN_USE

			,		NO_MODIST		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	ID_USER = @NO_EMP
			;
		END

		-- 상세정보2 업뎃
		UPDATE	HU_PERSOND1
		SET		DT_REQUEST_IN = @DT_REQUEST_IN
		,		DT_REQUEST_OUT = @DT_REQUEST_OUT
		,		DT_REGIST_KLIA = @DT_REGIST_KLIA
		,		DT_CANCEL_KLIA = @DT_CANCEL_KLIA
		,		DT_REGIST_KNIA = @DT_REGIST_KNIA
		,		DT_CANCEL_KNIA = @DT_CANCEL_KNIA
		,		NO_CI_QUALIFY = @NO_CI_QUALIFY
		,		DT_CI_QUALIFY = @DT_CI_QUALIFY
		,		NM_ETC_QUALIFY = @NM_ETC_QUALIFY
		,		DT_ETC_QUALIFY = @DT_ETC_QUALIFY
		,		DT_CERTJOIN = @DT_CERTJOIN
		,		DT_CERTEXPIRE = @DT_CERTEXPIRE
		,		DT_APPOINTED = @DT_APPOINTED

		,		NO_MODIFY	= @NO_REGIST
		,		DT_MODIFY	= GETDATE()
		WHERE	NO_EMP		= @NO_EMP
		AND		SEQNO		= @SEQNO
		;



		/****************************************************************************************/
		--사원변경 이력(재입사인 경우)

		/*
		IF @OLD_YN_RETIRE = 'T' AND @YN_RETIRE = 'F'
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'B'					--재입사
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	@DT_COENT			--재입사일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(퇴사인 경우)
		IF @OLD_YN_RETIRE = 'F' AND @YN_RETIRE = 'T'
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'C'					--퇴사
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	@DT_RETIRE			--퇴사일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(팀이동인 경우)
		IF @OLD_CD_TEAM <> @BR_TEAMCODE
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'D'					--팀이동
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	CONVERT(NVARCHAR(8), GETDATE(), 112)	--팀이동일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(점포이동인 경우)
		IF @OLD_CD_BRANCH <> @CD_DEPT
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'E'					--점포소속이동
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	CONVERT(NVARCHAR(8), GETDATE(), 112)	--이동일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(권한 변경인 경우)
		IF @OLD_CD_AUTHORITY <> @CD_AUTHORITY
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'F'					--권한변경
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	CONVERT(NVARCHAR(8), GETDATE(), 112)	--변경일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(직책 변경인 경우)
		IF @OLD_CD_JOBRES <> @CD_JOBRES
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'G'					--직책변경
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	CONVERT(NVARCHAR(8), GETDATE(), 112)	--변경일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END
		--사원변경 이력(정산지사 변경인 경우)
		IF @OLD_CD_COMPANY <> @CD_COMPANY
		BEGIN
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
			VALUES	(	@NO_RES1 + @NO_RES2
					,	'H'					--정산지사변경
					,	@NO_EMP
					,	@NM_KORNAME
					,	@OLD_CD_COMPANY
					,	@OLD_CD_BRANCH
					,	@OLD_CD_TEAM
					,	@OLD_CD_JOBRES
					,	@OLD_CD_AUTHORITY
					,	CONVERT(NVARCHAR(8), GETDATE(), 112)	--변경일
					,	@NO_EMP
					,	@NM_KORNAME
					,	@CD_COMPANY
					,	@CD_DEPT
					,	@BR_TEAMCODE
					,	@CD_JOBRES
					,	@CD_AUTHORITY
					,	''
					
					,	@NO_REGIST
					,	GETDATE()
					,	@NO_REGIST
					,	GETDATE()
					)
			;
		END

		----자동차
		--2014.11.25 이일 주석처리
		--IF @YN_RETIRE = 'T'
		--BEGIN
		--	UPDATE	KCARDB.KCAR.DBO.KCAR_MEBR
		--	SET		STATUS		= '2'
		--	,		OUT_DATE	= @DT_RETIRE
		--	WHERE	TAMS_CODE = @NO_EMP
		--	;
		--END

	END
	/****************************************************************************************/

	-- 손보/생보 보수교육 이수 여부 업데이트 ( 적용테이블 : HU_PERSOND1 )
	UPDATE	HU_PERSOND1
	SET		YN_KLIA_EDU = 	@YN_KLIA_EDU
	,		YN_KNIA_EDU = 	@YN_KNIA_EDU

	,		NO_MODIFY		= @NO_REGIST
	,		DT_MODIFY		= GETDATE()
	WHERE	1=1
	AND		NO_EMP	= @NO_EMP
	AND		SEQNO	= ( SELECT MAX(SEQNO) FROM HU_PERSOND1 WHERE NO_EMP	= @NO_EMP )
	;

	*/
	--사용자 권한그룹 업데이트
	UPDATE	SY_SYSUSER
	SET		CD_AUTHORITY	= @CD_AUTHORITY

	,		NO_MODIST		= @NO_REGIST
	,		DT_MODIFY		= GETDATE()
	WHERE	NO_EMP = @NO_EMP
	;

   END

	--시점별 인사정보 변경
	SET @DT_REORG = CONVERT(NVARCHAR(6), GETDATE(), 112)
	-- EXEC USP_OG_DEPTCLASSEMP_CREATE_BATCH01 @DT_REORG, @NO_REGIST;


	--생성된 사번 또는 변경된 사번 리턴
	--  SELECT @NO_EMP AS NO_EMP, @NM_KORNAME AS NM_KORNAME;

	--점포정보 대표 연락처 업데이트
	/*
	BEGIN
		SELECT	@CHEIF_HP = ISNULL(REPLACE(NO_HP, '-', ''), '')
		FROM	IS_ACCCOMPANY
		WHERE	CD_DEPT = @CD_DEPT
		;
		
		IF ISNULL(@CHEIF_HP, '') <> '' AND REPLACE(@NO_HP1+@NO_HP2+@NO_HP3,'-','') <> ISNULL(@CHEIF_HP, '') AND @CD_JOBRES IN ('C00','E00')
		BEGIN
			UPDATE	IS_ACCCOMPANY
			SET		NO_HP = @NO_HP1+'-'+@NO_HP2+'-'+@NO_HP3

			,		NO_MODIFY		= @NO_REGIST
			,		DT_MODIFY		= GETDATE()
			WHERE	CD_DEPT = @CD_DEPT
			;
		END
	END
	*/		
	
END

