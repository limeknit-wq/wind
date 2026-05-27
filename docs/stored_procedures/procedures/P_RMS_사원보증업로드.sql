-- =============================================
-- Author:		오원준
-- Create date: 2020.07.14
-- Description:	<Description,,>
-- select * from RMS_사원보증 where 적용월='202007'
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_사원보증업로드]
(  
	 @구분			varchar(2) = 'i'  -- i : insert , d : delete  
	,@적용월		varchar(10) = ''
	,@사원코드		varchar(20) = ''
	,@가입방식		varchar(20) = ''
	,@가입금액		varchar(20) = ''
	,@증권번호		varchar(100)  = ''
	,@계약시작일	varchar(10)  = ''
	,@계약종료일	varchar(10)  = ''
	,@갱신일자		varchar(10)  = ''
	,@보험시작일	varchar(10)  = ''
	,@보험종료일	varchar(10)  = ''
	,@보증인1		varchar(100) = ''
	,@관계1			varchar(10) = ''
	,@내용1			varchar(100) = ''
	,@보증인2		varchar(100) = ''
	,@관계2			varchar(10) = ''
	,@내용2			varchar(100) = ''
	,@보증인3		varchar(100) = ''
	,@관계3			varchar(10) = ''
	,@내용3			varchar(100) = ''
	,@비고			varchar(100) = ''
	,@등록자		varchar(20)	 = ''
)	
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	declare
		@n가입금액		numeric(18,0)
	   ,@n인정금액		numeric(18,0)
	   ,@nMsg			varchar(100)
	   ,@n관계1			VARCHAR(1)
	   ,@n관계2			VARCHAR(1)
	   ,@n관계3			VARCHAR(1)

	SET @증권번호 = REPLACE(@증권번호,'-','')
	SET @계약시작일 = REPLACE(LEFT(@계약시작일,8),'-','')
	SET @계약종료일 = REPLACE(LEFT(@계약종료일,8),'-','')
	SET @갱신일자 = REPLACE(LEFT(@갱신일자,8),'-','')
	SET @보험시작일 = REPLACE(LEFT(@보험시작일,8),'-','')
	SET @보험종료일 = REPLACE(LEFT(@보험종료일,8),'-','')

	if(@구분 = 'i') 	
	begin
		
		SET @n관계1 = (SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS89' AND NM_CODE = ISNULL(@관계1,''))
		SET @n관계2 = (SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS89' AND NM_CODE = ISNULL(@관계2,''))
		SET @n관계3 = (SELECT CD_CODE FROM SY_HRCODE WHERE CL_CODE = 'IS89' AND NM_CODE = ISNULL(@관계3,''))

		begin TRY  
				IF @가입금액	= '' SET @n가입금액 = 0	ELSE  SET @n가입금액	= CONVERT(numeric(18,0),@가입금액)
			end TRY
			begin CATCH
				SELECT @nMsg  = '데이터 Upload시 오류가 발생 하였습니다.!'
				Raiserror(@nMsg,16, 1, '', '', '')
				RETURN
			end CATCH


		insert into RMS_사원보증
					(적용월,사원코드,보증보험,보험증권번호,가입금액,시작일자,종료일자,계약시작일자,계약종료일자
					,갱신일자,연대보증인,보증인관계1,보증인내용1,보증인2,보증인관계2,보증인내용2,보증인3,보증인관계3,보증인내용3,비고,등록자)
			 values(
					 left(@적용월,6),@사원코드,@가입방식,@증권번호,@n가입금액,@보험시작일,@보험종료일,@계약시작일,@계약종료일
					 ,@갱신일자,@보증인1,@n관계1,@내용1,@보증인2,@n관계2,@내용2,@보증인3,@n관계3,@내용3,@비고,@등록자) 
	end

	if(@구분 = 'd') 	
	begin
		delete from RMS_사원보증
			  where 적용월 = left(@적용월,6)		
	end

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
