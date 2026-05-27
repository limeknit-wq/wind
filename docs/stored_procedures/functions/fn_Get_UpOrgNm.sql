-- Type: SQL_SCALAR_FUNCTION



CREATE function [dbo].[fn_Get_UpOrgNm](
@점포코드   varchar(100),  -- 조직코드
@GBN       char(1)        -- 구분 M:자기소속까지 다나오게, U:자기빼고 상위만 나오게..
)
RETURNS VARCHAR(100)

AS

BEGIN

	DECLARE @RTN_VAL		VARCHAR(100);

	if @GBN ='U' 
		  select @RTN_VAL =  
			   case when not (isnull(사업단명  ,'')='' or 사업단       = 점포코드) then isnull(사업단명  ,'') + '>' else isnull(회사명,'') + '>' end+
			   case when not (isnull(본부명  ,'')='' or 본부       = 점포코드) then isnull(본부명  ,'')+'>' else '' end+
			   --case when not (isnull(사업단명,'')='' or 사업단     = 점포코드) then isnull(사업단명,'')+'>' else '' end+
			   --case when not (isnull(지사명  ,'')='' or 지사       = 점포코드) then isnull(지사명  ,'')+'>' else '' end+
			   case when not (isnull(지점명  ,'')='' or 지점       = 점포코드) then isnull(지점명  ,'')+'>' else '' end+
			   case when not (isnull(센터명  ,'')='' or 센터       = 점포코드) then isnull(센터명  ,'')+'>' else '' end+
			   case when not (isnull(팀명    ,'')='' or 팀         = 점포코드) then isnull(팀명    ,'')+'>' else '' end+
			   case when not (isnull(점포명01,'')='' or 점포코드01 = 점포코드) then isnull(점포명01,'')+'>' else '' end+
			   case when not (isnull(점포명02,'')='' or 점포코드02 = 점포코드) then isnull(점포명02,'')+'>' else '' end+
			   case when not (isnull(점포명03,'')='' or 점포코드03 = 점포코드) then isnull(점포명03,'')+'>' else '' end+
			   case when not (isnull(점포명04,'')='' or 점포코드04 = 점포코드) then isnull(점포명04,'')+'>' else '' end
		  from 점포마스터V
		  where 점포코드 = @점포코드

    else

			select @RTN_VAL = 
			       case when not (isnull(사업단명,'') ='' or 사업단 = 점포코드) then isnull(사업단명,'') else isnull(회사명,'')+'>'+isnull(사업단명,'') end+
				   case when isnull(본부명  ,'') <>'' then '>'+isnull(본부명  ,'') else '' end+
				   --case when isnull(사업단명,'') <>'' then '>'+isnull(사업단명,'') else '' end+
				   --case when isnull(지사명  ,'') <>'' then '>'+isnull(지사명  ,'') else '' end+
				   case when isnull(지점명  ,'') <>'' then '>'+isnull(지점명  ,'') else '' end+
				   case when not (isnull(센터명  ,'')='' or 센터       = 점포코드) then isnull(센터명  ,'')+'>' else '' end+
				   case when isnull(팀명    ,'') <>'' then '>'+isnull(팀명    ,'') else '' end+
				   case when isnull(점포명01,'') <>'' then '>'+isnull(점포명01,'') else '' end+
				   case when isnull(점포명02,'') <>'' then '>'+isnull(점포명02,'') else '' end+
				   case when isnull(점포명03,'') <>'' then '>'+isnull(점포명03,'') else '' end+
				   case when isnull(점포명04,'') <>'' then '>'+isnull(점포명04,'') else '' end
			  from 점포마스터V
			  where 점포코드 = @점포코드
   
  RETURN @RTN_VAL;

END
