




-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-04-10
-- Description: W-Challenge 도전현황 메인조회
-- exec P_Promotion_Wchallenge도전현황_조회 '0000000001','201905','F','','','',''
-- ==================================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge도전현황_조회]
@점포코드				AS VARCHAR(10)
,@도전년월				AS VARCHAR(6)
,@조회조건포함여부		AS VARCHAR(1)	--T:도전일자 검색포함,F:도전일자 검색미포함(=전체조회)
,@멘토사번				AS VARCHAR(10)
,@멘토명				AS VARCHAR(40)
,@멘티사번				AS VARCHAR(10)
,@멘티명				AS VARCHAR(40)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			IF @조회조건포함여부 = 'T'
			BEGIN
				SELECT
					W.최종집계년월 업적년월		,HU.본부			, HU.본부명				, HU.지점			, HU.지점명			
					, W.모집사원코드 사원코드	, HU.사원명			, 도전일자				, W.도전부문		, W.누적성공주차	
					, W3.구분					, W.청약철회반송	, W.유지율2_6응당		, W.유지율2_7확정	, W.유지율2_13확정	
					, W.최종평가				, W.수정사원코드	, W.수정일자
				INTO #Promotion_w_평가현황_임시T
				FROM Promotion_w_평가현황 W
				LEFT OUTER JOIN Promotion_w_예외사항 W3			ON W.모집사원코드	= W3.사원코드
				LEFT OUTER JOIN 사원마스터V HU					ON W.모집사원코드	= HU.사원코드
				LEFT OUTER JOIN F_ORG_TopDown(@점포코드) gr		ON HU.직상점포코드	= gr.점포코드
				WHERE	LEFT(W.도전일자,6) = @도전년월
					AND HU.사원코드		LIKE ISNULL(@멘토사번,'') + '%'	--MENTOR
					AND W.모집사원코드	LIKE ISNULL(@멘티사번,'') + '%'	--MENTEE
					AND W.최종평가 = 'Y'								--wchallenge 평가현황에서 최종평가 된 경우

				--결과 출력
				SELECT * FROM #Promotion_w_평가현황_임시T
				
			END
			
			IF @조회조건포함여부 = 'F'
			BEGIN
				SELECT
					W.최종집계년월 업적년월		,HU.본부			, HU.본부명				, HU.지점			, HU.지점명			
					, W.모집사원코드 사원코드	, HU.사원명			, 도전일자				, W.도전부문		, W.누적성공주차	
					, W3.구분					, W.청약철회반송	, W.유지율2_6응당		, W.유지율2_7확정	, W.유지율2_13확정	
					, W.최종평가				, W.수정사원코드	, W.수정일자
				INTO #Promotion_w_평가현황_임시F
				FROM Promotion_w_평가현황 W
				LEFT OUTER JOIN Promotion_w_예외사항 W3			ON W.모집사원코드	= W3.사원코드
				LEFT OUTER JOIN 사원마스터V HU					ON W.모집사원코드	= HU.사원코드
				LEFT OUTER JOIN F_ORG_TopDown(@점포코드) gr		ON HU.직상점포코드	= gr.점포코드
				WHERE	HU.사원코드		LIKE ISNULL(@멘토사번,'') + '%'	--MENTOR
					AND W.모집사원코드	LIKE ISNULL(@멘티사번,'') + '%'	--MENTEE
					AND W.최종평가 = 'Y'								--wchallenge 평가현황에서 최종평가 된 경우
				ORDER BY 본부, 지점, W.모집사원코드, 도전일자

				--결과 출력
				SELECT * FROM #Promotion_w_평가현황_임시F
			END
		END
	
    --W-Challenge 도전현황 메인조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


