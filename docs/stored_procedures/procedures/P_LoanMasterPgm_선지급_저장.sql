-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.06
-- Description:	선지급 등록

-- SELECT * FROM 지사공제_선지급등록

-- DROP PROCEDURE P_LoanMasterPgm_선지급_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_LoanMasterPgm_선지급_저장]
@MOD			AS NVARCHAR(2)
,@관리번호		AS NVARCHAR(10)
,@일련번호		AS BIGINT
,@점포코드		AS NVARCHAR(10)	
,@차입기준일	AS NVARCHAR(8)	
,@차입원금		AS NUMERIC(18, 0)
,@차입이율		AS NUMERIC(18, 3)	
,@상환잔액		AS NUMERIC(18, 0)
,@최종상환일	AS NVARCHAR(8)	
,@상태			AS NVARCHAR(10)	
,@비고			AS NVARCHAR(200)

,@차입상환일	AS NVARCHAR(8)	
,@상환			AS NUMERIC(18, 0)
,@이자			AS NUMERIC(18, 0)
,@금월공제액	AS NUMERIC(18, 0)	

	

,@NO_REGIST		AS NVARCHAR(10)		

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'M'
		BEGIN

			-- 새 관리번호 생성
			declare @관리번호생성 varchar(10)
	
			IF NOT EXISTS	(SELECT 'X' FROM 지사공제_선지급등록 WHERE left(관리번호,4) = convert(char(4),getdate(),112))   -- 해당년도 관리번호
						   set @관리번호생성 =  convert(char(4),getdate(),112)+'-0001'
			ELSE
	
				SELECT	@관리번호생성 =
						convert(char(4),getdate(),112)+'-'+ REPLICATE('0', 4 - LEN(max(convert(int,right(isnull(관리번호,0),4)))+1)) 
						+  convert(char(4),max(convert(int,right(isnull(관리번호,0),4))) + 1)  
				  FROM	지사공제_선지급등록 
				 WHERE	left(관리번호,4) = convert(char(4),getdate(),112)
	
			
			IF NOT EXISTS	(
							SELECT	1
							FROM	지사공제_선지급등록
							WHERE	관리번호		= @관리번호
							)
				INSERT INTO 지사공제_선지급등록( 
							 관리번호, 점포코드, 차입기준일, 차입원금, 차입이율, 상환잔액, 상태, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자) 
					 VALUES ( 
							 @관리번호생성
							,@점포코드
							,@차입기준일
							,@차입원금
							,@차입이율	
							,@차입원금
							,@상태
							,@비고
							,@NO_REGIST
							,GETDATE()
							,@NO_REGIST
							,GETDATE()
						 )
			
			 ELSE
					UPDATE	지사공제_선지급등록
					SET		차입원금			= @차입원금
							, 차입이율			= @차입이율
							--, 상환잔액		= @상환잔액    
							--, 최종상환일		= @최종상환일  
							, 상태				= @상태
							, 비고				= @비고
							, 수정사원코드		= @NO_REGIST
							, 수정일자			= GETDATE()
			
					WHERE	관리번호			= @관리번호
		END
	
	IF @MOD = 'DT' -- detail
		BEGIN
			IF NOT EXISTS	(
						SELECT	1
						FROM	지사공제_선지급상환등록_이자
						WHERE	관리번호		= @관리번호
						and		일련번호		= @일련번호
						)
				BEGIN
					INSERT INTO 지사공제_선지급상환등록_이자( 
								 관리번호, 점포코드, 차입상환일, 상환, 이자, 상환잔액, 금월공제액, 상태, 비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자) 
						 VALUES (
								 @관리번호
								,@점포코드
								,@차입상환일
								,@상환
								,@이자			-- 이자 = b.상환잔액*a.차입이율%/365*(a.최종상환일~b.차입상환일 일수)
								,@상환잔액		--	차입원금 - 상환 
								,@금월공제액	--  SUM(ISNULL(CAST(@상환 AS INT), 0) + ISNULL(CAST(@이자 AS INT), 0))  -- b.금월공제계 = b.상환+b.이자
								,@상태
								,@비고
								,@NO_REGIST
								,GETDATE()
								,@NO_REGIST
								,GETDATE()
							 )

					UPDATE	지사공제_선지급등록
					SET		상환잔액			= @상환잔액
							,최종상환일			= @차입상환일
					WHERE	관리번호			= @관리번호

				END
			ELSE
				BEGIN
					UPDATE	지사공제_선지급상환등록_이자
					SET		차입상환일			= @차입상환일
							, 상환				= @상환
							, 이자				= @이자        -- 이자 = b.상환*a.차입이율%/365*(a.최종상환일~b.차입상환일 일수)
							, 상환잔액			= @상환잔액
							, 금월공제액		= @금월공제액  --SUM(ISNULL(CAST(@상환 AS INT), 0) + ISNULL(CAST(@이자 AS INT), 0))  -- b.금월공제계 = b.상환+b.이자
							, 상태				= @상태
							, 비고				= @비고
							, 수정사원코드		= @NO_REGIST
							, 수정일자			= GETDATE()
		
					WHERE	관리번호			= @관리번호
					and		일련번호			= @일련번호
				END
		END
	
END


