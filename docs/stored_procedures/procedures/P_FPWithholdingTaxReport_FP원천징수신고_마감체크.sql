-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.12
-- Description:	원천징수신고 마감체크

-- EXEC P_FPWithholdingTaxReport_FP원천징수신고_마감체크 '201612','0000000286'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithholdingTaxReport_FP원천징수신고_마감체크]
@업적년월	AS VARCHAR(6)
, @점포코드	AS VARCHAR(10)


AS
BEGIN
	 
	SET NOCOUNT ON;

	--계좌이체요청 마감상태
	--IF @GB_INDEX = '1'
	--BEGIN
	
	
	create table #tmp( 
	  YN_CLOSE_BANK        varchar(1), 
	  YN_CLOSE_WONCHUN     varchar(1)
    )
	 
		IF EXISTS	(	
					SELECT	1
					FROM	FI_TRANSFER_CLOSE
					WHERE	ACCYYMM		= @업적년월		
					AND		CD_BRANCH	= @점포코드
					)
			BEGIN
			    insert into #tmp(YN_CLOSE_BANK)
				SELECT	YN_CLOSE
				FROM	FI_TRANSFER_CLOSE
				WHERE	ACCYYMM		= @업적년월		
				AND		CD_BRANCH	= @점포코드
				;
			END
		ELSE
			BEGIN
				--등록된 레코드가 없는 경우 미마감상태로 설정
				insert into #tmp(YN_CLOSE_BANK)
				SELECT	'F'		AS YN_CLOSE
				;
			END 
			 
	--END

	--FP원천징수신고 마감상태
	--IF @GB_INDEX = '2'
	--BEGIN
		IF EXISTS	(	
					SELECT	1
					FROM	FI_WITHHOLDING_CLOSE
					WHERE	ACCYYMM		= @업적년월		
					AND		CD_BRANCH	= @점포코드
					)
			BEGIN
			    insert into #tmp(YN_CLOSE_WONCHUN)
				SELECT	YN_CLOSE AS YN_CLOSE2
				FROM	FI_WITHHOLDING_CLOSE
				WHERE	ACCYYMM		= @업적년월		
				AND		CD_BRANCH	= @점포코드
				;
			END
		ELSE
			BEGIN
				--등록된 레코드가 없는 경우 마감상태로 설정
				 insert into #tmp(YN_CLOSE_WONCHUN)
				SELECT	'T'		AS YN_CLOSE2
				;
			END 
	 
	   select max(YN_CLOSE_BANK) YN_CLOSE_BANK, max(YN_CLOSE_WONCHUN) YN_CLOSE_WONCHUN from #tmp
END

