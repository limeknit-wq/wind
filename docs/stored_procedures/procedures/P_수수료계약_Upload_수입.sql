

 -- 신전산 MegaNet 반영 완료
 -- select * from 수수료계약업로드_수입 where 적용월 = '202001'
CREATE PROCEDURE [dbo].[P_수수료계약_Upload_수입](
	-- Add the parameters for the stored procedure here
	 @구분	VARCHAR(1) = 'I' -- I=insert, D=delete
	,@적용월 varchar(8) = ''
	,@등록자  varchar(15) = ''
	,@수금사원 varchar(15) = ''
	,@수수료직급 varchar(20) = ''
	,@계약일자  varchar(8) = ''
	,@보험사 varchar(50) = ''
	,@증권번호  varchar(50) = ''
    ,@상품종류  varchar(30) = ''
	,@보험료 varchar(30) = ''
	,@환산보험료 varchar(30) = ''
	,@환산2차 varchar(30) = ''
	,@환산3차 varchar(30) = ''
	,@효율성적 varchar(30) = ''
	,@상품명  varchar(250) = ''
	,@납입방법  varchar(20) = ''
	,@납입기간  varchar(10) = ''
	,@계약상태  varchar(10) = ''
	,@상태변경일자  varchar(8) = ''
	,@종납회차  varchar(30) = ''
	,@지급구분  varchar(10) = ''
	,@분급회차  varchar(30) = ''
	,@수입수수료 varchar(30) = ''
	,@환수율 varchar(20) = ''

)	
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE  @NMSG			VARCHAR(100)	= ''
			,@N보험료		NUMERIC(18,0)	= 0
			,@N환산보험료	NUMERIC(18,0)	= 0
			,@N환산2차		NUMERIC(18,0)	= 0
			,@N환산3차		NUMERIC(18,0)	= 0
			,@N효율성적		NUMERIC(18,0)	= 0
			,@N종납회차		INT				= 0
			,@N분급회차		INT				= 0
			,@N수입수수료	INT				= 0
			,@N환수율		NUMERIC(18,3)	= 0
			,@사업단코드	VARCHAR(10)		= ''
			;

	SELECT  @사업단코드 = 사업단
	FROM	사원마스터V (NOLOCK)
	WHERE	사원코드 = @등록자

	IF ISNULL(@사업단코드,'') = ''
	BEGIN
		Raiserror('사업단 정보가 없습니다.',16, 1, '', '', '');
		return;
	END

	SET @적용월			= left(@적용월,6);
	SET @수금사원		= ISNULL(@수금사원,'');
	SET @수수료직급		= ISNULL(@수수료직급,'');
	SET @계약일자		= ISNULL(@계약일자,'');
	SET @보험사			= ISNULL(@보험사,'');
	SET @증권번호  		= ISNULL(@증권번호,'');
    SET @상품종류  		= ISNULL(@상품종류,'');
	SET @보험료			= ISNULL(@보험료,'');
	SET @환산보험료		= ISNULL(@환산보험료,'');
	SET @환산2차		= ISNULL(@환산2차,'');
	SET @환산3차		= ISNULL(@환산3차,'');
	SET @효율성적		= ISNULL(@효율성적,'');
	SET @상품명			= ISNULL(@상품명,'');
	SET @납입방법		= ISNULL(@납입방법,'');
	SET @납입기간		= ISNULL(@납입기간,'');
	SET @계약상태		= ISNULL(@계약상태,'');
	SET @상태변경일자	= ISNULL(@상태변경일자,'');
	SET @종납회차		= ISNULL(@종납회차,'');
	SET @지급구분		= ISNULL(@지급구분,'');
	SET @분급회차		= ISNULL(@분급회차,'');
	SET @수입수수료		= ISNULL(@수입수수료,'');
	SET @환수율			= ISNULL(@환수율,'');

	IF @구분 = 'I'
	BEGIN
		begin try
					if @보험료 = ''		set @n보험료 = 0		else  set @n보험료		= convert(numeric(18,0),replace(@보험료,',',''))
					if @환산보험료 = ''	set @n환산보험료 = 0	else  set @n환산보험료	= convert(numeric(18,0),replace(@환산보험료,',',''))
					if @환산2차 = ''	set @n환산2차 = 0		else  set @n환산2차		= convert(numeric(18,0),replace(@환산2차,',',''))
					if @환산3차 = ''	set @n환산3차 = 0		else  set @n환산3차		= convert(numeric(18,0),replace(@환산3차,',',''))
					if @효율성적 = ''	set @n효율성적 = 0		else  set @n효율성적	= convert(numeric(18,0),@효율성적)
					if @종납회차 = ''	set @n종납회차 = 0		else  set @n종납회차	= convert(int,@종납회차)
					if @분급회차 = ''	set @n분급회차 = 0		else  set @n분급회차	= convert(int,@분급회차)
					if @수입수수료 = ''	set @n수입수수료 = 0	else  set @n수입수수료	= convert(int,round(@수입수수료,0,1))
					if @환수율 = ''		set @n환수율 = 0		else  set @n환수율	    = convert(numeric(18,3),@환수율)


		end try
		begin catch

			select @nMsg  = '[증권번호]:'+@증권번호+' 에러가 발생 하였습니다.!';
			Raiserror(@nMsg,16, 1, '', '', '');
			return;
		end catch

		IF @사업단코드 = '0000000003' -- 메가리치
		BEGIN

			INSERT INTO 수수료계약업로드_수입_메가리치( 
					 적용월,수금사원,계약일자,보험사,증권번호,상품종류,보험료,환산보험료,환산2차,환산3차,효율성적
					,상품명,납입방법,납입기간,계약상태,상태변경일자,종납회차,지급구분,분급회차,등록자, 수수료직급, 수입수수료, 환수율 
			)VALUES(@적용월,@수금사원,@계약일자,@보험사,@증권번호,@상품종류,@n보험료,@n환산보험료, @n환산2차, @n환산3차 ,@n효율성적
				   ,@상품명,@납입방법,@납입기간,@계약상태,@상태변경일자,@n종납회차,@지급구분,@n분급회차,@등록자, @수수료직급, @n수입수수료, @n환수율)
		
		END
		ELSE IF @사업단코드 = '0000004683' -- 메가에프
		BEGIN

			INSERT INTO 수수료계약업로드_수입_메가에프( 
					 적용월,수금사원,계약일자,보험사,증권번호,상품종류,보험료,환산보험료,환산2차,환산3차,효율성적
					,상품명,납입방법,납입기간,계약상태,상태변경일자,종납회차,지급구분,분급회차,등록자, 수수료직급, 수입수수료, 환수율 
			)VALUES(@적용월,@수금사원,@계약일자,@보험사,@증권번호,@상품종류,@n보험료,@n환산보험료, @n환산2차, @n환산3차 ,@n효율성적
				   ,@상품명,@납입방법,@납입기간,@계약상태,@상태변경일자,@n종납회차,@지급구분,@n분급회차,@등록자, @수수료직급, @n수입수수료, @n환수율)
		
		END 
		ELSE 
		BEGIN
			INSERT INTO 수수료계약업로드_수입( 
					 적용월,수금사원,계약일자,보험사,증권번호,상품종류,보험료,환산보험료,환산2차,환산3차,효율성적
					,상품명,납입방법,납입기간,계약상태,상태변경일자,종납회차,지급구분,분급회차,등록자
					, 수수료직급, 수입수수료, 환수율 
			)VALUES(@적용월,@수금사원,@계약일자,@보험사,@증권번호,@상품종류,@n보험료,@n환산보험료, @n환산2차, @n환산3차 ,@n효율성적
				   ,@상품명,@납입방법,@납입기간,@계약상태,@상태변경일자,@n종납회차,@지급구분,@n분급회차,@등록자
				   , @수수료직급, @n수입수수료, @n환수율)
		
		END -- end of IF ~ ELSE : @사업단코드 = '0000000003'
	END

	IF @구분 = 'D'
	BEGIN
		IF @사업단코드 = '0000000003' -- 메가리치
		BEGIN
			DELETE	x
			FROM	수수료계약업로드_수입_메가리치 AS x (NOLOCK)
			WHERE	x.적용월 =  left(@적용월,6)
			AND		x.등록자 = @등록자

		END 
		IF @사업단코드 = '0000004683' -- 메가에프
		BEGIN
			DELETE	x
			FROM	수수료계약업로드_수입_메가에프 AS x (NOLOCK)
			WHERE	x.적용월 =  left(@적용월,6)
		END 
		ELSE
		BEGIN
			DELETE	x
			FROM	수수료계약업로드_수입 AS x (NOLOCK)
			WHERE	x.적용월 =  left(@적용월,6)
			AND		x.등록자 = @등록자
		END -- end of IF ~ ELSE : @사업단코드 = '0000000003'
	END

END
