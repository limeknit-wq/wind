-- =============================================
-- Author:		김정기
-- Create date: 2020.02.11
-- Description:	계약현황_사업단_상세팝업

-- exec P_ContractDataListF_p01_계약현황_상세팝업'ISR103',N'4444444444'
-- exec P_ContractDataListF_p01_계약현황_상세팝업 N'ISR209',N'LA20202229547000'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractDataListF_p01_계약현황_상세팝업](
	@보험사코드	varchar(10) = ''
	,@증권번호	varchar(50) = ''
)
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.모집사원코드
			,B.사원명 AS 모집사원명
			,A.수금사원코드
			,C.사원명 AS 수금사원명
			,A.계약자구분
			,'' AS 계약자성별
			,A.계약자
			,A.계약자주민번호
			,A.계약자전화번호
			,A.계약자휴대폰
			,A.계약자우편번호
			,A.계약자집주소
			,A.계약자집상세주소
			,A.계약자이메일
			,A.피보험자구분
			,'' AS 피보험자성별
			,A.피보험자
			,A.피보험자주민번호
			,A.피보험자전화번호
			,A.피보험자휴대폰
			,A.피보험자우편번호
			,A.피보험자집주소
			,A.피보험자집상세주소
			,A.피보험자이메일
			,A.상품코드
			,A.상품명
			,A.상품종류
			,A.보종코드
			,A.증권번호
			,A.계약일자
			,A.계약상태
			,A.납입구분
			,A.납입기간
			,A.납입방법
			,A.납입회차
			,A.개시일자
			,A.만기일자
			,A.초회납일
			,A.수금방법
			,A.이체일자
			,A.납입보험료
			,A.환산보험료
			,A.본인가족여부
			,0 AS 최초보험료
			,A.지역
			,A.비고
			,A.보험만기
			,A.보험만기구분
			,ISNULL(B.사업단명,'') +' > '+ISNULL(B.본부명,'')+' > '+ISNULL(B.지점명,'')+' > ' +ISNULL(B.센터명,'')+' > ' +ISNULL(B.팀명,'') AS 모집사원소속
			,ISNULL(C.사업단명,'') +' > '+ISNULL(C.본부명,'')+' > '+ISNULL(C.지점명,'')+' > ' +ISNULL(C.센터명,'')+' > ' +ISNULL(C.팀명,'') AS 수금사원소속
			,A.제휴사 AS 보험사코드
	FROM	계약마스터_GA AS A
	LEFT OUTER JOIN
			사원마스터V AS B
	ON		A.모집사원코드 = B.사원코드
	LEFT OUTER JOIN
			사원마스터V AS C
	ON		A.수금사원코드 = C.사원코드
	WHERE	A.제휴사 = @보험사코드
	AND		A.증권번호 = @증권번호

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
