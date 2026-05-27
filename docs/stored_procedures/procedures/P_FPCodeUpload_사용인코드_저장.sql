-- =============================================
-- Author:		IC,Kim
-- Create date: 2017.07.11  
-- Description:	사용인코드_저장(보험사별)
-- =============================================
CREATE PROCEDURE  [dbo].[P_FPCodeUpload_사용인코드_저장]
  @MOD		   AS	NVARCHAR(1)
 ,@사원코드    AS NVARCHAR(10)
 ,@보험사코드  AS NVARCHAR(10)
 ,@사용인코드  AS NVARCHAR(30)
 ,@위촉일자    AS NVARCHAR(12)
 ,@해촉일자    as varchar(12)
 ,@비고        AS NVARCHAR(200)
 ,@등록사원코드			AS	NVARCHAR(10)
AS

 
BEGIN
	 
	SET NOCOUNT ON; 
	
	DECLARE @MSG VARCHAR(300)

	set @사용인코드 = Rtrim(ltrim(@사용인코드))

	set @위촉일자 = replace(@위촉일자,'-','')
	set @위촉일자 = replace(@위촉일자,'/','')
	set @위촉일자 = replace(@위촉일자,'.','')

	set @해촉일자 = replace(@해촉일자,'-','')
	set @해촉일자 = replace(@해촉일자,'/','')
	set @해촉일자 = replace(@해촉일자,'.','')

	if (@해촉일자 is null or @해촉일자 = '')
	   set @해촉일자 = '99991231'

    set @위촉일자 = left(@위촉일자,8)
	set @해촉일자 = left(@해촉일자,8)

	IF @MOD = 'I'
		BEGIN
			-- 보험사코드, 사원코드 체크 
			IF ( ISNULL(@사원코드,'') <> '' AND ISNULL(@보험사코드,'') <> '' AND ISNULL(@사용인코드,'') <> '' )
			/*	BEGIN
				    SET @MSG = '[' + @사원코드 + '/'+ @보험사코드 + '] 값이 없는게 있습니다. [저장오류]';
			        RAISERROR(@MSG,16,-1)
			        RETURN
				END
			ELSE*/
			 BEGIN
				--등록할 FP코드가 없는 경우만 신규 등록
			/*	IF	NOT EXISTS	(
								SELECT	사용인코드
								FROM	사원_사용인코드
								WHERE	보험사코드 =  @보험사코드
								AND		사용인코드 =  @사용인코드
								)
								*/
             if not Exists (select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사용인코드 = @사용인코드 and 사용인코드 not in ('0','1') and 사용인코드 not like '%[가-힣]%' ) 
			  
				BEGIN 
				  
				  -- 사용인코드에 '1' 이 들어있으면, 새로 온걸로 반영한다.

				      if exists(select 'x' from 사원_사용인코드 where 보험사코드 = @보험사코드 and 사용인코드 = '1' and 사원코드 = @사원코드 )  

					      update a 
						     set 사용인코드   = @사용인코드,
							     위촉일자     = case when isnull(@위촉일자,'') = '' then a.위촉일자 else @위촉일자 end,
							     수정사원코드 = @등록사원코드,
								 수정일자     = getdate() 
						    from 사원_사용인코드 a
                           where 보험사코드 = @보험사코드
						     and 사용인코드 = '1'
							 and 사원코드 = @사원코드 

					  else
						--신규 FP코드 등록
						INSERT INTO 사원_사용인코드
								(	보험사코드
								,	사용인코드
								,	사원코드
								,	정산점포코드
								,	위촉일자
								,	해촉일자
								,   비고

								,	등록사원코드
								,	등록일자
								,	수정사원코드
								,	수정일자
								)
						VALUES	(	@보험사코드
								,	@사용인코드
								,	@사원코드
								,	'0000000001'
								,	CASE WHEN ISDATE(@위촉일자) = 1
									THEN @위촉일자
									ELSE CONVERT(NVARCHAR(8), GETDATE(), 112)
									END			--CONVERT(NVARCHAR(8), GETDATE(), 112)
								,	@해촉일자
								,   @비고

								,	@등록사원코드
								,	GETDATE()
								,	@등록사원코드
								,	GETDATE()
								)
						;
				END
             else 
			    begin
				   -- 기존 있는건이면, 위,해촉일자만 변경한다...
				   if @해촉일자 not in ('99991231','') 
				      update a 
					     set 위촉일자 = @위촉일자, 해촉일자 = @해촉일자, 수정사원코드 = @등록사원코드 , 수정일자 = getdate()
					   from 사원_사용인코드 a
					  where 보험사코드 = @보험사코드 
					    and 사원코드   = @사원코드 
						and 사용인코드 = @사용인코드 
				end
		 END		
    END
END
 