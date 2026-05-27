
 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.05.13
-- Description:	 수수료 기유지 금액 엑셀 업로드 - 조회

-- exec P_수수료기유지금액업로드 'C', '20151131'

-- =============================================
CREATE PROCEDURE [dbo].[P_수수료기유지금액업로드](
	 @구분	VARCHAR(1) = 'C'-- S=전월조회, C=체크항목
	,@마감월 varchar(8) = ''
	,@등록자  varchar(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE  @조회월		VARCHAR(6) =''
			,@n로그인사업단 varchar(10) = ''

	select @조회월 = LEFT(@마감월,6)

	SELECT	@n로그인사업단 = 사업단
	FROM	사원마스터V (nolock)
	WHERE	사원코드 = @등록자
	
	IF @n로그인사업단 = '0000004683' -- 메가에프
	BEGIN
		SELECT --결과
			 p.확인,p.마감월,p.수금사원코드 AS 사원코드
			 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.수금사원코드),'') AS 사원명
			,p.보험사코드
		
			,ISNULL((SELECT LTRIM(RTRIM(NM_CODE)) FROM SY_HRCODE (nolock)  
					  WHERE CD_CODE = p.보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'),'') AS 보험사명

			,p.증권번호,p.계약일자,p.상품명,p.보험료,p.환산보험료, ABS(p.지급회차) AS 지급회차,p.지급수수료

			,p.사업단장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.사업단장코드),'') AS 사업단장명
			,p.지사장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지사장코드),'') AS 지사장명
			,p.지점장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지점장코드),'') AS 지점장명
			,p.팀장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.팀장코드),'') AS 팀장명

			,p.사업단장수수료,p.지사장수수료,p.지점장수수료,p.팀장수수료, p.계약자명, p.상품종류, p.등록자
			,CASE WHEN p.확인 <> '정상' THEN 'E' ELSE 'C' END AS CHK
		FROM  (SELECT --확인값 체크
						 CASE WHEN @구분 = 'S'
									THEN '정상'
									ELSE  dbo.f_수수료기유지엑셀업로드항목체크(x.수금사원코드,x.사업단장코드,x.지사장코드,x.지점장코드,x.팀장코드,x.보험사코드,x.지급회차,x.계약일자,'')
				 END AS 확인
				,x.마감월,x.수금사원코드,x.보험사코드,x.증권번호,RTRIM(REPLACE(x.계약일자,'-','')) AS 계약일자,x.상품명,x.보험료,x.환산보험료,x.지급회차,x.지급수수료
				,x.사업단장코드,x.지사장코드,x.지점장코드,x.팀장코드
				,x.사업단장수수료,x.지사장수수료,x.지점장수수료,x.팀장수수료, isnull(x.계약자명,'') as 계약자명, isnull(x.상품종류,'') as 상품종류, x.등록자
		FROM    수수료기유지지급액업로드_메가에프 AS x (NOLOCK)
		WHERE	x.마감월 = @조회월
		) AS p
	END
	ELSE 
	BEGIN
		SELECT --결과
			 p.확인,p.마감월,p.수금사원코드 AS 사원코드
			 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.수금사원코드),'') AS 사원명
			,p.보험사코드
		
			,ISNULL((SELECT LTRIM(RTRIM(NM_CODE)) FROM SY_HRCODE (nolock)  
					  WHERE CD_CODE = p.보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'),'') AS 보험사명

			,p.증권번호,p.계약일자,p.상품명,p.보험료,p.환산보험료, ABS(p.지급회차) AS 지급회차,p.지급수수료

			,p.사업단장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.사업단장코드),'') AS 사업단장명
			,p.지사장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지사장코드),'') AS 지사장명
			,p.지점장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지점장코드),'') AS 지점장명
			,p.팀장코드
			,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.팀장코드),'') AS 팀장명

			,p.사업단장수수료,p.지사장수수료,p.지점장수수료,p.팀장수수료, p.계약자명, p.상품종류
			,p.계약상태,p.구분,p.비고
			, p.등록자
			,CASE WHEN p.확인 <> '정상' THEN 'E' ELSE 'C' END AS CHK
		FROM  (SELECT --확인값 체크
						 CASE WHEN @구분 = 'S'
									THEN '정상'
									ELSE  dbo.f_수수료기유지엑셀업로드항목체크(x.수금사원코드,x.사업단장코드,x.지사장코드,x.지점장코드,x.팀장코드,x.보험사코드,x.지급회차,x.계약일자,'')
						 END AS 확인
						,x.마감월,x.수금사원코드,x.보험사코드,x.증권번호,RTRIM(REPLACE(x.계약일자,'-','')) AS 계약일자,x.상품명,x.보험료,x.환산보험료,x.지급회차,x.지급수수료
						,x.사업단장코드,x.지사장코드,x.지점장코드,x.팀장코드
						,x.사업단장수수료,x.지사장수수료,x.지점장수수료,x.팀장수수료, isnull(x.계약자명,'') as 계약자명, isnull(x.상품종류,'') as 상품종류, x.등록자
						,x.계약상태,x.구분,x.비고
				FROM    수수료기유지지급액업로드 AS x (NOLOCK)
				WHERE	x.마감월 = @조회월
				AND     x.등록자 = @등록자) AS p
	END



	


END
