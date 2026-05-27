

 -- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.05.11
-- Description:	 수수료계약엑셀업로드 - 조회

-- exec P_수수료계약업로드조회_메가에프 'C', '20200131'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료계약업로드조회_메가에프](
	 @구분	 VARCHAR(1) -- S=전월조회, C=체크항목
	,@적용월 varchar(8)
	,@등록자 varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;


	SELECT --결과
		 p.확인,p.적용월,p.수금사원 AS 사원코드,p.사원명,p.계약일자,p.보험사,p.증권번호
		,p.보험료,p.환산보험료,p.환산2차,p.환산3차,p.효율성적,p.상품명		

		,(SELECT CD_CODE  FROM   SY_HRCODE (NOLOCK) WHERE CL_CODE = 'IS16'AND LTRIM(RTRIM(NM_CODE)) = p.상품종류 AND CD_CODE <> '*') AS 상품종류
		,(SELECT CD_CODE  FROM   SY_HRCODE (NOLOCK) WHERE CL_CODE = 'IS39' AND CD_CODE = p.납입방법 AND CD_CODE <> '*') AS 납입방법
		
		,p.납입기간,p.계약상태,p.상태변경일자,p.종납회차,p.지급구분,p.분급회차,p.등록자, p.수수료직급, p.지급타입
		,CASE WHEN p.확인 <> '정상' THEN 'E' ELSE 'C' END AS CHK
	FROM	(SELECT --확인값 체크
					CASE WHEN @구분 = 'S'
						THEN '정상'
						ELSE  dbo.f_수수료계약데이터항목체크(수금사원,계약일자,증권번호,상품종류,상품명,납입기간,계약상태,납입방법)
					END AS 확인
					,x.적용월,x.수금사원,y.사원명,x.계약일자,x.보험사,x.증권번호,x.상품종류
					,x.보험료,x.환산보험료,x.환산2차,x.환산3차	,x.효율성적
					,x.상품명,x.납입방법,x.납입기간,x.계약상태,x.상태변경일자,x.종납회차,x.지급구분,x.분급회차, x.등록자, x.수수료직급, x.지급타입
			 FROM   수수료계약업로드_메가에프V AS x (NOLOCK)
					LEFT OUTER JOIN	사원마스터 AS Y	ON x.수금사원 = y.사원코드
            WHERE x.적용월 = left(@적용월,6)
			--  AND x.등록자 = @등록자
			) AS p

END
