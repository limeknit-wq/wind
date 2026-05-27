









-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-05-02
-- Description: 경리회계 미환수관리 상환안내문리스트탭 조회

-- 
-- ==================================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_상환안내문리스트탭_조회]
@점포코드			AS VARCHAR(10)
,@사원코드			AS VARCHAR(10)
,@지급년월			AS VARCHAR(6)
,@발송일자시작		AS VARCHAR(8)
,@발송일자종료		AS VARCHAR(8)



AS
BEGIN
	
	SET NOCOUNT ON;

		BEGIN	
			SELECT
				0 AS 체크		, HU.본부			, HU.본부명		, HU.지점			, HU.지점명	
				, A.사원코드	, HU.사원명			, 일련번호		, 문서번호			, 지급년월
				, 귀속년도		, 정산기준년월		, 요청금액		, 상환기한			, 발송일자	   
				, 발송방식		, A.등록사원코드	, A.등록일자	, A.수정사원코드	, A.수정일자	 
				, 비고
			FROM Pay_미환수_상환안내문 A (nolock)
			INNER JOIN 사원마스터V HU ON A.사원코드 = HU.사원코드
			INNER JOIN F_ORG_TopDown(@점포코드) org on hu.직상점포코드	= org.점포코드 
			WHERE 발송일자 BETWEEN @발송일자시작 AND @발송일자종료
			  AND A.지급년월 = @지급년월
			  AND A.사원코드 LIKE ISNULL(@사원코드,'') + '%'
		END
	
    --P_경리회계_미환수관리_상환안내문_조회 ------------------------------//끝
END


