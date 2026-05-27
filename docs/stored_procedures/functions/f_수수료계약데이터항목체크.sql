-- Type: SQL_SCALAR_FUNCTION


 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.05.11
-- Description:	수수료계약데이터 주요항목체크
-- =============================================
CREATE FUNCTION [dbo].[f_수수료계약데이터항목체크](
	-- Add the parameters for the function here
		@수금사원코드 varchar(15)
	  ,@계약일자 varchar(8)
	  ,@증권번호 varchar(50)
	  ,@상품종류 varchar(50)
	  ,@상품명 varchar(50)
	  ,@납입기간 varchar(50)
	  ,@계약상태 varchar(20)
	  ,@납입방법 varchar(20)
)
RETURNS varchar(50)
AS
BEGIN
	-- Declare the return variable here
	DECLARE 
		 @ChkVal  varchar(50)
		,@RtrnMsg varchar(50)

   set @RtrnMsg = '정상'
	-- Add the T-SQL statements to compute the return value here

	if  @수금사원코드 = ''
	begin
	   set @RtrnMsg = '[오류]수금사원코드 공백'
	   goto rtn
	end
	
	if @계약일자 = ''
	begin
	   set @RtrnMsg = '[오류]계약일자 공백'
	   goto rtn
	end
		
	if @증권번호 = ''
	begin
	   set @RtrnMsg = '[오류]증권번호 공백'
	   goto rtn
	end

	if @상품종류 = ''
	begin
	   set @RtrnMsg = '[오류]상품종류 공백'
	   goto rtn
	end

	if @상품명 = ''
	begin
	   set @RtrnMsg = '[오류]상품명 공백'
	   goto rtn
	end

	if @납입기간 = ''
	begin
	   set @RtrnMsg = '[오류]납입기간 공백'
	   goto rtn
	end
	
	if @계약상태 = ''
	begin
	   set @RtrnMsg = '[오류]계약상태 공백'
	   goto rtn
	end
	
	if @납입방법 = ''
	begin
	   set @RtrnMsg = '[오류]납입방법 공백'
   	   goto rtn
	end
   
   if @수금사원코드 <> ''
   begin
   		select @ChkVal = case when exists(select 사원코드 from 사원마스터	(nolock) where  사원코드 =  @수금사원코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]수금사원코드'
		goto rtn
		end
   end
   
   if @계약상태 <> ''
   begin
		select  @ChkVal = x.계약상태
		from   (select distinct 구분1 as 계약상태
				from    공용코드 (nolock)
				where 대표코드 = '05020') as x
        where x.계약상태 = @계약상태

		if isnull(@ChkVal,'') = ''
			set @RtrnMsg = '[오류]계약상태'

		goto rtn
   end

   if @납입방법 <> ''
   begin
		select  @ChkVal = x.상세명칭
		from   (select  CD_CODE as 상세명칭
				from    SY_HRCODE (nolock)
				where  CL_CODE = 'IS39' AND CD_CODE <> '*') as x
        where x.상세명칭 = @납입방법

		if isnull(@ChkVal,'') = ''
			set @RtrnMsg = '[오류]납입방법'

		goto rtn
   end 

   if @상품종류 <> ''
   begin
		select  @ChkVal = x.상세명칭
		from   (select  상세명칭 as 상세명칭
				from    공용코드 (nolock)
				where 대표코드 = '05060') as x
        where x.상세명칭 = @상품종류

		if isnull(@ChkVal,'') = ''
			set @RtrnMsg = '[오류]상품종류'

		goto rtn
   end  --end of if~else
   
	-- Return the result of the function
	rtn:
		RETURN @RtrnMsg

END
