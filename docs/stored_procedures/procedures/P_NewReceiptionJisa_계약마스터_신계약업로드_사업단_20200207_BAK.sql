-- =============================================
-- Author:		김정기
-- Create date: 2020.01.10
-- Description:	계약등록_사업단 업로드
-- 변경사항:	
--	select top 10000 납입구분,납입기간,상품종류,납입방법,* From 계약마스터_GA
--	select distinct 상품종류 From 계약마스터_GA
--	select distinct 보종코드 From 계약마스터_GA
--	select distinct 보종상세 From 계약마스터_GA
--	select distinct 납입구분 From 계약마스터_GA

--select * From 계약마스터_GA where 증권번호 in (
--'20195831284'
--,'2019111539'
--,'6143421636'
--,'320192142292'
--,'6141553125'
--) 
-- =============================================
Create PROCEDURE [dbo].[P_NewReceiptionJisa_계약마스터_신계약업로드_사업단_20200207_BAK](
	@구분					VARCHAR(10)		= 'I'	--	''
	, @사업단				VARCHAR(10)		= ''	--	,N'0000000001'
	, @작업일자				VARCHAR(8)		= ''	--	,N'20200207'
	, @제휴사				VARCHAR(10)		= ''	--	,N'ISR201'
	, @증권번호				VARCHAR(50)		= ''	--	,N'999999999991'
	, @모집사원코드			VARCHAR(15)		= ''	--	,N'M215709'
	, @수금사원코드			VARCHAR(10)		= ''	--	,N'M215709'
	, @계약자				VARCHAR(50)		= ''	--	,N'이경섭'
	, @계약자_생년월일		VARCHAR(8)		= ''	--	,NULL
	, @계약자_휴대폰		VARCHAR(15)		= ''	--	,N'01011111111'
	, @피보험자				VARCHAR(50)		= ''	--	,N'이경섭'
	, @피보험자_생년월일	VARCHAR(8)		= ''	--	,NULL
	, @피보험자_휴대폰		VARCHAR(15)		= ''	--	,N'01011111111'
	, @상품명				VARCHAR(250)	= ''	--	,N'(무)KB The드림운전자상해보험(19.10)2종(22818)'
	, @계약일자				VARCHAR(10)		= ''	--	,N'20191115'
	, @보험시작일자			VARCHAR(10)		= ''	--	,N'20191115'
	, @보험종료일자			VARCHAR(10)		= ''	--	,N'20191115'
	, @납입보험료			NUMERIC(18, 0)	= 0		--	,100000
	, @환산보험료			NUMERIC(18, 0)	= 0		--	,0
	, @수금방법				VARCHAR(20)		= ''	--	,N'01'
	, @납입방법				VARCHAR(20)		= ''	--	,N'월납'
	, @납입기간_년납		NUMERIC(18, 0)	= 0		--	,N'1'
	, @납입기간_세납		NUMERIC(18, 0)	= 0		--	,NULL
	, @계약상태				VARCHAR(10)		= ''	--	,N'C01'
	, @등록사원코드			VARCHAR(10)		= ''	--	,N'admin'
	, @보종코드				VARCHAR(10)		= ''	--	,NULL
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@납입기간		varchar(10) = ''
		,@납입구분		varchar(10) = ''
		,@최종납입월도	varchar(8)	= ''
		,@최종납입일자	varchar(10)	= ''
		,@납입회차		int = 0

	IF ISNULL(@납입기간_년납,0) = 0 AND ISNULL(@납입기간_세납,0) = 0
	BEGIN
		RAISERROR('납입기간은 년납 또는 세납 둘중 하나만 입력바랍니다.',16, 1, '', '', '')
		RETURN;
	END

	IF ISNULL(@납입기간_년납,0) > 0 AND ISNULL(@납입기간_세납,0) = 0
	BEGIN
		SET @납입기간 = @납입기간_년납 
		SET @납입구분 = '년납'
	END

	IF ISNULL(@납입기간_년납,0) = 0 AND ISNULL(@납입기간_세납,0) > 0
	BEGIN
		SET @납입기간 = @납입기간_세납 
		SET @납입구분 = '세납'
	END

	SET @제휴사		= REPLACE(@제휴사, ' ', '')
	SET @제휴사		= REPLACE(@제휴사, '-', '')
	SET @제휴사		= REPLACE(@제휴사, '/', '')
	SET @제휴사		= REPLACE(@제휴사, '.', '')

	SET @증권번호		= REPLACE(@증권번호, ' ', '')
	SET @증권번호		= REPLACE(@증권번호, '-', '')
	SET @증권번호		= REPLACE(@증권번호, '/', '')
	SET @증권번호		= REPLACE(@증권번호, '.', '')

	SET @계약자_생년월일		= REPLACE(@계약자_생년월일, ' ', '')
	SET @계약자_생년월일		= REPLACE(@계약자_생년월일, '-', '')
	SET @계약자_생년월일		= REPLACE(@계약자_생년월일, '/', '')
	SET @계약자_생년월일		= REPLACE(@계약자_생년월일, '.', '')

	SET @계약자_휴대폰		= REPLACE(@계약자_휴대폰, ' ', '')
	SET @계약자_휴대폰		= REPLACE(@계약자_휴대폰, '-', '')
	SET @계약자_휴대폰		= REPLACE(@계약자_휴대폰, '/', '')
	SET @계약자_휴대폰		= REPLACE(@계약자_휴대폰, '.', '')

	SET @피보험자_생년월일		= REPLACE(@피보험자_생년월일, ' ', '')
	SET @피보험자_생년월일		= REPLACE(@피보험자_생년월일, '-', '')
	SET @피보험자_생년월일		= REPLACE(@피보험자_생년월일, '/', '')
	SET @피보험자_생년월일		= REPLACE(@피보험자_생년월일, '.', '')

	SET @피보험자_휴대폰		= REPLACE(@피보험자_휴대폰, ' ', '')
	SET @피보험자_휴대폰		= REPLACE(@피보험자_휴대폰, '-', '')
	SET @피보험자_휴대폰		= REPLACE(@피보험자_휴대폰, '/', '')
	SET @피보험자_휴대폰		= REPLACE(@피보험자_휴대폰, '.', '')

	SET @계약일자		= REPLACE(@계약일자, ' ', '')
	SET @계약일자		= REPLACE(@계약일자, '-', '')
	SET @계약일자		= REPLACE(@계약일자, '/', '')
	SET @계약일자		= REPLACE(@계약일자, '.', '')
	SET @계약일자		= LEFT(@계약일자, 8)

	SET @보험시작일자		= REPLACE(@보험시작일자, ' ', '')
	SET @보험시작일자		= REPLACE(@보험시작일자, '-', '')
	SET @보험시작일자		= REPLACE(@보험시작일자, '/', '')
	SET @보험시작일자		= REPLACE(@보험시작일자, '.', '')
	SET @보험시작일자		= LEFT(@보험시작일자, 8)

	SET @보험종료일자		= REPLACE(@보험종료일자, ' ', '')
	SET @보험종료일자		= REPLACE(@보험종료일자, '-', '')
	SET @보험종료일자		= REPLACE(@보험종료일자, '/', '')
	SET @보험종료일자		= REPLACE(@보험종료일자, '.', '')
	SET @보험종료일자		= LEFT(@보험종료일자, 8)
		
	SET	@계약상태		= (CASE WHEN ISNULL(@계약상태, '') = '' THEN 'C01' ELSE @계약상태 END)-- 상태가 없으면, 기본 = 'C01'
	SET	@증권번호		= DBO.F_증번_복호화(@제휴사, @증권번호) -- KB손보는 원장에서 끝3자리가 암호화되어 오므로 복호화 처리 필요
	SET @작업일자		= CASE WHEN ISNULL(@작업일자,'') = '' THEN CONVERT(VARCHAR(8),GETDATE(),112) ELSE @작업일자 END

	SET @납입보험료		= ISNULL(@납입보험료, 0)
	SET @환산보험료		= ISNULL(@환산보험료, 0)
	SET @계약상태		= CASE WHEN ISNULL(@계약상태, '') = '' THEN 'C01' ELSE @계약상태 END 
	SET @계약자			= RTRIM(LTRIM(@계약자))
	SET @피보험자		= RTRIM(LTRIM(@피보험자))
	SET @상품명			= RTRIM(LTRIM(@상품명))
	SET	@납입회차		= 1
	SET	@최종납입월도	= LEFT(@계약일자,6)
	SET @최종납입일자	= @계약일자
	--DECLARE
	--	@모집사원코드	VARCHAR(10) = ''
	--	,@모집사원코드2 VARCHAR(10) = ''


	--SELECT @제휴사 = CD_CODE FROM SY_HRCODE (NOLOCK) WHERE CL_CODE = 'IS01' AND NM_CODE = @제휴사

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약마스터_GA AS A
		INNER JOIN
				계약마스터_GA_신계약업로드 AS B
		ON		A.제휴사 = B.제휴사
		AND		A.증권번호 = b.증권번호
		WHERE	B.제휴사	= @제휴사
		AND		B.증권번호	= @증권번호

		DELETE	A
		FROM	계약마스터_GA_신계약업로드 AS A
		WHERE	사업단		= @사업단
		AND		작업일자	= @작업일자
	END -- END OF IF @구분 = 'd'

	IF @구분 = 'i'
	BEGIN

	---- 보종코드 없는 경우 상품 및 코드 등록
	--insert into 상품보종마스터(보험사코드, 상품명, 보종코드, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	--select	a.보험사코드, a.상품명, '없음', @등록사원코드, getdate(), @등록사원코드, getdate()
	--from	계약_장기신계약업로드 as a (nolock)
	--		left outer join 상품보종마스터 as p2 (nolock)
	--		on a.보험사코드 = p2.보험사코드
	--		and REPLACE(REPLACE(RTRIM(LTRIM(p2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
	--where	p2.보종코드 is null
	--and		isnull(a.상품명,'') <> ''
	--and		a.계약일자		like @작업일자 + '%'
	--and		a.수정사원코드	= @등록사원코드
	--and		a.업로드구분	= '지사'
	--and		REPLACE(REPLACE(RTRIM(LTRIM(isnull(p2.상품명,''))), ' ', ''), ',', '') <> REPLACE(REPLACE(RTRIM(LTRIM(a.상품명)), ' ', ''), ',', '')
	--group by a.보험사코드, a.상품명

		IF ISNULL(@증권번호, '') <> ''
		BEGIN
			IF EXISTS (
						SELECT	1
						FROM	계약마스터_GA_신계약업로드
						WHERE	사업단		= @사업단
						AND		작업일자	= @작업일자
						AND		제휴사		= @제휴사
						AND		증권번호	= @증권번호
					)
			BEGIN
				UPDATE	A
				SET		  모집사원코드		= @모집사원코드
						, 수금사원코드		= @수금사원코드
						, 계약자			= @계약자
						, 계약자_생년월일	= @계약자_생년월일
						, 계약자_휴대폰		= @계약자_휴대폰
						, 피보험자			= @피보험자
						, 피보험자_생년월일 = @피보험자_생년월일
						, 피보험자_휴대폰	= @피보험자_휴대폰
						, 상품명			= @상품명
						, 계약일자			= @계약일자
						, 보험시작일자		= @보험시작일자
						, 보험종료일자		= @보험종료일자
						, 납입보험료		= @납입보험료
						, 환산보험료		= @환산보험료
						, 수금방법			= @수금방법
						, 납입방법			= @납입방법
						, 납입기간_년납		= @납입기간_년납
						, 납입기간_세납		= @납입기간_세납
						, 계약상태			= @계약상태
				FROM	계약마스터_GA_신계약업로드  AS A
				WHERE	사업단		= @사업단
				AND		작업일자	= @작업일자
				AND		제휴사		= @제휴사
				AND		증권번호	= @증권번호

				--UPDATE	A
				--SET		모집인사용인코드	= (CASE WHEN ISNULL(@FP코드, '') = '' THEN 모집인사용인코드 ELSE @FP코드 END)
				--
				--		,원보험료			= (CASE WHEN @접수상태 = '접수' THEN @보험료 ELSE A.원보험료 END)
				--		,실납입보험료		= (CASE WHEN @접수상태 = '접수' THEN @실보험료 ELSE A.실납입보험료 END)
				--		,월납환산P			= (CASE WHEN @접수상태 = '접수' THEN @월납환산P ELSE A.월납환산P END)
				--		,보험가입금액		= (CASE WHEN @접수상태 = '접수' THEN @보험가입금액 ELSE A.보험가입금액 END)
				--
				--		,계약일자			= (CASE WHEN ISNULL(@계약일자, '') = '' THEN 계약일자 ELSE @계약일자 END)
				--		,계약자명			= (CASE WHEN ISNULL(@계약자명, '') = '' THEN 계약자명 ELSE @계약자명 END)
				--		,주피보험자			= (CASE WHEN ISNULL(@주피보험자, '') = '' THEN 주피보험자 ELSE @주피보험자 END)
				--		,상품명				= (CASE WHEN ISNULL(@상품명, '') = '' THEN 상품명 ELSE @상품명 END)
				--		,납입방법			= (CASE WHEN ISNULL(@납입방법, '') = '' THEN 납입방법 ELSE @납입방법 END)
				--
				--		,계약자주민번호		= (CASE WHEN ISNULL(@계약자주민번호, '') = '' THEN 계약자주민번호 ELSE @계약자주민번호 END)
				--		,계약자연락처		= (CASE WHEN ISNULL(@계약자연락처, '') = '' THEN 계약자연락처 ELSE @계약자연락처 END)
				--		,계약자주소			= (CASE WHEN ISNULL(@계약자주소, '') = '' THEN 계약자주소 ELSE @계약자주소 END)
				--
				--		,주피보험자주민번호	= (CASE WHEN ISNULL(@주피보험자주민번호, '') = '' THEN 주피보험자주민번호 ELSE @주피보험자주민번호 END)
				--		,주피보험자연락처	= (CASE WHEN ISNULL(@주피보험자연락처, '') = '' THEN 주피보험자연락처 ELSE @주피보험자연락처 END)
				--		/*
				--		,자동이체은행명		= (CASE WHEN ISNULL(@자동이체은행명, '') = '' THEN 자동이체은행명 ELSE @자동이체은행명 END)
				--		,자동이체계좌번호	= (CASE WHEN ISNULL(@자동이체계좌번호, '') = '' THEN 자동이체계좌번호 ELSE @자동이체계좌번호 END)
				--		,자동이체예금주		= (CASE WHEN ISNULL(@자동이체예금주, '') = '' THEN 자동이체예금주 ELSE @자동이체예금주 END)
				--		*/
				--		,이체일				= (CASE WHEN ISNULL(@이체일, '') = '' THEN 이체일 ELSE @이체일 END)
				--		,계약상태_원수사	= (CASE WHEN ISNULL(@계약상태, '') = '' THEN 계약상태_원수사 ELSE @계약상태 END)
				--
				--		,수정사원코드		= @등록사원코드
				--		,수정일자			= GETDATE()
				--FROM	계약_장기신계약업로드 AS A
				--WHERE	보험사코드 = @보험사코드
				--AND		증권번호 = @증권번호
				--AND		접수상태 = @접수상태
			END
			ELSE
			BEGIN

					--SELECT	@모집사원코드2 = 사용인코드
					--FROM	사원_사용인코드 (NOLOCK) 
					--WHERE	보험사코드 = @제휴사 
					--AND		사원코드 = @모집사용인코드 
					--AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자

				INSERT INTO 계약마스터_GA_신계약업로드(
					사업단, 작업일자, 제휴사, 증권번호, 모집사원코드, 수금사원코드, 계약자, 계약자_생년월일, 계약자_휴대폰, 피보험자, 피보험자_생년월일, 피보험자_휴대폰
					, 상품명, 계약일자, 보험시작일자, 보험종료일자, 납입보험료, 환산보험료, 수금방법, 납입방법, 납입기간_년납, 납입기간_세납, 계약상태, 등록사원코드, 등록일자
				) VALUES (
					@사업단, @작업일자, @제휴사, @증권번호, @모집사원코드, @수금사원코드, @계약자, @계약자_생년월일, @계약자_휴대폰, @피보험자, @피보험자_생년월일, @피보험자_휴대폰
					, @상품명, @계약일자, @보험시작일자, @보험종료일자, @납입보험료, @환산보험료, @수금방법, @납입방법, @납입기간_년납, @납입기간_세납, @계약상태, @등록사원코드, GETDATE()
				)
				
				IF NOT EXISTS (	SELECT	1
								FROM	계약마스터_GA
								WHERE	제휴사		= @제휴사
								AND		증권번호	= @증권번호
								)
				BEGIN
					--SELECT	@모집사원코드 = 사원코드
					--FROM	사원_사용인코드 (NOLOCK) 
					--WHERE	보험사코드 = @제휴사 
					--AND		사원코드 = @모집사용인코드 
					--AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
					




					--계약마스터GA 반영
					EXEC P_계약마스터_GA
						'I'							--@작업구분             varchar(1) = 'i',
						,0							--@계약코드             int = '',
						,@모집사원코드				--@모집사원코드         varchar(15) = '',
						,@수금사원코드				--@수금사원코드         varchar(15) = '',
						,''							--@계약구분             varchar(20) = '',
						,@증권번호					--@증권번호             varchar(50) = '',
						,@제휴사					--@제휴사               varchar(50) = '',
													--
													---- 2019-02-10 추가 -----------------------
						,@보종코드					--@보종코드             varchar(10) = '',
						,''							--@보종상세             varchar(10) = '',
													--------------------------------------------
													--
						,''							--@상품종류             varchar(20) = '',
						,''							--@상품코드             varchar(30) = '',
						,@상품명					--@상품명               varchar(100) = '',
						,''							--@구분                 varchar(10) = '',
						,@계약상태					--@계약상태             varchar(10) = '',
						,@납입보험료				--@납입보험료           numeric(13,0) = 0,
						,@환산보험료				--@환산보험료           numeric(13,0) = 0,
						,@환산보험료				--@환산보험료2차        numeric(13,0) = 0,
						,@환산보험료				--@환산보험료3차        numeric(13,0) = 0,
						,@계약일자					--@계약일자             varchar(10) = '',
						,''							--@만기일자             varchar(10) = '',
						,''							--@보험만기             varchar(10) = '',
						,''							--@보험만기구분         varchar(20) = '',
						,@계약일자					--@초회납일             varchar(10) = '',
						,''							--@이체일자             varchar(10) = '',
						,@수금방법					--@수금방법             varchar(20) = '',
						,@납입방법					--@납입방법             varchar(20) = '',
						,@납입기간					--@납입기간             varchar(10) = '',
						,@납입구분					--@납입구분             varchar(10) = '',
						,@납입회차					--@납입회차             int=1,    
						,@계약자					--@계약자               varchar(30) = '',
						,''							--@계약자구분           varchar(10) = '',
						,@계약자_생년월일			--@계약자주민번호       varchar(13) = '',
						,@계약자_휴대폰				--@계약자휴대폰         varchar(15) = '',
						,''							--@계약자전화번호       varchar(15) = '',
						,''							--@계약자우편번호       varchar(6) = '',
						,''							--@계약자집주소         varchar(150) = '',
						,''							--@계약자이메일         varchar(50) = '',
						,''							--@계약자우편물수령     varchar(15) = '',
						,@피보험자					--@피보험자             varchar(30) = '',
						,''							--@피보험자구분         varchar(30) = '',
						,@피보험자_생년월일			--@피보험자주민번호     varchar(13) = '',
						,@피보험자_휴대폰			--@피보험자휴대폰       varchar(15) = '',
						,''							--@피보험자전화번호     varchar(15) = '',
						,''							--@피보험자우편번호     varchar(6) = '',
						,''							--@피보험자집주소       varchar(150) = '',
						,''							--@피보험자이메일       varchar(50) = '',
						,''							--@피보험자우편물수령   varchar(15) = '',
						,''							--@사업자등록번호       varchar(50) = '',
						,''							--@차량번호             varchar(20) = '',
						,''							--@지역                 varchar(20) = '',
						,''							--@본인가족여부         varchar(20) = '',
						,''							--@부활일자             varchar(10) = '',
						,''							--@등록자               varchar(15) = '',
						,''							--@비고                 varchar(200) = '',
						,''							--@개시일자             varchar(10) = '',
													--
						,@최종납입월도				--@최종납입월도         varchar(6) = '',
						,@최종납입일자				--@최종납입일자         varchar(8) ='',
						,0							--@실납입금액           numeric(13,0)=0,
						,''							--@계약상세상태         varchar(50) = '',
		

													---- 자동차 상세.. -----------------------
						,''							--@갱신여부          varchar(1) ='N',
						,''							--@자동차번호        varchar(30)='',
						,''							--@차량명            varchar(50)='',
						,''							--@차량종류          varchar(30)='',
						,''							--@차량년식          varchar(20)='',
						,0							--@차량가액          numeric(13,0)=0,
						,''							--@자동차_납입방법   varchar(30)='',
						,''							--@자동차_납입회차   varchar(30)='',
						,0							--@초회보험료        numeric(13,0)= 0,
						,0							--@차회보험료        numeric(13,0)= 0,
						,''							--@차회분납일        char(8) ='',
						,''							--@납입최고일        char(8) ='',
						,''							--@보종1             varchar(30) ='',
						,''							--@보종2             varchar(30) ='',
						,''							--@차량용도          varchar(30) ='',
						,''							--@계약경로          varchar(30) ='',
						,''							--@특약1             varchar(30) ='',
						,''							--@특약2             varchar(30) ='',
						,''							--@등급              varchar(30) ='',
						,''							--@자동차_비고       varchar(500)='',
													---------------------------------------
						,''							--@이관계약          varchar(20) ='',
						,0							--@효율성적          int = 0,
													
													
						,''							--@종피보험자            varchar(50)='',
						,''							--@종피보험자구분        varchar(20)='',
						,''							--@종피보험자생년월일    varchar(10)='',
						,''							--@종피보험자휴대전화    varchar(20)='',
						,''							--@종피보험자우편번호	   varchar(6)='',
						,''							--@종피보험자집주소      varchar(150)='',
						,''							--@종피보험자집상세주소  varchar(100)='',
													
						,0							--@대인1                  numeric(13,0)= 0,
						,''							--@대인2					varchar(50)='',
						,0							--@대인2금액				numeric(13,0)= 0,
						,''							--@대물					varchar(50)='',
						,0							--@대물금액				numeric(13,0)= 0,
						,''							--@자손					varchar(50)='',
						,0							--@자손금액				numeric(13,0)= 0,
						,''							--@무보					varchar(50)='',
						,0							--@무보금액				numeric(13,0)= 0,
						,''							--@자차					varchar(50)='',
						,0							--@자차금액				numeric(13,0)= 0,
						,''							--@배기량				    varchar(50)='',
						,''							--@최초등록일		        varchar(10)='',
						,''							--@검사일자				varchar(10)='',
						,''							--@부속품명				varchar(100)='',
						,0							--@부품가격				numeric(13,0)= 0,
						,''							--@차량대체				varchar(50)='',
													
						,''							--@계약자집상세주소       varchar(100)='',
						,''							--@피보험자집상세주소     varchar(100)='',
						,''							--@세제적격				varchar(1)='N',
						,''							--@DB계약적용여부         varchar(1) = ''
				END-- END OF IF P_계약마스터_GA
			END
		END -- END OF IF ISNULL(@증권번호, '') <> ''
	END -- END OF IF @구분 = 'i'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END