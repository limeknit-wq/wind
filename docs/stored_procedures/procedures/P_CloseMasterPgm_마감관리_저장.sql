-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.30
-- Description:	마감관리 저장

-- S.H.J 2016.11.08 인사관리 마감 추가
-- =============================================
CREATE PROCEDURE [dbo].[P_CloseMasterPgm_마감관리_저장]
@TAB_ID			AS NVARCHAR(20) 
, @MOD			AS NVARCHAR(2) 
, @ACCYYMM		AS NVARCHAR(6)
, @CD_DEPT		AS NVARCHAR(10)
, @YN_CLOSE		AS NVARCHAR(1)

, @GBN			AS NVARCHAR(10) -- S.H.J 2016.11.08 인사관리 마감 구분값
, @DATE_S		AS NVARCHAR(8)  -- S.H.J 2016.11.08 인사관리 마감 마감적용일자

, @등록사원코드	AS NVARCHAR(10)
 
AS
BEGIN
	

	SET NOCOUNT ON;
	declare @MSG varchar(300)

	/************************************************************************************************************************************************************************************
	 tabpage1. FP수수료 계좌이체신청 마감
	*************************************************************************************************************************************************************************************/
	IF @TAB_ID = 'tabpage1'  
	BEGIN
		IF @MOD = 'IU'
		BEGIN

		    
			if exists( select 1 from 마감마스터  where 업적년월 = @ACCYYMM and isnull(송금마감,'F') = 'T' ) 
			   begin
					SET @MSG = '[' + @ACCYYMM +  '] 년월의 계좌이체작업이 마감 되었습니다. ';

					RAISERROR(@MSG,16,-1)
					RETURN

			   end

		     -- 계좌이체관련 사항 처리...
             update a 
			    set 송금마감 = @YN_CLOSE,
				    송금마감등록자 = isnull(송금마감등록자,@등록사원코드),
					송금마감등록일자 = isnull(송금마감등록일자,getdate()),
					송금마감수정자 = @등록사원코드,
					송금마감수정일자 = getdate()
		       from 수수료마감 a
			   where 업적월 = @ACCYYMM
			     and 점포코드 = @CD_DEPT
			
				 
		     -- 계좌이체 항목 리스트 끌고와서 반영해주기.
			 if @YN_CLOSE = 'Y' -- 마감처리
			 begin

			  -- select * from Pay_수수료계좌이체 

						delete a
						  from Pay_수수료계좌이체 a
						  inner join F_ORG_TopDown(@CD_DEPT) b on a.지사 = b.점포코드 
						 -- inner join 수수료마감 d on d.업적월 = @업적년월 and  b.지사 = d.점포코드 and isnull(d.송금마감,'N') = 'N' -- 지사별 계좌이체 송금마감 체크...
						 where 업적년월 = @ACCYYMM 
		    
					   -- select * from 사원_계좌정보 c where 사원코드 ='170869' and 시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )

						 insert into Pay_수수료계좌이체(업적년월, 사원코드, 본부, 지사, 지점, 주민번호, 은행코드, 계좌번호, 예금주, 실지급액,등록사원코드,수정사원코드)
						 select 업적년월, a.사원코드, b.본부, b.지사, b.지점, b.주민번호, c.은행코드 ,c.계좌번호 , c.예금주, a.실지급액, @등록사원코드, @등록사원코드
						  from 수수료집계_사원v a 
							inner join 사원마스터v b(nolock) on a.사원코드 = b.사원코드    
							left outer join 사원_계좌정보 c(nolock) on a.사원코드 = c.사원코드 and 계좌구분 ='01' and 시작일자 = ( select max(시작일자) from 사원_계좌정보 where 사원코드 = c.사원코드 )
							inner join 수수료마감 d(nolock) on d.업적월 = @ACCYYMM and  b.지사 = d.점포코드 and isnull(d.본사마감,'N') ='Y' and isnull(d.송금마감,'N') = 'Y' -- 지사별 계좌이체 마감 체크...
							inner join F_ORG_TopDown(@CD_DEPT) e on e.점포코드 = b.직상점포코드 
						  where 업적년월 = @ACCYYMM
							and a.실지급액 > 0 

						-- 보류자 처리
						  update a set 본사보류 = '1'
						   from Pay_수수료계좌이체 a
						  inner join Pay_보류자관리 b on a.사원코드 = b.사원코드 and convert(varchar(8),getdate(),112) between 보류시작일 and 보류종료일 and b.보류여부 ='T'
						 where 업적년월 = @ACCYYMM
						  --	select * from Pay_보류자관리 


			 end
			 if @YN_CLOSE = 'N' -- 마감전 처리... 
             begin
			   		delete a
					  from Pay_수수료계좌이체 a
					  inner join F_ORG_TopDown(@CD_DEPT) b on a.지사 = b.점포코드 
					  --inner join 수수료마감 d on d.업적월 = @업적년월 and  b.지사 = d.점포코드 and isnull(d.송금마감,'N') = 'N' -- 지사별 계좌이체 송금마감 체크...
					 where 업적년월 = @ACCYYMM 

			 end

			 

		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM FI_TRANSFER_CLOSE
			WHERE	ACCYYMM		= @ACCYYMM
			AND		CD_BRANCH	= @CD_DEPT
		END
	END

	/************************************************************************************************************************************************************************************
	 tabpage2. FP원천징수신고마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage2'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			
			if exists( select 1 from 마감마스터  where 업적년월 = @ACCYYMM and isnull(사업소득신고마감,'F') = 'T' ) 
			   begin
					SET @MSG = '[' + @ACCYYMM +  '] 년월의 사업소득신고가 마감 되었습니다. ';

					RAISERROR(@MSG,16,-1)
					RETURN

			   end

		     -- 사업소득마감 관련 사항 처리...점포별...
             update a 
			    set 사업소득마감         = @YN_CLOSE, 
					사업소득마감수정자   = @등록사원코드,
					사업소득마감수정일자 = getdate()
		       from 수수료마감 a
			   where 업적월 = @ACCYYMM
			     and 점포코드 = @CD_DEPT
			
				 
		     -- 사업소득 자료 넘겨주기...
			 if @YN_CLOSE = 'Y' -- 마감처리
			 begin		
			   	 -- 새로 등록... 
			     exec P_Pay_사업소득신고_점포별 @ACCYYMM,@CD_DEPT,@등록사원코드

			 end
			 if @YN_CLOSE = 'N' -- 마감전 처리... 
             begin			   		
				-- 해당 업적년의 사업소득신고 내역 삭제
				delete a from Pay_사업소득신고 a
				  inner join 사원마스터v b on a.사원코드 = b.사원코드 
				  inner join F_ORG_TopDown(@CD_DEPT) e on e.점포코드 = b.직상점포코드 
				 where 업적년월 = @ACCYYMM 

			 end
			 
        END
	END

	/************************************************************************************************************************************************************************************
	  tabpage3. 원천징수환급금 신청 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage3'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	FI_RETURNTAX_CLOSE
							WHERE	ACCYYYY	= @ACCYYMM
							AND		CD_BRANCH = @CD_DEPT
							)
				INSERT INTO	FI_RETURNTAX_CLOSE
							( ACCYYYY
							, CD_BRANCH
							, YN_CLOSE
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @CD_DEPT
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	FI_RETURNTAX_CLOSE

				SET		YN_CLOSE	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	ACCYYYY		= @ACCYYMM
				AND		CD_BRANCH	= @CD_DEPT
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM FI_RETURNTAX_CLOSE
			WHERE	ACCYYYY		= @ACCYYMM
			AND		CD_BRANCH	= @CD_DEPT
		END
	END
	
	/************************************************************************************************************************************************************************************
	 tabpage4. FP원천징수용신고현황마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage4'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	IS_MONTH_CLOSED
							WHERE	ACCYYMM	= @ACCYYMM
							)
				INSERT INTO	IS_MONTH_CLOSED
							( ACCYYMM
							, CLOSE_YN
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	IS_MONTH_CLOSED

				SET		CLOSE_YN	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	ACCYYMM		= @ACCYYMM
				 
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM IS_MONTH_CLOSED
			WHERE	ACCYYMM		= @ACCYYMM
		END
	END

	/************************************************************************************************************************************************************************************
	 tabpage5. 사업계획등록마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'BUSINESS'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	DV_BUSINESS_PLAN_CLOSE
							WHERE	BIZ_YYYY	= @ACCYYMM
							AND		CD_DIVISION = @CD_DEPT
							)
				INSERT INTO	DV_BUSINESS_PLAN_CLOSE
							( BIZ_YYYY
							, CD_DIVISION
							, YN_CLOSE
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @CD_DEPT
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	DV_BUSINESS_PLAN_CLOSE

				SET		YN_CLOSE	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	BIZ_YYYY	= @ACCYYMM
				AND		CD_DIVISION	= @CD_DEPT
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM DV_BUSINESS_PLAN_CLOSE
			WHERE	BIZ_YYYY		= @ACCYYMM
			AND		CD_DIVISION		= @CD_DEPT
		END
	END

	/************************************************************************************************************************************************************************************
	 tabpage6. 본사종합분석 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage6'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	FS_SYNTHESIZE_ANALYSIS_CLOSE
							WHERE	ACCYYMM	= @ACCYYMM
							AND		CD_BRANCH = @CD_DEPT
							)
				INSERT INTO	FS_SYNTHESIZE_ANALYSIS_CLOSE
							( ACCYYMM
							, CD_BRANCH
							, YN_CLOSE
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @CD_DEPT
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	FS_SYNTHESIZE_ANALYSIS_CLOSE

				SET		YN_CLOSE	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	ACCYYMM		= @ACCYYMM
				AND		CD_BRANCH	= @CD_DEPT
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM FS_SYNTHESIZE_ANALYSIS_CLOSE
			WHERE	ACCYYMM		= @ACCYYMM
			AND		CD_BRANCH	= @CD_DEPT
		END
	END

	/************************************************************************************************************************************************************************************
	 tabpage7. 분할지급자료생성마감 마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage7'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	BR_DIVIEDPAY_CLOSE
							WHERE	PAY_YYMM	= @ACCYYMM
							)
				INSERT INTO	BR_DIVIEDPAY_CLOSE
							( PAY_YYMM
							, CLOSE_YN
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	BR_DIVIEDPAY_CLOSE

				SET		CLOSE_YN	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	PAY_YYMM	= @ACCYYMM
				 
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM BR_DIVIEDPAY_CLOSE
			WHERE	PAY_YYMM		= @ACCYYMM
		END
	END

	/************************************************************************************************************************************************************************************
	 tabpage8. 내근직급여마감
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'tabpage8'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	FI_EMPLOYEE_SALARY_CLOSE
							WHERE	PAY_YYMM	= @ACCYYMM
							)
				INSERT INTO	FI_EMPLOYEE_SALARY_CLOSE
							( PAY_YYMM
							, CLOSE_YN
							, NO_REGIST
							, DT_REGIST
							, NO_MODIFY
							, DT_MODIFY
							)
				VALUES		( @ACCYYMM
							, @YN_CLOSE
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)
			ELSE
				UPDATE	FI_EMPLOYEE_SALARY_CLOSE

				SET		CLOSE_YN	= @YN_CLOSE
				,		NO_MODIFY	= @등록사원코드
				,		DT_MODIFY	= GETDATE()
				WHERE	PAY_YYMM	= @ACCYYMM
				 
		END
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM FI_EMPLOYEE_SALARY_CLOSE
			WHERE	PAY_YYMM		= @ACCYYMM
		END
	END

	/************************************************************************************************************************************************************************************
	 insaClose. 2016.11.08 인사관리 마감 추가
	*************************************************************************************************************************************************************************************/

	ELSE IF @TAB_ID = 'insaClose'
	BEGIN
		IF @MOD = 'IU'
		BEGIN
			IF NOT EXISTS	(
							SELECT	1
							FROM	SY_마감관리
							WHERE	업적년월	= @ACCYYMM
							AND		구분		= @GBN
						 
							)

				INSERT INTO SY_마감관리
						( 업적년월
						, 구분
						, 마감적용일자
						, 마감여부
						, 등록사원코드
						, 등록일자  
						)
				VALUES	(	@ACCYYMM
						,	@GBN
						,	@DATE_S
						,	@YN_CLOSE
						,	@등록사원코드
						,	GETDATE()   
						)
			ELSE
				UPDATE	SY_마감관리
				SET		마감여부		= @YN_CLOSE
				,		마감적용일자	= @DATE_S
				,		등록사원코드	= @등록사원코드
				,		등록일자		= GETDATE()
				WHERE	업적년월		= @ACCYYMM
				AND		구분			= @GBN
				 
		END
		
		ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM SY_마감관리
			WHERE		업적년월		= @ACCYYMM
			AND			구분			= @GBN
		END
	END


END

