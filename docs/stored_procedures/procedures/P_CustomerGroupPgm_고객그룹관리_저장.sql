-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.13
-- Description:	고객그룹관리 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerGroupPgm_고객그룹관리_저장]
@GBN			AS NVARCHAR(1)
,@MOD			AS NVARCHAR(1)

, @NO_EMP		AS NVARCHAR(10)
, @SEQ_GROUP	AS INT
, @NM_GROUP		AS NVARCHAR(50)
, @NO_SORT		AS INT
, @YN_USE		AS NVARCHAR(1)

, @NO_CUSTOMER	AS BIGINT
, @DELEGATEMPNO AS NVARCHAR(10)

, @NO_REGIST	AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @GBN = 'G' -- 그룹
	BEGIN
		IF @MOD = 'I'
		BEGIN

			SET @SEQ_GROUP = (SELECT ISNULL(MAX(SEQ_GROUP), 0) + 1 FROM IS_CUSTOMERGROUP ) --WHERE NO_EMP = @NO_EMP);

			INSERT INTO IS_CUSTOMERGROUP 
						(	NO_EMP
						,	SEQ_GROUP
						,	NM_GROUP
						,	NO_SORT

						,	NO_REGIST
						,	DT_REGIST
						,	NO_MODIFY
						,	DT_MODIFY
						)
				VALUES (	REPLACE(@NO_EMP, ' ', '')
						,	@SEQ_GROUP
						,	LTRIM(RTRIM(@NM_GROUP))
						,	ISNULL(@NO_SORT, 0)

						,	@NO_REGIST							--등록자
						,	GETDATE()							--등록일
						,	@NO_REGIST							
						,	GETDATE()							
						)
			;
		END

		ELSE IF @MOD = 'U'
			BEGIN
				UPDATE	IS_CUSTOMERGROUP
				SET		NM_GROUP	=	@NM_GROUP    
				,		NO_SORT		=	@NO_SORT  
				,		NO_MODIFY	=	@NO_REGIST			--수정자ID
				,		DT_MODIFY	=	GETDATE()			--수정일자
				WHERE	NO_EMP		=	@NO_EMP
				AND		SEQ_GROUP	=	@SEQ_GROUP
				;
			END

		ELSE IF @MOD = 'D'
			BEGIN		
				DELETE FROM IS_CUSTOMERGROUP
				WHERE	NO_EMP		=	@NO_EMP
				AND		SEQ_GROUP	=	@SEQ_GROUP
				;

				UPDATE	IS_CUSTOMER
				SET		SEQ_GROUP		=	0

				,		NO_MODIFY		=	@NO_REGIST			--수정자ID
				,		DT_MODIFY		=	GETDATE()			--수정일자
				WHERE	DELEGATEMPNO	=	@NO_EMP
				AND		SEQ_GROUP		=	@SEQ_GROUP
				;
			END
	END


	ELSE IF @GBN = 'L'		-- 고객 그룹 적용
		BEGIN
			IF NOT EXISTS	( 
				SELECT * FROM	IS_CUSTOMERINGROUP	
				WHERE	1=1
				AND		SEQ_GROUP		=	@SEQ_GROUP
				AND		NO_CUSTOMER		=	@NO_CUSTOMER
				AND		DELEGATEMPNO	=	@DELEGATEMPNO
			)
			BEGIN 
				INSERT INTO IS_CUSTOMERINGROUP
				(
					 SEQ_GROUP, NO_CUSTOMER, DELEGATEMPNO, NO_REGIST, DT_REGIST
				)
				VALUES
				(
					 @SEQ_GROUP,@NO_CUSTOMER,@DELEGATEMPNO,@NO_REGIST,GETDATE()			--등록일자
				)
			END 
 

			IF @MOD = 'D'
				BEGIN 
					DELETE FROM IS_CUSTOMERINGROUP
					WHERE	1=1
					AND		SEQ_GROUP		=	@SEQ_GROUP
					AND		NO_CUSTOMER		=	@NO_CUSTOMER
					AND		DELEGATEMPNO	=	@DELEGATEMPNO
				END 
			
		END

	
END

