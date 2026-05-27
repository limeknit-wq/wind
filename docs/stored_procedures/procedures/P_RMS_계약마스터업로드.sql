-- =============================================
-- Author:		오원준
-- Create date: 2020.07.14
-- Description:	<Description,,>
-- EXEC P_RMS_계약마스터업로드 'i','202007',''
-- =============================================
CREATE PROCEDURE [dbo].[P_RMS_계약마스터업로드]
(  
	 @구분			varchar(2) = 'i'  -- i : insert , d : delete  
	,@적용월		varchar(10) = '' 
	,@수금사원코드	varchar(20) = '' 
	,@보험사명		varchar(100) = ''
	,@증권번호		varchar(50) = '' 
	,@계약자		varchar(100) = ''
	,@피보험자		varchar(100) ='' 
	,@보험료		varchar(20) = ''
	,@계약상태		varchar(10) = '' 
	,@계약상세상태	varchar(10) = '' 
	,@수납상태		varchar(10) = '' 
	,@계약일자		varchar(10) = '' 
	,@납입방법		varchar(20) = '' 
	,@납입회차		varchar(10) = '' 
	,@최종납입		varchar(10) = '' 
	,@최종월도		varchar(10) = '' 
	,@상품명		varchar(300) = '' 
	,@환산보험료	varchar(20) = '' 
	,@조정환산액	varchar(20) = '' 
	,@상품종류		varchar(20) = '' 
	,@보험만기		varchar(20) = '' 
	,@납입기간		varchar(20) = '' 
	,@등록자		varchar(20) = '' 

)	
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	declare
		@n보험사코드	varchar(10) 
		,@n월보험료		numeric(18,0) 
		,@n환산1		numeric(18,0) 
		,@n효율성적		numeric(18,0) 
		,@n납입회차		int
		,@nMsg			varchar(100)
	
	if(@구분 = 'i') 	
	begin

		set @n보험사코드 = isnull((select CD_CODE from SY_HRCODE WHERE CL_CODE = 'IS01' AND NM_CODE = @보험사명),'')

		begin TRY  
				IF @보험료		= '' SET @n월보험료 = 0	ELSE  SET @n월보험료	= CONVERT(numeric(18,0),@보험료)
				IF @환산보험료	= '' SET @n환산1 = 0	ELSE  SET @n환산1		= CONVERT(numeric(18,0),@환산보험료)
				IF @납입회차	= '' SET @n납입회차 = 0	ELSE  SET @n납입회차	= CONVERT(int,@납입회차)
		end TRY
		begin CATCH
				SELECT @nMsg  = '데이터 Upload시 오류가 발생 하였습니다.!'
				Raiserror(@nMsg,16, 1, '', '', '')
				RETURN
		end CATCH

	

		if @수금사원코드 <> '' and @납입방법 <> '' and  @n월보험료 <> 0 and @상품종류 <> ''begin 
			insert into RMS_계약마스터
						(적용월,수금사원코드,증권번호,보험사코드,상품명,계약상태,계약상세상태,수납상태,최종납입월도,
						 최종납입일자,납입회차,계약자,납입보험료,계약일자,피보험자,환산1차,조정성적,보험만기
						 ,상품종류,납입방법,납입기간,등록자)
				 values(
						 left(@적용월,6),@수금사원코드,@증권번호,@n보험사코드,@상품명,@계약상태,@계약상세상태,@수납상태,@최종월도,
						 @최종납입,@n납입회차,@계약자,@n월보험료,@계약일자,@피보험자,@n환산1,@조정환산액,@보험만기
						 ,@상품종류,@납입방법,@납입기간,@등록자) 
		end
	end

	if(@구분 = 'd') 	
	begin
		delete from RMS_계약마스터
		  where 적용월 = left(@적용월,6)
	end

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
