-- =============================================
-- Author:		오원준
-- Create date: 2020.07.28
-- Description:	<Description,,>
-- =============================================

CREATE PROCEDURE [dbo].[P_계약_항목별업로드_저장]
	@보험사코드		VARCHAR(100)
	,@증권번호		VARCHAR(50)
	,@계약일자		VARCHAR(8)
	,@계약자		VARCHAR(200)
	,@피보험자		VARCHAR(200)
	,@보험사상품코드 VARCHAR(30)
	,@상품명		VARCHAR(200)
	,@납입보험료	NUMERIC(18,0) 
	,@납입방법		VARCHAR(20)
	,@납입기간		VARCHAR(20)
	,@수금방법		VARCHAR(10)
	,@이체일자		VARCHAR(10)
	,@소멸일자		VARCHAR(10)
	,@생년월일		VARCHAR(10)
	,@비고	  		VARCHAR(200)
	,@최종회차		INT
	,@최종월도		VARCHAR(6)
	,@최종납입일	VARCHAR(8)
	,@이관여부      varchar(10)
	,@전출일        varchar(10)
	,@전입일        varchar(10)
	,@업로드번호	VARCHAR(200)
	,@등록사원코드	VARCHAR(10)
	,@환산보험료	NUMERIC(18,0) 
	,@이차년환산	NUMERIC(18,0) 
	,@삼차년환산	NUMERIC(18,0) 
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @n업로드번호 INT 
		   ,@rtnNum		varchar(10) 
		   ,@작업일자	VARCHAR(8)
		   ,@n보험사코드 VARCHAR(10)
		   ,@계약이관구분 varchar(10)

	SET @작업일자 = CONVERT(VARCHAR(8),GETDATE(),112)
	SET @n업로드번호 = CONVERT(INT,@업로드번호)

	SET @n보험사코드 = (SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE ='IS01' AND NM_CODE = @보험사코드)

	select @전출일 =  replace(replace(@전출일,'-',''),'.','')
	select @전입일 =  replace(replace(@전입일,'-',''),'.','')
	select @계약이관구분 = case @이관여부 when '전입' then '01'
	                                      when '전출' then '02'
                                          when '기타' then '03'
						                  else '' end

	INSERT INTO 계약_항목별업로드(업로드번호,작업일자,보험사코드,증권번호,계약일자,계약자,피보험자,보험사상품코드,상품명
								 ,납입보험료,납입방법,납입기간,수금방법,이체일자,소멸일자,생년월일,비고,최종회차,최종월도,최종납입일,이관여부, 전출일, 전입일,등록사원코드
								 ,환산보험료,이차년환산,삼차년환산
								 )
	VALUES(@n업로드번호,@작업일자,@n보험사코드,@증권번호,@계약일자,@계약자,@피보험자,@보험사상품코드,@상품명
	      ,@납입보험료,@납입방법,@납입기간,@수금방법,@이체일자,@소멸일자,@생년월일,@비고,@최종회차,@최종월도,@최종납입일,@계약이관구분, @전출일, @전입일,@등록사원코드
								 ,@환산보험료,@이차년환산,@삼차년환산
		  )

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

