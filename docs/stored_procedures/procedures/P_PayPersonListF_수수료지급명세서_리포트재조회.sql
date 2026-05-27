-- =============================================
-- Author:		김정기
-- Create date: 2019.08.13
-- Description:	수수료명세서 팝업에서 조회시 마감체크

-- exec P_PayPersonListF_수수료지급명세서_리포트재조회 '201908','000064','ADMIN'
-- exec P_PayPersonListF_수수료지급명세서_리포트재조회 '201908','','000064'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트재조회]
	@지급년월	varchar(6)	= ''
	,@사원코드	varchar(10)	= ''
	,@작업자	varchar(10)	= ''
AS
BEGIN

	SET NOCOUNT ON;

   	DECLARE
		    @n오늘일자		         VARCHAR(8) = ''
           ,@n조회가능_최종_마감년월 VARCHAR(6) = ''
		   ,@수수료마감체크          VARCHAR(1) = ''
		   ,@n점포코드		         VARCHAR(10) = ''
		   ,@업적년월                VARCHAR(6) = ''
		   ,@ErrMsg                  VARCHAR(200) = ''
		   ,@조회가능여부            VARCHAR(1) = 'N'  --수수료마감여부와 상관없이 조회가능토록

    --업적년월(종료지급년월 - 1달)
    SET @업적년월 = CONVERT(VARCHAR(6),DATEADD(DD,-1,@지급년월+'01'),112);


	SELECT @n오늘일자 = CONVERT(VARCHAR(8), GETDATE(), 112);
	SELECT @사원코드  = ISNULL(@사원코드, '');

	--select @n점포코드 = MAX(isnull(지사,'999')) from F_ORG_TopDown_과거시점조직연동 ( @점포코드, @종료지급년월 )
	--if @재직여부 = '퇴직'	set @재직여부 = ''


	--권한명/직책권한명을 group 권한부여하면 안 됨.
	--수수료담당자 : 이인숙(000365),최유지(000357),최은혜(002002),노은봉(000220)
	--IF (@작업자 IN ('000365','000357','002002','000220') OR (@권한 = 'ADMIN')) SET @조회가능여부 = 'Y'
	
	SELECT @조회가능여부 = (SELECT 조회여부 FROM dbo.UFN_GET_수수료조회권한여부(@지급년월,@작업자,'조회대상'));
	/******************************************************************
	                            1.마감체크 (시작)
	*******************************************************************/
   IF (@조회가능여부 <> 'Y') 
   BEGIN
		--1.마감체크
		SELECT @ErrMsg = (SELECT 메세지 FROM dbo.UFN_GET_수수료조회권한여부(@지급년월,@작업자,'마감'));
	   
	   IF ( @ErrMsg <> 'Y' )
	   BEGIN
	        RAISERROR(@ErrMsg,16, 1, '', '', '')
			RETURN;
	   END       
   END 
END
