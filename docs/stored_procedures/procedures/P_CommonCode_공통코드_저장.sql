-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.03
-- Description:	공통코드 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_CommonCode_공통코드_저장]
 @MOD				    AS 		NVARCHAR(2)	
,@gbn					AS		NVARCHAR(2)
,@CL_CODE				AS 		NVARCHAR(10)
,@CD_CODE				AS 		NVARCHAR(10)
,@NM_CODE				AS 		NVARCHAR(40)    
,@NO_SORT          		AS 		INT

,@STR_RELATION1    		AS 		NVARCHAR(60)
,@STR_RELATION2    		AS 		NVARCHAR(60)
,@STR_RELATION3    		AS 		NVARCHAR(60)
,@STR_RELATION4    		AS 		NVARCHAR(60)
,@STR_RELATION5    		AS 		NVARCHAR(60)
,@STR_RELATION6    		AS 		NVARCHAR(60)
,@STR_RELATION7			AS 		NVARCHAR(60)
,@STR_RELATION8 		AS 		NVARCHAR(60)
,@STR_RELATION9 		AS 		NVARCHAR(60)
,@STR_RELATION10 		AS 		NVARCHAR(60)

,@NUM_RELATION1    		AS 		NUMERIC(18,4)
,@NUM_RELATION2    		AS 		NUMERIC(18,4)
,@NUM_RELATION3    		AS 		NUMERIC(18,0)
,@NUM_RELATION4    		AS 		NUMERIC(18,0)

,@NM_REMARK        		AS 		NVARCHAR(200)
,@YN_USE	 			AS 		NVARCHAR(1)
,@NO_REGIST             AS 		NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
		IF @MOD = 'I'
			BEGIN
					INSERT INTO SY_HRCODE( 
								 CL_CODE
								, CD_CODE
								, NM_CODE
								, NM_REMARK
								, YN_USE
								, STR_RELATION1
								, STR_RELATION2
								, STR_RELATION3
								, STR_RELATION4
								, STR_RELATION5
								, STR_RELATION6
								, STR_RELATION7 
								, STR_RELATION8 
								, STR_RELATION9 
								, STR_RELATION10 
								, NUM_RELATION1
								, NUM_RELATION2
								, NUM_RELATION3
								, NUM_RELATION4
								--, YN_SYSTEM
								, NO_SORT
								, NO_REGIST
								, DT_REGIST
								, NO_MODIST
								, DT_MODIFY

					) VALUES ( 
								 @CL_CODE
								, @CD_CODE
								, @NM_CODE
								, @NM_REMARK
								, (case when  @YN_USE = 1 then 'T' else 'F' end)
								, @STR_RELATION1
								, @STR_RELATION2
								, @STR_RELATION3
								, @STR_RELATION4
								, @STR_RELATION5
								, @STR_RELATION6
								, @STR_RELATION7 
								, @STR_RELATION8 
								, @STR_RELATION9 
								, @STR_RELATION10 
								, @NUM_RELATION1
								, @NUM_RELATION2
								, @NUM_RELATION3
								, @NUM_RELATION4
								--, @YN_SYSTEM
								, @NO_SORT
								, @NO_REGIST
								, GETDATE()
								, @NO_REGIST
								, GETDATE()
							 ) 
		END	

	ELSE IF @MOD = 'U'
		BEGIN
				UPDATE 
				 		SY_HRCODE
				SET		
						 NM_CODE		 = @NM_CODE
						, NM_REMARK		 = @NM_REMARK
						, YN_USE		 = case when @YN_USE='1' then 'T' else 'F' end
						, STR_RELATION1  = @STR_RELATION1
						, STR_RELATION2  = @STR_RELATION2
						, STR_RELATION3  = @STR_RELATION3
						, STR_RELATION4  = @STR_RELATION4
						, STR_RELATION5  = @STR_RELATION5
						, STR_RELATION6  = @STR_RELATION6
						, STR_RELATION7  = @STR_RELATION7 
						, STR_RELATION8  = @STR_RELATION8 
						, STR_RELATION9  = @STR_RELATION9 
						, STR_RELATION10 = @STR_RELATION10 
						, NUM_RELATION1  = @NUM_RELATION1
						, NUM_RELATION2  = @NUM_RELATION2
						, NUM_RELATION3  = @NUM_RELATION3
						, NUM_RELATION4  = @NUM_RELATION4
						--, YN_SYSTEM	 	= @YN_SYSTEM
						, NO_SORT		 = @NO_SORT
						, NO_MODIST		 = @NO_REGIST
						, DT_MODIFY		 = GETDATE()
				
				WHERE	CL_CODE		= @CL_CODE
				AND		CD_CODE = @CD_CODE
		END
	


	ELSE IF @MOD = 'D'
		BEGIN
			IF @gbn = 'M'
			BEGIN
				DELETE FROM SY_HRCODE
				WHERE	CL_CODE = @CL_CODE
			END

			IF @gbn = 'DT'
			BEGIN
				DELETE FROM SY_HRCODE
				WHERE	CL_CODE = @CL_CODE
				AND		CD_CODE = @CD_CODE
			END
	
		END
					
END

