-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.26
-- Description:	수금업로드 작업 상태

-- EXEC P_CollectionUploadWorkState_수금업로드작업상태 '201611'
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectionUploadWorkState_수금업로드작업상태]
@업적년월	AS VARCHAR(10) 

AS
BEGIN
 
	SET NOCOUNT ON;

	-- 유의사항
	SELECT  업적년월
	,		내용
	,		내용	AS old_내용
	FROM	SY_마감관리_수금업로드_유의사항
	WHERE	업적년월 = @업적년월

	-- 작업상태
	SELECT  업적년월
	,		CASE WHEN LEFT(보험사코드,4) = 'ISR1' THEN '생보' ELSE '손보' END AS 구분
	,		보험사코드
	,		담당자
	,		작업일자_10
	,		작업일자_20
	,		작업일자_25
	,		작업일자_최종
	,		비고
	
	FROM	SY_마감관리_수금업로드_현황

	WHERE	업적년월 = @업적년월
	
	ORDER BY LEFT(보험사코드,4), 담당자
	/*
	INSERT INTO SY_마감관리_수금업로드_유의사항
	VALUES ('201611','※유의사항 (AIG손보)
	AIG손보에서 보내오는 수금리스트에 있는 최종월이 정확치 않은 관계로.....(AIG전산미비)
	TAMS 수금리스트에 수금실적 업로드 후 ->보유계약조회/수정에서 최종월도를 재산출하고 있아오니
	수금리스트 최종월은 정확치 않으니...."보유계약조회/수정" OR AIG전산에서 확인하시기 바랍니다.
	※작업일정:25일자 -> 29일자 -> 29일 ~ 30일 (2일간)','ADMIN',GETDATE(),'ADMIN',GETDATE())
	*/

END



 
