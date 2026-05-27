-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.03
-- Description:	생보신계약환수

-- EXEC P_NewContractReturnList_생보신계약환수 '0','0000000001','201611' 
-- =============================================
CREATE PROCEDURE [dbo].[P_NewContractReturnList_생보신계약환수]
  @TABINDEX		AS VARCHAR(1)  = ''
, @점포코드		AS VARCHAR(10) = ''
, @업적년월		AS VARCHAR(6)  = ''
, @보험사코드	AS VARCHAR(10) = ''
, @증권번호		AS VARCHAR(10) = ''
, @계약자명		AS VARCHAR(50) = ''
, @시작일자		AS VARCHAR(8)  = ''
, @종료일자		AS VARCHAR(8)  = ''

AS
BEGIN
	 
	SET NOCOUNT ON;

   IF @TABINDEX = '0'
   BEGIN
		--신계약
		SELECT	BR.본부			 
		,		BR.단축본부명		AS 본부명
		,		BR.지사
		,		BR.지사명 		 
		,		RD.CD_BRANCH_M		AS 지점
		,		BR.지점명

		,		RD.ACCYYMM			AS 업적년월
		,		RD.ISRCORPCD		AS 보험사코드
		,		RD.CONTACTNO		AS 증권번호
		,		RD.SEQNO
		
		,		RD.NO_EMP_M			AS 모집인사번			--모집인
		,		RD.NM_EMP_M			AS 모집인성명			--모집인
		
		,		RD.T01_F01			AS 모집사용인코드
		,		RD.T01_F02			AS 모집사용인명
		,		RD.T01_F03			AS 계약일자
		,		RD.T01_F04			AS 계약자
		,		RD.T01_F05			AS 피보험자
		,		RD.T01_F06			AS 상품명
		,		RD.T01_F07			AS 납입방법
		,		RD.T01_F08			AS 합계보험료
		,		RD.T01_F09			AS 월납기준보험료
		,		RD.T01_F10			AS 환산성적
		,		RD.T01_F11			AS 모집수당
		,		RD.T01_F12			AS 비월납수당
		,		RD.T01_F13			AS 선지급수당
		,		RD.T01_F14			AS 성과수수료
		,		RD.T01_F15			AS 미임차수수료
		,		RD.T01_F16			AS 기타수수료
		,		RD.T01_F17			AS 수수료합계
		,		RD.T01_F18			AS 비고

		FROM	AC_ROWRECORD_ISR100_TABLE01		RD
				INNER JOIN F_ORG_TopDown(@점포코드) BR ON RD.CD_BRANCH_M = BR.점포코드
			  
		WHERE	RD.ACCYYMM = @업적년월
		AND		RD.CONTACTNO LIKE @증권번호 + '%' 
		--생보전체, 손보전체
		AND		(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
																ELSE
																		CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																		THEN LEFT(RD.ISRCORPCD, 4)
																		ELSE RD.ISRCORPCD
																		END
																END) 
			=	(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
																ELSE
																		CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																		THEN LEFT(@보험사코드, 4)
																		ELSE @보험사코드
																		END
																END)

		AND		ISNULL(RD.T01_F04, '') LIKE @계약자명 + '%'

		AND		(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE RD.T01_F03 END ) 
			>=	(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE @시작일자 END ) 

		AND		(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE RD.T01_F03 END ) 
			<=	(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE @종료일자 END ) 

		ORDER BY BR.순서3
	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		--환수, 부활
		SELECT	BR.본부			 
		,		BR.단축본부명		AS 본부명
		,		BR.지사
		,		BR.지사명 		 
		,		RD.CD_BRANCH_M		AS 지점
		,		BR.지점명

		,		RD.ACCYYMM			AS 업적년월
		,		RD.ISRCORPCD		AS 보험사코드
		,		RD.CONTACTNO		AS 증권번호
		,		RD.SEQNO
		
		,		RD.NO_EMP_M			AS 모집인사번			--모집인
		,		RD.NM_EMP_M			AS 모집인성명			--모집인
		
		,		RD.T02_F01			AS 사용인코드
		,		RD.T02_F02			AS 사용인명
		,		RD.T02_F03			AS 계약일자
		,		RD.T02_F04			AS 계약자
		,		RD.T02_F05			AS 상품명
		,		RD.T02_F06			AS 납입방법
		,		RD.T02_F07			AS 최종월도
		,		RD.T02_F08			AS 납입회차
		,		RD.T02_F09			AS 보험료
		,		RD.T02_F10			AS 환산성적
		,		RD.T02_F11			AS 환수부활환산
		,		RD.T02_F12			AS 환수사유
		,		RD.T02_F13			AS 수당환수
		,		RD.T02_F14			AS 성적수당환수
		,		RD.T02_F15			AS 환수합계
		,		RD.T02_F16			AS 비고

		FROM	AC_ROWRECORD_ISR100_TABLE02		RD
				INNER JOIN F_ORG_TopDown(@점포코드) BR ON RD.CD_BRANCH_M = BR.점포코드

		WHERE	RD.ACCYYMM = @업적년월
 
		AND		RD.CONTACTNO LIKE @증권번호 + '%' 

		--생보전체, 손보전체
		AND		(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
																ELSE
																		CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																		THEN LEFT(RD.ISRCORPCD, 4)
																		ELSE RD.ISRCORPCD
																		END
																END) 
			=	(CASE WHEN @보험사코드 = '' OR @보험사코드 = '%'	THEN '1'
																ELSE
																		CASE WHEN @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200'
																		THEN LEFT(@보험사코드, 4)
																		ELSE @보험사코드
																		END
																END)

		AND		ISNULL(RD.T02_F04, '') LIKE @계약자명 + '%'

		AND		(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE RD.T02_F03 END ) 
			>=	(CASE WHEN @시작일자 = '' OR @시작일자 = '%' THEN '1' ELSE @시작일자 END ) 

		AND		(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE RD.T02_F03 END ) 
			<=	(CASE WHEN @종료일자 = '' OR @종료일자 = '%' THEN '1' ELSE @종료일자 END ) 

		ORDER BY BR.순서3
	END

END

