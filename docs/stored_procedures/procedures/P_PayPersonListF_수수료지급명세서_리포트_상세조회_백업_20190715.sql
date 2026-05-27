

-- =============================================
-- Author:		김정기
-- Create date: 2019.05.17
-- Description:	급여명세서(조직) 리포트 상세조회

-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '당월지급','000450','201901'

-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '보험사','000450','201901','ISR112'

-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '기타수수료TOTAL','000904','201901','ISR112'

-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '환수성적','000072','201903','ISR103','당월' 
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '환수성적','000072','201903','ISR112','당월' 

-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '환수성적','000072','201903','ISR103','익월' 
-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '환수성적','000072','201903','ISR112','익월'

-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '생명보험사','000131','201901','ISR112' 
-- P_PayPersonListF_수수료지급명세서_리포트_상세조회 '생명보험사','000064','201901','ISR121' 

-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '손해보험사','000988','201905','ISR201',''
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '생명보험사','000988','201905','ISR112',''

-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '생명보험사','000064','201901','ISR112',''
-- exec P_PayPersonListF_수수료지급명세서_리포트_상세조회 '생명보험사','000988','201901','ISR112',''

--select * From 계약마스터V where 증권번호 iN('0012409918','0012415756','0012431342')
--select * From 계약마스터V where 증권번호 = '0012415756'
--select * From 계약마스터V where 증권번호 = '0012431342'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트_상세조회_백업_20190715] 
	@구분			VARCHAR(100) = ''
	,@사원코드		VARCHAR(10)	 = ''
	,@지급년월		VARCHAR(6)	 = ''
	,@보험사코드	VARCHAR(10)	 = ''
	,@환수구분		VARCHAR(4)	 = ''
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE
		@현재년월			VARCHAR(6) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@전년월			VARCHAR(6) = ''
		,@전전년월			VARCHAR(6) = ''
		,@응당6유지율합계	FLOAT = 0
		,@확정25유지율합계	FLOAT = 0
	
	SET @현재년월 = @지급년월
	SET @전년월	  = CONVERT(VARCHAR(6),DATEADD(MM ,-1,@지급년월+'01'),112)
	SET @전전년월 = CONVERT(VARCHAR(6),DATEADD(MM ,-2,@지급년월+'01'),112)
	--SET	@현재년 = LEFT(@지급년월,4)
	--SET	@현재월 = RIGHT(@지급년월,2)

	IF @구분 = '생명보험사'
	BEGIN
		SELECT	 ROW_NUMBER() OVER(ORDER BY 지급년월,사원코드) AS No
				,수수료명 AS 항목
				,FLOOR(SUM(지급액)) AS 금액 
				,사원코드,지급년월,보험사코드 ,수수료코드
		FROM	PAY_지급수수료_수수료합계 AS A 
		WHERE	A.지급년월 = @지급년월
		AND		A.사원코드 = @사원코드
		AND		A.보험사코드 = @보험사코드
		--AND		ISNULL(A.수수료코드,'') <> '' --공백인건 기타
		AND		수수료명 NOT IN ('경상비','FPTC','복리후생','강사료','미환수상환액')
		GROUP BY 지급년월,사원코드,수수료명,보험사코드 ,수수료코드
	END

	IF @구분 = '손해보험사'
	BEGIN
		SELECT	 ROW_NUMBER() OVER(ORDER BY 지급년월,사원코드) AS No
				,수수료명 AS 항목
				,FLOOR(SUM(지급액)) AS 금액
				,사원코드,지급년월,보험사코드 ,수수료코드
		FROM	PAY_지급수수료_수수료합계 AS A 
		WHERE	A.지급년월 = @지급년월
		AND		A.사원코드 = @사원코드
		AND		A.보험사코드 = @보험사코드
		GROUP BY 지급년월,사원코드,수수료명,보험사코드 ,수수료코드
	END

	IF @구분 = '기타수수료TOTAL'
	BEGIN
		SELECT	ROW_NUMBER() OVER(ORDER BY 지급년월,사원코드) AS No
				,수수료명 AS 항목
				,지급액 AS 금액
		FROM	Pay_지급수수료_수수료합계 (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		지급년월 = @지급년월
		AND		수수료명 IN ('경상비','FPTC','복리후생','강사료','미환수상환액')
	END
	
	IF @구분 = '당월적립'
	BEGIN
	--1.분급적립
		--메트자료 (적립)
		SELECT	 ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,(CASE WHEN 수수료명 = 'Commission적립' THEN 'Commission'
					   WHEN 수수료명 = '신인정착지원수당 I분급적립' THEN '신인정착지원수당 I'
					   ELSE 수수료명
					   END) AS 항목
				,(CASE WHEN 수수료명 = 'Commission적립' THEN '적립'
					   WHEN 수수료명 = '신인정착지원수당 I분급적립' THEN '분급적립'
					   ELSE 수수료명
					   END) AS 적립구분
				,SUM(지급액) AS 금액
		FROM	Pay_지급수수료_증권번호별항목  (NOLOCK) 
		WHERE	지급년월 = @지급년월
		AND		사원코드 = @사원코드
		AND		수수료명 LIKE '%적립'
		GROUP BY 수수료명
		UNION ALL
		SELECT	ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,수수료명 AS 항목
				,구분 AS 적립구분
				,SUM(지급액) AS 금액
		FROM	Pay_지급수수료_인명별항목  (NOLOCK) 
		WHERE	지급년월 = @지급년월
		AND		사원코드 = @사원코드
		AND		구분 LIKE '%적립'
		GROUP BY 수수료명,구분
		UNION ALL
		--1-2.타원수사적립 : 사원별 SUM값 임시 저장
		SELECT	ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,수수료명 AS 항목
				,지급구분 AS 적립구분
				,SUM(적립액) AS 금액
		FROM	Pay_수입수수료_수수료적립 B (NOLOCK) 
		WHERE	지급년월 = @지급년월
		AND		사원코드 = @사원코드
		AND		지급구분 = '타원수사적립'
		GROUP BY 수수료명,지급구분

	END

	IF @구분 = '당월지급'
	BEGIN
		--1.분급적립지급
		--메트자료 (적립)
		SELECT	ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,(CASE WHEN 수수료명 = 'Commission적립지급' THEN 'Commission'
					   WHEN 수수료명 = '신인정착지원수당 I분급적립지급' THEN '신인정착지원수당 I'
					   ELSE 수수료명
					   END) AS 항목
				,(CASE WHEN 수수료명 = 'Commission적립지급' THEN '적립지급'
					   WHEN 수수료명 = '신인정착지원수당 I분급적립지급' THEN '분급적립지급'
					   ELSE 수수료명
					   END) AS 적립구분
				,SUM(지급액) AS 금액
		FROM	Pay_지급수수료_증권번호별항목  (NOLOCK) 
		WHERE	지급년월 = @지급년월 
		AND		사원코드 = @사원코드
		AND		수수료명 LIKE '%적립지급'
		GROUP BY 수수료명
		UNION ALL
		SELECT	ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,수수료명 AS 항목
				,구분 AS 적립구분
				,SUM(지급액) AS 금액
		FROM	Pay_지급수수료_인명별항목  (NOLOCK) 
		WHERE	지급년월 = @지급년월 
		AND		사원코드 = @사원코드
		AND		구분 LIKE '%적립지급'
		GROUP BY 수수료명,구분
		UNION ALL 
		--1-2.타원수사적립 : 사원별 SUM값 임시 저장
		SELECT	ROW_NUMBER() OVER(ORDER BY 수수료명) AS No
				,수수료명 AS 항목
				,지급구분 AS 적립구분
				,SUM(적립액) AS 금액
		FROM	Pay_수입수수료_수수료적립 B (NOLOCK) 
		WHERE	지급년월 = @지급년월 
		AND		사원코드 = @사원코드
		AND		지급구분 = '타원수사적립지급'
		GROUP BY 수수료명,지급구분
	END

	IF @구분 = '선지급_생보'
	BEGIN
		SELECT	ROW_NUMBER() OVER(ORDER BY 일련번호) AS No
				,지급공제항목 AS 항목
				,지급공제액 AS 금액
		FROM	PAY_지급수수료_예외처리_지급공제	
		WHERE	사원코드 = @사원코드
		AND		지급년월 = @지급년월
		AND		구분코드 = '10002'
	END

	IF @구분 = '선지급_손보'
	BEGIN
		SELECT	ROW_NUMBER() OVER(ORDER BY 일련번호) AS No
				,지급공제항목 AS 항목
				,지급공제액 AS 금액
		FROM	PAY_지급수수료_예외처리_지급공제	
		WHERE	사원코드 = @사원코드
		AND		지급년월 = @지급년월
		AND		구분코드 = '10003'
	END

	IF @구분 = '기타공제'
	BEGIN
		SELECT	ROW_NUMBER() OVER(ORDER BY 일련번호) AS No
				,지급공제항목 AS 항목
				,지급공제액 AS 금액
		FROM	PAY_지급수수료_예외처리_지급공제	
		WHERE	사원코드 = @사원코드
		AND		지급년월 = @지급년월
		AND		구분코드 = '10001'
	END

	IF @구분 = '환수성적'
	BEGIN
		SELECT  ROW_NUMBER() OVER(ORDER BY H.보험사코드,H.증권번호,H.일련번호) AS No
				,H.MC_1차년도 AS MC
				, SH.공유율 AS 쉐어비율
				,FLOOR(H.MC_1차년도 * (SH.공유율 / 100))
				+ (
				  CASE  WHEN H.계약상태 = 'C02'
				      THEN
				        ISNULL((SELECT FLOOR(MC_1차년도 * (SH.공유율 / 100)) FROM 계약상태이력 WHERE 보험사코드 = H.보험사코드 AND 증권번호 = H.증권번호 AND 회차 = 1 AND 계약상태 = 'C01' AND 계약상세상태 = '001'), 0)
				      ELSE
				        0
				      END) AS 쉐어MC
				,D.보험사명
				,G.증권번호
				,G.계약일자
				,G.수정계약일자
				,D.계약자명 AS 계약자
				,D.납입주기 AS 납방
				,D.납기코드 AS 납기
				,E.NM_CODE AS 상품구분
				,D.상품명
				--,D.실보험료 AS 보험료
				,D.보험가입금액 AS 보험료 --2019.06.16 실보험료 ->보험가입금액으로 변경
				,C.업적년월     AS 마감년월
				,CONVERT(VARCHAR(6), C.등록일자, 112) AS 마감등록년월
				,H.시작일자, H.종료일자, H.회차
				,(CASE WHEN H.계약상태 = 'C01' THEN DBO.UFN_GET_NMCODE('IS139_C01', H.계약상세상태) ELSE DBO.UFN_GET_NMCODE('IS139', H.계약상태) END) AS 납입상태
				,H.계약상태, H.계약상세상태
				,C.*
		FROM  계약상태이력 AS H
		INNER JOIN
		    마감마스터 AS C --추후에 변경해야함
		ON    H.마감아이디 = C.마감아이디
		INNER JOIN
		    계약마스터 AS G
		ON    H.보험사코드 = G.보험사코드
		AND    H.증권번호 = G.증권번호
		INNER JOIN
		    수수료공유자 AS SH
		ON    G.보험사코드 = SH.보험사코드
		AND    G.증권번호 = SH.증권번호
		INNER JOIN
				계약마스터V AS D (NOLOCK)
		ON		H.보험사코드 = D.보험사코드
		AND		H.증권번호 = D.증권번호
		LEFT OUTER JOIN
				SY_HRCODE AS E (NOLOCK)
		ON		D.보종코드 = E.CD_CODE
		AND		E.CL_CODE = 'RM002'
		WHERE  SH.보험사코드 = @보험사코드
		AND    SH.사원코드 = @사원코드
		
		AND    C.업적년월 = (CASE WHEN @환수구분 = '익월' THEN @전년월 ELSE @전전년월 END)   --백성흠 수정(2019.06.22)
		--AND    CONVERT(VARCHAR(6), C.등록일자, 112) = CASE WHEN @환수구분 = '익월' THEN @지급년월 ELSE @전년월 END 
		AND    LEFT(G.계약일자, 6) < CASE WHEN @환수구분 = '익월' THEN @전년월 ELSE @전전년월 END 
		AND    (H.계약상태 IN ('C02', 'C05', 'C07', 'C08', 'C11') OR H.계약상세상태 = '002')
		AND    H.회차 < 25
		ORDER BY H.증권번호

	END

END

