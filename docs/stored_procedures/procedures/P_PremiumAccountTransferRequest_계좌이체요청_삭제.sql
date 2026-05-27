
 
CREATE PROC [dbo].[P_PremiumAccountTransferRequest_계좌이체요청_삭제]
/*========================================================*/
-- 작성일	:	2016.10.11
-- 작성자	:	BSPARK
-- 설명		:	FP수수료 계좌이체 요청 - 삭제
-- 변경이력	:	
-- EXEC P_PremiumAccountTransferRequest_계좌이체요청_삭제 '201605','0000000230'
/*========================================================*/
 @ACCYYMM		AS	NVARCHAR(6)
,@CD_BRANCH		AS	NVARCHAR(10) --지점
,@등록사원코드  as  nvarchar(10) -- 처리사원
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON;


   --마감여부 확인 

	if exists(
	            select 'x' from FI_TRANSFER_CLOSE where ACCYYMM = @ACCYYMM 
	                       and CD_BRANCH = @CD_BRANCH 
				           and YN_CLOSE ='T'
				   
				   )  -- 마감됨 
	begin

	  Raiserror('해당 점포의 FP수수료 계좌이체건이 마감 되었습니다! [전산실에 문의하세요]',16, 1, '', '', '')
	  return 

	end
	else begin

	        --삭제이력 등록 (임경숙차장 요청, 막약의 경우..자료)
				INSERT INTO FI_FPPREMIUM_TRANSFER_DELHIS
				(	ACCYYMM
				,	CD_DEPT
				,	NO_EMP
				,	NM_KORNAME
				,	ACCOUNTNUM
				,	BANKNAME
				,	DEPOSITOR
				,	TRANSFER_AMT
				,	BONSAHOLD_AMT
				,	PAY_AMOUNT
				,	SENDER_MEMO
				,	RECEIVE_MEMO
				,	YN_SEND
				,	ETC_REMARK
				,	NO_REGIST
				,   NO_MODIFY
				,	DT_REGIST
				)
				SELECT	a.ACCYYMM
				,		CD_DEPT
				,		NO_EMP
				,		NM_KORNAME
				,		ACCOUNTNUM
				,		BANKNAME
				,		DEPOSITOR
				,		TRANSFER_AMT
				,		BONSAHOLD_AMT
				,		PAY_AMOUNT
				,		SENDER_MEMO
				,		RECEIVE_MEMO
				,		YN_SEND
				,		ETC_REMARK
				,		@등록사원코드
				,		@등록사원코드
				,		GETDATE()
			
			 
				FROM	FI_FPPREMIUM_TRANSFER a
				 inner join F_ORG_TopDown_과거시점조직연동(@CD_BRANCH,@ACCYYMM) B ON a.CD_DEPT = B.점포코드
				 inner join FI_TRANSFER_CLOSE C on C.CD_BRANCH = a.CD_DEPT and C.ACCYYMM = @ACCYYMM  and   C.YN_CLOSE not in ('T')
				WHERE	a.ACCYYMM = @ACCYYMM
				 
				--AND		CD_DEPT = @CD_BRANCH

				--2016.11.29
				--계좌이체요청 레코드 삭제
				DELETE	a
				FROM	FI_FPPREMIUM_TRANSFER a
				   inner join F_ORG_TopDown_과거시점조직연동(@CD_BRANCH,@ACCYYMM) B ON a.CD_DEPT = B.점포코드
				   inner join FI_TRANSFER_CLOSE C on C.CD_BRANCH = a.CD_DEPT and C.ACCYYMM = @ACCYYMM  and   C.YN_CLOSE not in ('T')
				WHERE	a.ACCYYMM = @ACCYYMM
				--AND		CD_DEPT = @CD_BRANCH
				; 
     end
END 
