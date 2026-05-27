 

CREATE PROC [dbo].[P_PayWithdrawDataCreationPgm_출금조회]
/*========================================================*/
-- 작성일	:	2016.04.20
-- 작성자	:	IC,kim
-- 설명		:	수수료 출금자료 생성 - 조회
-- 변경이력	:	
-- EXEC [P_PayWithdrawDataCreationPgm_출금조회] '0000000001', '201510', '', '0', '', ''
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)  = '',
 @ACCYYMM			AS	NVARCHAR(6)   = '',  -- 업적년월
 @ISRCORPCD			AS	NVARCHAR(10)  = '',  -- 원수사
 @PAYCHASU			AS	NVARCHAR(1)   = '',  -- 지급차수
 @CD_PAYTYPE		AS	NVARCHAR(10)  = '',  -- 지급성격  A:수수료, B:지사시상, C:FP시상, D:지역시상 , 본사시책, 기타..
 @CD_SENDTYPE		AS	NVARCHAR(10)  = ''   -- 송금형태  A:미송금, B:개별, C:일괄
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

  if (@점포코드 ='') set @점포코드='0000000001'

	--출금할 원수사별 총수수료 및 시상
	 select RD.SEQNO,BB.본부명,BB.지사명,BB.지점명,
	        RD.ACCYYMM,
			RD.CD_PAYTYPE,
			RD.YN_SEND,
			RD.CD_COMPANY,
			RD.ISRCORPCD,
			RD.PAYCHASU,
			RD.WIL_PAYMENT ,
			RD.PRE_OV_PAYMENT,
			RD.AFTER_OV_PAYMENT,
			BB.순서1
	   FROM IS_PREMIUM_WITHDRAW_ROWDATA		RD, 
	        F_ORG_TopDown_과거시점조직연동(@점포코드,@ACCYYMM) BB 
	  where RD.CD_COMPANY = BB.점포코드
	    and BB.회사코드 IS NOT NULL 
		--and @ACCYYMM between left(BB.시작일,6) and left(BB.종료일,6)
	    and RD.ACCYYMM = @ACCYYMM 
	    AND	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE RD.ISRCORPCD END)
		 =	(CASE WHEN @ISRCORPCD = '' OR @ISRCORPCD = '%' THEN '1' ELSE @ISRCORPCD END)
	    AND	(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE RD.CD_PAYTYPE END)
		 =	(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE @CD_PAYTYPE END)
	    AND	(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE RD.YN_SEND END)
		 =	(CASE WHEN @CD_SENDTYPE = '' OR @CD_SENDTYPE = '%' THEN '1' ELSE @CD_SENDTYPE END)
	    AND	RD.CD_COMPANY <> '0000000001'   -- 'AAAA' 회사전체	OOGA 		
	    AND	CASE WHEN @PAYCHASU = '0' THEN '1' ELSE RD.PAYCHASU END
		 =	CASE WHEN @PAYCHASU = '0' THEN '1' ELSE @PAYCHASU END

	ORDER BY BB.순서1, RD.ISRCORPCD;
	 
END	  

