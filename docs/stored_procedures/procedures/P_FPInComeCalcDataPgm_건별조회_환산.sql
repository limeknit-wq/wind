

/**********************************************************************************
                  지급수수료 지급정산 대상자료 추출 작업

  -1.사용하는 화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
                     화면에서 해당 보험사 선택후 자료 생성시 사용되는 SP.

  -2.내용    : 수입원장을 기준으로 => 지급수수료 계산시 사용되는 기준 정산자료 생성.
  -3.테이블  :  Pay_증권번호별_환산기초 : 지급수수료 기초자료
			    Pay_증권번호별_환산성적 : 정산성적 기초자료

  -4.참고사항	: 
      -1.사용화면 : FPInComeCalcDataPgm (FP수수료 정산자료(본사))
	  -2.본부코드 : 전체 집계 없음.(본부별 / 보험사별 집계해야 함)

  -5.생성자  : 2017.07.27 백성흠

-- 1.환산기초 생성 PROC : EXEC P_FPInComeCalcDataPgm_동양생명_건별생성_환산 '201704', '0000000001', 'ISR103', '환산','ADMIN'
-- Drop Proc P_FPInComeCalcDataPgm_동양생명_건별생성_환산
-- EXEC P_FPInComeCalcDataPgm_건별생성_환산 '201710', '0000000001', '', '환산','ADMIN'
-- EXEC P_FPInComeCalcDataPgm_건별조회_환산 '201801','0000000017','','','19000101','20180305','0','36','',''
 **********************************************************************************/
 
CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_건별조회_환산] (
 @업적년월       VARCHAR(8)  = '',
 @점포코드   	 VARCHAR(10) = '',  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)/직영-지점2채널(0000001465)... (※본부(0000000001)전체 집계 없음)
 @보험사코드     VARCHAR(10) = '',
 @증권번호       VARCHAR(20) = '',
 @계약시작일자   VARCHAR(8)  = '',
 @계약종료일자   VARCHAR(8)  = '',
 @시작회차		 VARCHAR(8)  = '',
 @종료회차		 VARCHAR(8)  = '',
 @보종코드		 VARCHAR(8)  = '',
 @사원코드	     VARCHAR(10) = '',
 @조회구분	     VARCHAR(50) = ''
)

AS
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET NOCOUNT ON;


	IF @조회구분 = '전체'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드

			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND ISNULL(A.계약일자,'') >= @계약시작일자
		AND ISNULL(A.계약일자,'') <= @계약종료일자
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '오류전체'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND (ISNULL(A.계약일자,'') = '' OR  ISNULL(A.지급타입,'') = '' OR ISNULL(E.증권번호,'') = '' OR ISNULL(A.보종코드,'') = '' OR ISNULL(A.계약일자,'') = '' OR ISNULL(A.상품명,'') = '')
		AND A.계약상태 NOT IN ('C13','CAR')
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '지급타입없음'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'지급타입없음' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND ISNULL(A.지급타입,'') = ''
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '보유계약없음'
	BEGIN

		SELECT 보험사코드, 증권번호
		INTO #계약마스터
		FROM 계약마스터
		WHERE CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(보험사코드,4)
							 ELSE 보험사코드 END

		update a
		set 증권번호 = replace(증권번호,'-','')
		from #계약마스터 a

		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'보유계약없음' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN #계약마스터 E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND ISNULL(E.증권번호,'') = ''
		AND A.계약상태 NOT IN ('C13','CAR')
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '상품보종없음'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'상품보종없음' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND ISNULL(A.보종코드,'') IN ('','없음')
		AND A.계약상태 NOT IN ('C13','CAR')
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '계약일자없음'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'계약일자없음' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		--AND 계약일자 >= @계약시작일자
		--AND 계약일자 <= @계약종료일자
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND ISNULL(A.계약일자,'') = ''
		AND A.계약상태 NOT IN ('C13','CAR')
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END
	ELSE IF @조회구분 = '상품명없음'
	BEGIN
		SELECT D.본부명, D.지사명, D.지점명, D.팀명, A.업적년월,A.직상점포코드,A.보험사코드,A.증권번호,A.사원코드,C.사원명,A.납입회차,A.계약상태,A.상품종류
			  ,A.자동차상세구분,A.납입방법,A.SEQ
			  ,A.보유계약상태
			  ,A.계약상태명,A.보험사계약상태,A.보험사계약상세상태,A.보험사납입방법
			  ,A.도래회차
			  ,A.원도래회차
			  ,A.연체회차,A.미유지회차
			  ,A.종납회차,A.종납월,A.환수월도
			  ,A.계약일자,A.원계약일자,A.원계약청약일자,A.상품구분,A.상품명,A.보종코드,A.지급타입,A.계약자,A.피보험자,A.보험료
			  ,A.수입수수료계
			  ,ISNULL(A.환산보험료,0) AS 환산보험료,ISNULL(A.초년도환산보험료,0) AS 초년도환산보험료
			  ,A.최종납입일,A.연체여부,A.K율,A.K성적,ISNULL(A.정산성적,0) AS 정산성적 ,A.성과율,A.지급율,A.환수율,A.초회유지수수료,A.성과수수료,A.부활수수료,A.환수수수료,A.선지급수수료,isnull(A.지급수수료계,0) 지급수수료계
			  ,CASE WHEN ISNULL(A.정산대상여부,'N') = 'Y' THEN '1' ELSE '0' END 정산대상여부,A.마감여부,A.본부코드,A.지사코드,A.지점코드,A.팀코드,A.모집사원,A.수금사원,A.자료구분,A.용도구분,A.수정자,A.수정일자,A.등록자,A.시스템일자
			  ,A.팀장코드,F.사원명 AS 팀장명, A.팀장OR율,A.팀장수수료
			  ,'상품명없음' AS 오류결과
		FROM Pay_증권번호별_환산기초 A (NOLOCK)
			inner join 사원마스터_시점별V c (nolock) on a.사원코드 = c.사원코드 and @업적년월 between c.시작년월 and c.종료년월
			inner join F_ORG_TopDown(@점포코드) d on c.직상점포코드 = d.점포코드
			LEFT OUTER JOIN 계약마스터V E (NOLOCK) ON A.증권번호 = E.증권번호 AND A.보험사코드 = E.보험사코드
			LEFT OUTER JOIN 사원마스터V F (NOLOCK) ON A.팀장코드 = F.사원코드
		WHERE 업적년월 = @업적년월
		AND 납입회차 >= @시작회차
		AND 납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND isnull(A.보종코드,'') like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND ISNULL(A.상품명,'') = ''
		AND A.계약상태 NOT IN ('C13','CAR')
		ORDER BY D.본부명, D.지사명, D.지점명, D.팀명, A.사원코드, A.보험사코드, A.증권번호
	END

-----------------------------------------------------------------------------//끝


