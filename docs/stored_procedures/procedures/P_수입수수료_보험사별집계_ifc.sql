
-- =============================================
-- Author:		김진영
-- Create date: 2019.07.26
-- Description:	수입수수료_집계
-- exec P_수입수수료_보험사별집계 '201910','롯데손보','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_수입수수료_보험사별집계_ifc] (
	 @업적년월   VARCHAR(10)=''
	,@보험사명   VARCHAR(100)=''
	,@등록자	 varchar(15) =''
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @프로시져명 VARCHAR(100) 

	--SET @보험사명 = (CASE WHEN @보험사명 = 'ABL생명'    THEN '알리안츠생명'
	--					  WHEN @보험사명 = '오렌지생명' THEN 'ING생명'
	--					  ELSE @보험사명 
	--				 END)
		
	SET @프로시져명 = 'mega_ifc..P_Interface_'+@보험사명+'_이관생성'
	

	 -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = @프로시져명  -- object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = @등록자
			, @A_작업명   varchar(200) = '수입수수료 [보험사별]집계 ==> 작업일자='+@업적년월+' 보험사='+@보험사명 
    exec mega2014..P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0, '수입수수료', @Rtn_일련번호 output   
	 
 
	EXEC('EXEC '+@프로시져명+' '''+@업적년월+''' '+', '''+@등록자+''' ')

	
	-- 2.대량작업로그생성작업 ==> 종료시..
	exec mega2014..P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호, '수입수수료', @tmp_일련번호 output  


	RETURN;
   
END
