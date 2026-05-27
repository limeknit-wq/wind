-- Type: SQL_SCALAR_FUNCTION

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.05.13
-- Description:	기 유지수수료 지급액 엑셀업로드 필수항목 체크

-- select dbo.f_수수료기유지엑셀업로드항목체크('M050048','a','a','a','a','a')
-- =============================================
CREATE FUNCTION [dbo].[f_수수료기유지엑셀업로드항목체크](
	-- Add the parameters for the function here
		@수금사원코드 varchar(15) = ''
	   ,@사업단장코드 varchar(15) = '' 
	   ,@지사장코드 varchar(15)	 =  ''
	   ,@지점장코드 varchar(15)	 =  ''
	   ,@팀장코드 varchar(15)	  = ''
	   ,@보험사코드 varchar(8)	 =  ''
	   ,@지급회차 varchar(10)	  = ''
	   ,@계약일자 varchar(10)	  = ''
	   ,@센터장코드 varchar(15) = '' -- 2020.06.26 추가
)
RETURNS varchar(50)
AS
BEGIN
	-- Declare the return variable here
		DECLARE 
			@ChkVal  varchar(50)
		   ,@RtrnMsg varchar(50)

   select @RtrnMsg = '정상';

   	if  @계약일자 = ''
	begin
	   select @RtrnMsg = '[오류]계약일자 공백'

	   GOTO Rtn
	end

   	if  @지급회차 = ''
	begin
	   select @RtrnMsg = '[오류]지급회차 공백'

	   GOTO Rtn
	end


	if  @수금사원코드 = ''
	begin
	   select @RtrnMsg = '[오류]수금사원코드 공백'

	   GOTO Rtn
	end

	if @보험사코드 = ''
	begin
	   select @RtrnMsg = '[오류]보험사코드 공백'

	   GOTO Rtn
	end
	
	if @수금사원코드 <> ''
	begin
		select @ChkVal = case when exists(select 사원코드 from 사원마스터 (nolock) where  사원코드 =  @수금사원코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]수금사원코드'
			GOTO Rtn
		end
   end

   if @사업단장코드 <> ''
   begin
		select @ChkVal = case when exists(select 사원코드	from 사원마스터	(nolock) where  사원코드 =  @사업단장코드) then 'Y' else 'N' end 

		/*if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]사업단장코드'
			GOTO Rtn
		end*/
   end

   if @지사장코드 <> ''
   begin
		select @ChkVal = case when exists(select 사원코드	from 사원마스터	(nolock) where  사원코드 =  @지사장코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]지사장코드'
			GOTO Rtn
		end
   end 

	if @지점장코드 <> ''
   begin
		select @ChkVal = case when exists(select 사원코드	from 사원마스터 (nolock)	where  사원코드 =  @지점장코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]지점장코드'
			GOTO Rtn
		end
   end 

   
   if isnull(@센터장코드,'') <> ''
   begin
		select @ChkVal = case when exists(select 사원코드	from 사원마스터 (nolock) where  사원코드 =  @센터장코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]센터장코드'
			GOTO Rtn
		end
   end 

   if @팀장코드 <> ''
   begin
		select @ChkVal = case when exists(select 사원코드	from 사원마스터 (nolock) where  사원코드 =  @팀장코드) then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]팀장코드'
			GOTO Rtn
		end
   end 

   if @보험사코드 <> ''
   begin
		select @ChkVal = case when exists(select CD_CODE	
		                                    from SY_HRCODE	(nolock) 
											where  CD_CODE =  @보험사코드
											AND CL_CODE = 'IS01' AND CD_CODE <> '*') then 'Y' else 'N' end 

		if @ChkVal = 'N'
		begin
			select @RtrnMsg = '[오류]보험사코드'
			GOTO Rtn
		end

   end  --end of if~else

	Rtn:
		RETURN @RtrnMsg
END

