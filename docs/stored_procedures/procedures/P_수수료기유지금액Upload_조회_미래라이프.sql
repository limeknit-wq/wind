
-- =============================================
-- Author: 임준용
-- Create date: 2023-11-16
-- Description:	 수수료 기유지 금액 엑셀 업로드 - 조회
-- 미래라이프 전용

-- P_수수료기유지금액Upload_조회_미래라이프 'C','202310','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload_조회_미래라이프](
	 @구분	VARCHAR(1) = ''-- S=전월조회, C=체크항목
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
	
    --결과
	SELECT p.확인,p.수수료구분,p.수수료명,p.마감월,p.수금사원코드 AS 사원코드
            ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.수금사원코드),'') AS 사원명
            ,p.보험사코드

            ,ISNULL((SELECT LTRIM(RTRIM(NM_CODE)) FROM SY_HRCODE (nolock)  
                        WHERE CD_CODE = p.보험사코드 AND CL_CODE = 'IS01' AND CD_CODE <> '*'),'') AS 보험사명

            ,p.증권번호,p.계약일자,p.상품명,p.보험료,p.환산보험료, ABS(p.지급회차) AS 지급회차,p.지급수수료

            ,p.사업단장코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.사업단장코드),'') AS 사업단장명
            ,p.지사장코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지사장코드),'') AS 지사장명
            ,p.이사코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.이사코드),'') AS 이사명
            ,p.본부장코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.본부장코드),'') AS 본부장명
            ,p.지점장A코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지점장A코드),'') AS 지점장A명
            ,p.지점장코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.지점장코드),'') AS 지점장명
            ,p.팀장A코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.팀장A코드),'') AS 팀장A명
            ,p.팀장코드 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.팀장코드),'') AS 팀장명

            ,p.추가수수료코드1 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드1),'') AS 추가수수료명1
            ,p.추가수수료코드2 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드2),'') AS 추가수수료명2
            ,p.추가수수료코드3 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드3),'') AS 추가수수료명3
            ,p.추가수수료코드4 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드4),'') AS 추가수수료명4
            ,p.추가수수료코드5 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드5),'') AS 추가수수료명5
            ,p.추가수수료코드6 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드6),'') AS 추가수수료명6
            ,p.추가수수료코드7 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드7),'') AS 추가수수료명7
            ,p.추가수수료코드8 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드8),'') AS 추가수수료명8
            ,p.추가수수료코드9 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드9),'') AS 추가수수료명9
            ,p.추가수수료코드10 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드10),'') AS 추가수수료명10
            ,p.추가수수료코드11 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드11),'') AS 추가수수료명11
            ,p.추가수수료코드12 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드12),'') AS 추가수수료명12
            ,p.추가수수료코드13 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드13),'') AS 추가수수료명13
            ,p.추가수수료코드14 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드14),'') AS 추가수수료명14
            ,p.추가수수료코드15 ,ISNULL((SELECT 사원명 FROM 사원마스터 (nolock) WHERE 사원코드 = p.추가수수료코드15),'') AS 추가수수료명15

            ,p.사업단장수수료,p.지사장수수료,p.이사수수료,p.본부장수수료,p.지점장A수수료,p.지점장수수료,p.팀장A수수료,p.팀장수수료
            ,p.추가수수료1,p.추가수수료2,p.추가수수료3,p.추가수수료4,p.추가수수료5
            ,p.추가수수료6,p.추가수수료7,p.추가수수료8,p.추가수수료9,p.추가수수료10
            ,p.추가수수료11,p.추가수수료12,p.추가수수료13,p.추가수수료14,p.추가수수료15
            
            , p.계약자명, p.상품종류
            ,p.계약상태,p.구분,p.비고
            , p.등록자
            ,CASE WHEN p.확인 <> '정상' THEN 'E' ELSE 'C' END AS CHK
    FROM  (
        SELECT  --확인값 체크
                CASE WHEN @구분 = 'S'
                    THEN '정상'
                    ELSE  dbo.f_수수료기유지엑셀업로드항목체크(x.수금사원코드,x.사업단장코드,x.지사장코드,x.지점장코드,x.팀장코드,x.보험사코드,x.지급회차,x.계약일자,'')
                END AS 확인
                ,x.마감월,x.수수료구분,x.수수료명,x.수금사원코드,x.보험사코드,x.증권번호
                ,RTRIM(REPLACE(x.계약일자,'-','')) AS 계약일자
                ,x.상품명,x.보험료,x.환산보험료,x.지급회차,x.지급수수료
                ,x.사업단장코드,x.지사장코드,x.이사코드,x.본부장코드,x.지점장A코드,x.지점장코드,x.팀장A코드,x.팀장코드
                ,x.추가수수료코드1,x.추가수수료코드2,x.추가수수료코드3,x.추가수수료코드4,x.추가수수료코드5
                ,x.추가수수료코드6,x.추가수수료코드7,x.추가수수료코드8,x.추가수수료코드9,x.추가수수료코드10
                ,x.추가수수료코드11,x.추가수수료코드12,x.추가수수료코드13,x.추가수수료코드14,x.추가수수료코드15
                
                ,x.사업단장수수료,x.지사장수수료,x.이사수수료,x.본부장수수료,x.지점장A수수료,x.지점장수수료,x.팀장A수수료,x.팀장수수료
                ,x.추가수수료1,x.추가수수료2,x.추가수수료3,x.추가수수료4,x.추가수수료5
                ,x.추가수수료6,x.추가수수료7,x.추가수수료8,x.추가수수료9,x.추가수수료10
                ,x.추가수수료11,x.추가수수료12,x.추가수수료13,x.추가수수료14,x.추가수수료15

                , isnull(x.계약자명,'') as 계약자명
                , isnull(x.상품종류,'') as 상품종류
                , x.등록자
                ,x.계약상태,x.구분,x.비고
        FROM    수수료기유지지급액업로드_미래라이프 AS x (NOLOCK)
        WHERE   x.마감월 = @조회월
        AND     x.등록자 = @등록자
    ) AS p

END
