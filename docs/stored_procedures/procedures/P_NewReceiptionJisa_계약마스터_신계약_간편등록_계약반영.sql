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

--delete from 계약마스터_GA where 증권번호 in (
--
--'8888888884'
--
--
--,'8888888885'
--)

--	select * from 계약마스터_GA where 증권번호 in (
--	'9999988888'
--	,'45457878'

--	)
--	update a
--	set	계약반영여부 = 'N'
--		,계약존재여부 = 'N'
--	from 계약마스터_GA_신계약업로드  as a
--	where 증권번호 in (
--	'8888888881'
--	,'8888888884'
--	,'8888888882'
--	,'8888888883'
--	,'8888888885'
--	)


-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionJisa_계약마스터_신계약_간편등록_계약반영](	--	exec P_NewReceiptionJisa_계약마스터_신계약_간편등록_계약반영
	@구분					VARCHAR(10)		= 'I'	--							''i''	'I'
	, @사업단				VARCHAR(10)		= ''	--							, @P0	,NULL
	, @작업일자				VARCHAR(8)		= ''	--							, @P1 	,NULL
	, @제휴사				VARCHAR(10)		= ''	--							, @P2 	,N'ISR101'
	, @증권번호				VARCHAR(50)		= ''	--							, @P3 	,N'9999988888'
	, @모집사원코드			VARCHAR(15)		= ''	--							, @P4 	,N'M020361'
	, @수금사원코드			VARCHAR(10)		= ''	--							, @P5 	,N'M020361'
	, @계약자				VARCHAR(50)		= ''	--							, @P6 	,N'홍길동1'
	, @계약자_생년월일		VARCHAR(8)		= ''	--							, @P7  	,N'19900101'
	, @계약자_휴대폰		VARCHAR(15)		= ''	--							, @P8 	,N'01099887766'
	, @피보험자				VARCHAR(50)		= ''	--							, @P9	,N'홍길동1'
	, @피보험자_생년월일	VARCHAR(8)		= ''	--							, @P10	,N'19900101'
	, @피보험자_휴대폰		VARCHAR(15)		= ''	--							, @P11 	,N'01099887766'
	, @상품코드				VARCHAR(20)		= ''
	, @상품명				VARCHAR(250)	= ''	--							, @P12 	,N'무)교보어린이CI보험(1종1형)(출생전종피여자15~30)'
	, @계약일자				VARCHAR(10)		= ''	--							, @P13 	,N'20200214'
	, @보험시작일자			VARCHAR(10)		= ''	--							, @P14 	,N'20200214'
	, @보험종료일자			VARCHAR(10)		= ''	--							, @P15 	,N'20200229'
	, @납입보험료			NUMERIC(18, 0)	= 0		--							, @P16 	,NULL
	, @환산보험료			NUMERIC(18, 0)	= 0		--							, @P17 	,NULL
	, @수금방법				VARCHAR(20)		= ''	--							, @P18	,N'01'
	, @이체일자				VARCHAR(10)		= ''	--							, @P19	,N'1'
	, @납입방법				VARCHAR(20)		= ''	--							, @P20 	,N'월납'
	, @납입기간_년납		NUMERIC(18, 0)	= 0		--							, @P21 	,10
	, @납입기간_세납		NUMERIC(18, 0)	= 0		--							, @P22 	,NULL
	, @계약상태				VARCHAR(10)		= ''	--							, @P23	,N'C01'
	, @계약존재여부			VARCHAR(1)		= ''	--							, @P25 	,NULL
	, @계약반영여부			VARCHAR(1)		= ''	--							, @P26 	,NULL
	, @등록사원코드			VARCHAR(10)		= ''	--							, @P27	,N'admin'
	, @간편등록일자			VARCHAR(8)		= ''	--							, @P28	,NULL
	, @비고					VARCHAR(200)	= ''	--							, @P28	,NULL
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
		,@현재일자		varchar(10)	= ''
		,@보종코드		varchar(10) = ''
		,@보종상세		varchar(10) = ''
		,@상품종류		varchar(60) = ''
		,@계약구분		varchar(20) = ''
		,@보험만기구분	varchar(20) = ''

	--상품 검증용
	--select * from 상품보종마스터V where 상품코드 = '0400000095'
	--select * from 계약마스터_GA where 증권번호 = '108370292'
	--select * from 계약마스터_GA where 증권번호 = '108370292'
	--select * from 계약마스터_GA where 보종상세 <> 상품종류

	SELECT	 @계약구분 = isnull(계약구분,'')
			,@보종코드 = isnull(보종코드,'')
			,@보종상세 = isnull(상품소분류,'')
			,@상품종류 = isnull(상품종류,'')
	FROM	상품보종마스터V	
	WHERE	상품코드 = @상품코드
	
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
	SET @간편등록일자	= CASE WHEN ISNULL(@간편등록일자,'') = '' THEN CONVERT(VARCHAR(8),GETDATE(),112) ELSE @간편등록일자 END

	SET @납입보험료		= ISNULL(@납입보험료, 0)
	SET @환산보험료		= ISNULL(@환산보험료, 0)
	SET @계약상태		= CASE WHEN ISNULL(@계약상태, '') = '' THEN 'C01' ELSE @계약상태 END 
	SET @계약자			= RTRIM(LTRIM(@계약자))
	SET @피보험자		= RTRIM(LTRIM(@피보험자))
	SET @상품명			= RTRIM(LTRIM(@상품명))
	SET	@납입회차		= 1
	SET	@최종납입월도	= LEFT(@계약일자,6)
	SET @최종납입일자	= @계약일자
	SET @현재일자		= CONVERT(VARCHAR(8),GETDATE(),112)

	SET @보험만기구분	= CASE WHEN @상품종류 = '종신' THEN '종신' ELSE '' END

	IF @구분 = 'i'
	BEGIN
	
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
				,@계약구분					--@계약구분             varchar(20) = '',
				,@증권번호					--@증권번호             varchar(50) = '',
				,@제휴사					--@제휴사               varchar(50) = '',
											--
											---- 2019-02-10 추가 -----------------------
				,@보종코드					--@보종코드             varchar(10) = '',
				,@보종상세					--@보종상세             varchar(10) = '',
											--------------------------------------------
											--
				,@상품종류					--@상품종류             varchar(20) = '',
				,@상품코드					--@상품코드             varchar(30) = '',
				,@상품명					--@상품명               varchar(100) = '',
				,''							--@구분                 varchar(10) = '',
				,@계약상태					--@계약상태             varchar(10) = '',
				,@납입보험료				--@납입보험료           numeric(13,0) = 0,
				,@환산보험료				--@환산보험료           numeric(13,0) = 0,
				,@환산보험료				--@환산보험료2차        numeric(13,0) = 0,
				,@환산보험료				--@환산보험료3차        numeric(13,0) = 0,
				,@계약일자					--@계약일자             varchar(10) = '',
				,@보험시작일자				--@만기일자             varchar(10) = '',
				,''							--@보험만기             varchar(10) = '',
				,@보험만기구분				--@보험만기구분         varchar(20) = '',
				,@계약일자					--@초회납일             varchar(10) = '',
				,@이체일자					--@이체일자             varchar(10) = '',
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
				,@등록사원코드				--@등록자               varchar(15) = '',
				,@비고						--@비고                 varchar(200) = '',
				,@보험시작일자				--@개시일자             varchar(10) = '',
											--
				,@최종납입월도				--@최종납입월도         varchar(6) = '',
				,@최종납입일자				--@최종납입일자         varchar(8) ='',
				,0							--@실납입금액           numeric(13,0)=0,
				,''							--@계약상세상태         varchar(50) = '',
		

											---- 자동차 상세.. -----------------------
				,'Y'						--@갱신여부          varchar(1) ='N',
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
				,@현재일자					--@최초등록일		        varchar(10)='',
				,''							--@검사일자				varchar(10)='',
				,''							--@부속품명				varchar(100)='',
				,0							--@부품가격				numeric(13,0)= 0,
				,''							--@차량대체				varchar(50)='',
											
				,''							--@계약자집상세주소       varchar(100)='',
				,''							--@피보험자집상세주소     varchar(100)='',
				,''							--@세제적격				varchar(1)='N',
				,''							--@DB계약적용여부         varchar(1) = ''
				,@간편등록일자

		END
	END -- END OF IF @구분 = 'i'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END