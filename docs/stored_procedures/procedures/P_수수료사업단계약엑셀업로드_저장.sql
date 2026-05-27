
 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		오종민
-- Create date: 2015.12.03
-- Description:	수수료 사업단 계약 엑셀업로드 저장

-- select * from 지급_사업단계약업로드 where 본부코드 = '0000767' and 마감일자 = '20160229'

-- exec P_수수료사업단계약엑셀업로드_저장 'AD', '0000001', '20151001'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료사업단계약엑셀업로드_저장](
	@구분			varchar(4)		= 'I'
	,@본부코드		varchar(10)		= ''
	,@마감일자		varchar(10)		= ''
	,@보험사코드	varchar(10)		= ''
	,@사원코드		varchar(15)		= ''
	,@증권번호		varchar(50)		= ''
	,@상품명		varchar(100)	= ''
	,@상품종류		varchar(20)		= ''
	,@보종			varchar(20)		= ''
	,@계약자		varchar(50)		= ''
	,@피보험자		varchar(50)		= ''
	,@차량번호		varchar(50)		= ''
	,@계약일자		varchar(10)		= ''
	,@영수일자		varchar(10)		= ''
	,@납입구분		varchar(20)		= ''
	,@납입방법		varchar(20)		= ''
	,@납입회차		varchar(50) 	= ''
	,@보험료		varchar(50)	    = ''
	,@환산보험료	varchar(50)		= ''
	,@초회수수료	varchar(50)		= ''
	,@유지수수료	varchar(50)		= ''
	,@환수수수료	varchar(50)		= ''
	,@일반성과		varchar(50)		= ''
	,@자동차비례	varchar(50)		= ''
	,@자동차성과	varchar(50)		= ''
	,@자동차지급율	varchar(50)		= ''
	,@시책금액		varchar(50)		= ''
	,@등록자		varchar(15)		= ''
	,@납입기간		varchar(50)		= ''
	,@계약상태		varchar(50)		= ''
	,@수납상태		varchar(50)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @본부코드		= ISNULL(@본부코드,'');
	SET @마감일자		= ISNULL(@마감일자,'');
	SET @보험사코드		= ISNULL(@보험사코드,'');
	SET @사원코드		= ISNULL(@사원코드,'');
	SET @증권번호		= ISNULL(@증권번호,'');
	SET @상품명			= ISNULL(@상품명,'');
	SET @상품종류		= ISNULL(@상품종류,'');
	SET @보종			= ISNULL(@보종,'');
	SET @계약자			= ISNULL(@계약자,'');
	SET @피보험자		= ISNULL(@피보험자,'');
	SET @차량번호		= ISNULL(@차량번호,'');
	SET @계약일자		= ISNULL(@계약일자,'');
	SET @영수일자		= ISNULL(@영수일자,'');
	SET @납입구분		= ISNULL(@납입구분,'');
	SET @납입방법		= ISNULL(@납입방법,'');
	SET @납입회차		= ISNULL(@납입회차,'');
	SET @보험료			= ISNULL(@보험료,'');
	SET @환산보험료		= ISNULL(@환산보험료,'');
	SET @초회수수료		= ISNULL(@초회수수료,'');
	SET @유지수수료		= ISNULL(@유지수수료,'');
	SET @환수수수료		= ISNULL(@환수수수료,'');
	SET @일반성과		= ISNULL(@일반성과,'');
	SET @자동차비례		= ISNULL(@자동차비례,'');
	SET @자동차성과		= ISNULL(@자동차성과,'');
	SET @자동차지급율	= ISNULL(@자동차지급율,'');
	SET @시책금액		= ISNULL(@시책금액,'');
	SET @등록자			= ISNULL(@등록자,'');
	SET @납입기간		= ISNULL(@납입기간,'');
	SET @계약상태		= ISNULL(@계약상태,'');
	SET @수납상태		= ISNULL(@수납상태,'');


    declare
		@n마감일자		varchar(10)
		,@n보험사코드	varchar(10)
		
        ,@n납입회차	    int
        ,@n보험료	    numeric(18,0)
        ,@n환산보험료	numeric(18,0)
        
        ,@n초회수수료	numeric(18,0)
		,@n유지수수료	numeric(18,0)
		,@n환수수수료	numeric(18,0)
		,@n일반성과		numeric(18,0)
		,@n자동차비례	numeric(18,0)
		,@n자동차성과	numeric(18,0)
		,@n시책금액		numeric(18,0)
		,@n자동차지급율	numeric(5,1)
		,@nMsg			varchar(500)

	select @n마감일자 = convert(varchar(8), dateadd(dd, -1, dateadd(mm, 1, left(@마감일자, 6) + '01')), 112);

	if @구분 = 'D'
	begin
		IF EXISTS(SELECT 'X' FROM 지급_사업단계약업로드 AS A (nolock) WHERE 본부코드 = @본부코드 AND 업적년월 = LEFT(@n마감일자,6))
		BEGIN
			DELETE FROM 지급_사업단계약업로드 WHERE 본부코드 = @본부코드 AND 업적년월 = LEFT(@n마감일자,6);
		END
	end -- end of if:D

	if @구분 = 'I'
	BEGIN
		BEGIN TRY
			IF @납입회차	= '' SET @n납입회차	    = 0 ELSE SET @n납입회차	    = CONVERT(int, replace(@납입회차,',',''))
            IF @보험료	    = '' SET @n보험료	    = 0 ELSE SET @n보험료	    = CONVERT(numeric(18,0), replace(@보험료,',',''))
            IF @환산보험료	= '' SET @n환산보험료	= 0 ELSE SET @n환산보험료	= CONVERT(numeric(18,0), replace(@환산보험료,',',''))
            
            IF @초회수수료	= '' SET @n초회수수료	= 0 ELSE SET @n초회수수료	= CONVERT(numeric(18,0), replace(@초회수수료,',',''))
			IF @유지수수료	= '' SET @n유지수수료	= 0 ELSE SET @n유지수수료	= CONVERT(numeric(18,0), replace(@유지수수료,',',''))
			IF @환수수수료	= '' SET @n환수수수료	= 0 ELSE SET @n환수수수료	= CONVERT(numeric(18,0), replace(@환수수수료,',',''))
			IF @일반성과	= '' SET @n일반성과		= 0 ELSE SET @n일반성과		= CONVERT(numeric(18,0), replace(@일반성과,',',''))
			IF @자동차비례	= '' SET @n자동차비례	= 0 ELSE SET @n자동차비례	= CONVERT(numeric(18,0), replace(@자동차비례,',',''))
			IF @자동차성과	= '' SET @n자동차성과	= 0 ELSE SET @n자동차성과	= CONVERT(numeric(18,0), replace(@자동차성과,',',''))
			IF @자동차지급율	= '' SET @n자동차지급율	= 0 ELSE SET @n자동차지급율	= CONVERT(numeric(5,1), replace(@자동차지급율,',',''))
			IF @시책금액		= '' SET @n시책금액		= 0 ELSE SET @n시책금액		= CONVERT(numeric(18,0), replace(@시책금액,',',''))
		END TRY
		BEGIN CATCH
		    SELECT @nMsg  = ERROR_MESSAGE() +' [증권번호 : '+@증권번호+' ] '+'계약업로드 등록에 실패하였습니다.'
			RAISERROR(@nMsg,16, 1, '', '', '')
			RETURN
		END CATCH --end of try~catch

		insert into 지급_사업단계약업로드(
			본부코드, 업적년월, 사원코드, 보험사코드, 증권번호, 상품명, 상품종류, 보종, 계약자, 피보험자, 차량번호
			,계약일자, 영수일자, 납입구분, 납입방법, 납입회차, 보험료, 환산보험료 ,납입기간 ,계약상태 ,수납상태
			,초회수수료, 유지수수료, 환수수수료, 일반성과, 자동차비례, 자동차성과, 자동차지급율, 시책금액,등록자
		)
		select    @본부코드, LEFT(@n마감일자,6)
		        , @사원코드, @보험사코드, @증권번호, @상품명, @상품종류, @보종, @계약자, @피보험자, @차량번호
				, @계약일자, @영수일자, @납입구분, @납입방법, @n납입회차, @n보험료, @n환산보험료, @납입기간 ,@계약상태 ,@수납상태
				, @n초회수수료, @n유지수수료, @n환수수수료, @n일반성과, @n자동차비례, @n자동차성과, @n자동차지급율 ,@n시책금액, @등록자

	end -- end of if:I

END
