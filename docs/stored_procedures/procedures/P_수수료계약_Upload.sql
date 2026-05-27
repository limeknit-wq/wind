
-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.0511
-- Description:	 수수료계약 Excel - Upload
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약_Upload](
	-- Add the parameters for the stored procedure here
	 @구분	        VARCHAR(1) = 'I' -- I=insert, D=delete
	,@적용월        varchar(8) = ''
	,@등록자        varchar(15) = ''
	,@수금사원      varchar(15) = ''
	,@수수료직급    varchar(20) = ''
	,@계약일자      varchar(8) = ''
	,@보험사        varchar(50) = ''
	,@증권번호      varchar(50) = ''
    ,@상품종류      varchar(30) = ''
	,@보험료        varchar(30) = ''
	,@환산보험료    varchar(30) = ''
	,@환산2차       varchar(30) = ''
	,@환산3차       varchar(30) = ''
	,@효율성적      varchar(30) = ''
	,@상품명        varchar(250) = ''
	,@납입방법      varchar(20) = ''
	,@납입기간      varchar(10) = ''
	,@계약상태      varchar(10) = ''
	,@상태변경일자  varchar(8) = ''
	,@종납회차      varchar(30) = ''
	,@지급구분      varchar(10) = ''
	,@분급회차      varchar(30) = ''
	,@계약자        varchar(100) = ''
	,@지급타입	    varchar(10) = ''    --칼럼추가(2018.02.05 백성흠)
)	
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'D'
	BEGIN

		DELETE	x
		FROM	수수료계약업로드 AS x
		WHERE	x.적용월 =  left(@적용월,6)
		AND		x.등록자 = @등록자

	END -- end of IF : D

	IF @구분 = 'I'
	BEGIN

		declare @nMsg varchar(100) 
			 ,@n보험료	numeric(18,0)
			 ,@n환산보험료 numeric(18,0)
             ,@n환산2차  numeric(18,0)
             ,@n환산3차  numeric(18,0)
             ,@n효율성적 numeric(18,0)
             ,@n종납회차	int
             ,@n분급회차	int

		begin try
			if @보험료 = ''		set @n보험료 = 0	   else  set @n보험료 = convert(numeric(18,0),@보험료)
			if @환산보험료 = ''	set @n환산보험료 = 0   else  set @n환산보험료 = convert(numeric(18,0),@환산보험료)
			if @환산2차 = ''	set @n환산2차 = 0	   else  set @n환산2차 = convert(numeric(18,0),@환산2차)
			if @환산3차 = ''	set @n환산3차 = 0	   else  set @n환산3차 = convert(numeric(18,0),@환산3차)
			if @효율성적 = ''	set @n효율성적 = 0	   else  set @n효율성적 = convert(numeric(18,0),@효율성적)
			if @종납회차 = ''	set @n종납회차 = 0	   else  set @n종납회차 = convert(int,@종납회차)
			if @분급회차 = ''	set @n분급회차 = 0	   else  set @n분급회차 = convert(int,@분급회차)
		end try
		begin catch

		    select @nMsg  = '[증권번호]:'+@증권번호+' 에러가 발생 하였습니다.!';
			Raiserror(@nMsg,16, 1, '', '', '')
			return
		end catch

		--[지급타입] 칼럼추가(2018.02.05 백성흠)
		INSERT INTO 수수료계약업로드( 적용월,수금사원,계약일자,보험사,증권번호,상품종류
                                   ,보험료,환산보험료,환산2차,환산3차,효율성적
	                               ,상품명,납입방법,납입기간,계약상태,상태변경일자,종납회차,지급구분,분급회차,등록자, 수수료직급, 계약자, 지급타입)
		VALUES(left(@적용월,6),@수금사원,@계약일자,@보험사,@증권번호,@상품종류
                   ,@n보험료,@n환산보험료, @n환산2차, @n환산3차 ,@n효율성적
                   ,@상품명,@납입방법,@납입기간,@계약상태,@상태변경일자,@n종납회차,@지급구분,@n분급회차,@등록자, @수수료직급, @계약자, @지급타입)

	END -- end of IF : I

END
