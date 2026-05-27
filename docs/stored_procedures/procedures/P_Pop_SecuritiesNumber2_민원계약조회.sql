/*
 작성자 : 박지영
 작성일 : 2019.12.24
 DESC   : 민원등록시 대상계약조회...
 
 
ISR106	8004264430

 ISR102	DB생명	103015212
*/

-- select 사업단 from 사원마스터v (nolock) where 사원코드='M230527'
-- P_Pop_SecuritiesNumber2_민원계약조회 'ISR102','102536779 ', 'M430274'
-- P_Pop_SecuritiesNumber2_민원계약조회 'ISR102','103015212', 'M000008'

CREATE proc [dbo].[P_Pop_SecuritiesNumber2_민원계약조회]
 @보험사코드     VARCHAR(10) = ''
,@증권번호       VARCHAR(50) = ''
,@로그인사원코드 VARCHAR(10) = ''
AS

 SET NOCOUNT ON;

	DECLARE @권한코드 VARCHAR(10);

	SET @권한코드 = (SELECT 권한코드 FROM 사원마스터V WHERE 사원코드 = @로그인사원코드);  -- 00 : 전체
	SET @보험사코드 = ISNULL(@보험사코드,'');

	SELECT  C.사업단, C.사원명, A.보험사명, 보험사코드
			,증권번호
			,중분류 AS 보종코드
			,실보험료
			,최종납입회차
			,계약자명
			,주피보험자명
			,계약일자
			,계약상태
			,상품명

			,모집사원코드 AS 모집인사원코드
			,모집_사원명 AS 모집인사원명
			,C.사업단명 AS 모집인사업단
			,C.본부명 AS 모집인본부
			,C.지점명 AS 모집인지점
			,모집_휴대폰 AS 모집인연락처
			,C.입사일자 AS 모집인위촉일
			,C.퇴직일자 AS 모집인해촉일
			,C.입사일자 AS 모집인입사일자
			,C.퇴직일자 AS 모집인퇴직일자
			,C.본부장사번 AS 모집인본부장코드
			,D.사원명 AS 모집인본부장
			,C.지점장사번 AS 모집인지점장코드
			,E.사원명 AS 모집인지점장
			
			,수금사원코드 AS 수금인사원코드
			,수금_사원명 AS 수금인사원명
			,B.사업단명 AS 수금인사업단
			,B.본부명 AS 수금인본부
			,B.지점명 AS 수금인지점
			,B.입사일자 AS 수금인입사일자
			,B.퇴직일자 AS 수금인퇴직일자
			,B.입사일자 AS 수금인위촉일
			,B.퇴직일자 AS 수금인해촉일
			,BO.가입금액
	
	-- 2024.02.06 유정목 수정 : 보종코드, 중분류로 조회되도록 변경
	-- FROM	계약마스터V (NOLOCK) AS A
	FROM	계약마스터2V (NOLOCK) AS A
	LEFT JOIN 
			사원마스터V (NOLOCK) AS B 
	ON		A.수금사원코드 = B.사원코드
	LEFT JOIN 
			사원마스터V (NOLOCK) AS C
	ON		A.모집사원코드 = C.사원코드
	LEFT JOIN 
			사원마스터V (NOLOCK) AS D
	ON		C.본부장사번 = D.사원코드
	LEFT JOIN 
			사원마스터V (NOLOCK) AS E
	ON		C.지점장사번 = E.사원코드 
	LEFT OUTER JOIN (   -- 보증보험 관련 가입합계금액.
						SELECT 사원코드, SUM(가입금액) 가입금액 
						FROM 사원_FP입보관리 (NOLOCK) WHERE  심사상태 ='S02' 
						GROUP BY 사원코드 
					) AS BO 
	ON		A.모집사원코드 = BO.사원코드 
	WHERE	보험사코드 LIKE  @보험사코드 + '%'
	AND		증권번호 = @증권번호
	AND ((	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A'  -- 권한코드 00001(본사)면,  A = A
			ELSE C.사업단							-- 권한코드 본사아니면, C.사업단 = (SELECT 사업단 FROM 사원마스터V (NOLOCK) WHERE 사원코드=@로그인사원코드)
			END
	) = (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A' 
			ELSE (SELECT 사업단 FROM 사원마스터V (NOLOCK) WHERE 사원코드=@로그인사원코드)
			END
	) OR (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A'  -- 권한코드 00001(본사)면,  A = A
			ELSE B.사업단							-- 권한코드 본사아니면, C.사업단 = (SELECT 사업단 FROM 사원마스터V (NOLOCK) WHERE 사원코드=@로그인사원코드)
			END
	) = (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A' 
			ELSE (SELECT 사업단 FROM 사원마스터V (NOLOCK) WHERE 사원코드=@로그인사원코드)
			END
	))
	ORDER BY 계약일자 DESC

