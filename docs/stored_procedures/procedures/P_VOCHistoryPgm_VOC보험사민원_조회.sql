
-- =============================================
-- Author:		박지영
-- Create date: 2019.12.20
-- Description:	보험사민원_조회

-- select * from 리스크_보험사VOC민원
-- EXEC P_VOCHistoryPgm_VOC보험사민원_조회 '0000000000','','','20000101','19991231' , '', '', '', '', '', '', ''
-- =============================================


CREATE PROCEDURE [dbo].[P_VOCHistoryPgm_VOC보험사민원_조회]
	@점포코드			VARCHAR(10)	= ''
	,@민원인			VARCHAR(10)	= ''
	,@관련사원코드		VARCHAR(10)	= ''
	,@시작일자			VARCHAR(8)	= ''
	,@종료일자			VARCHAR(8)	= ''
	,@접수처			VARCHAR(10)	= ''
	,@처리결과			VARCHAR(10)	= ''
	,@증권번호			VARCHAR(50)	= ''
	,@민원구분			VARCHAR(50)	= ''
	,@민원유형_대분류	VARCHAR(50)	= ''
	,@민원유형_소분류	VARCHAR(50)	= ''
	,@요청내용			VARCHAR(50)	= '' -- 2024.02.23 하명준 추가
	,@tabindex			VARCHAR(2) = ''

AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


		set @점포코드 = isnull(@점포코드,'0000000000')
		
		IF @tabindex = '0'
		BEGIN
			SELECT 접수번호
					, A.접수일
					, A.민원구분
					, A.민원유형_대분류
					, A.민원유형_소분류
					, ISNULL(A.민원유형_상세사유,'') AS 민원유형_상세사유
					, A.민원인
					, A.요청내용

					, hu2.사업단명 AS 사업단명
					, hu2.본부명 AS 본부명
					, hu2.지점명 AS 지점명
					, A.관련사원코드
					, hu2.사원명 AS 사원명

					, ISNULL(A.처리결과,'') AS 처리결과
					, A.종결일자
					, A.증권번호
					, A.보험사코드
					, CD.NM_CODE AS 보험사명
					, B.중분류 AS 보종		-- 2024.02.06 유정목 수정 : 보종 -> 중분류 변경
					, B.실보험료 AS 보험료
					, B.최종납입회차 AS 회차
					, B.계약자명 AS 계약자
					, B.계약일자
					, B.계약상태명 AS 계약상태
					, B.상품명
					, B.모집_사원명 AS 모집인
					, D.사원명 AS 수금인
					, 0 AS CHK

			FROM	리스크_보험사VOC민원 AS A (NOLOCK)
			INNER JOIN 
					사원마스터v (NOLOCK) AS hu2 
			ON		A.관련사원코드 = hu2.사원코드
			INNER JOIN 
					SY_HRCODE (NOLOCK) AS CD 
			ON		A.보험사코드 = CD.CD_CODE
			AND		CD.CL_CODE = 'IS01'

			LEFT OUTER JOIN 
					계약마스터2V AS B (NOLOCK)		-- 2024.02.06 유정목 수정 : 보종코드 -> 중분류로 변경
			ON		A.보험사코드 = B.보험사코드
			AND		A.증권번호 = B.증권번호		
		
			LEFT OUTER JOIN 
					사원마스터 AS D (NOLOCK)
			ON		D.사원코드 = B.수금사원코드 

			INNER JOIN
					F_ORG_TopDown(@점포코드) F 
			on		hu2.직상점포코드 = F.점포코드
			

			WHERE A.접수일 BETWEEN @시작일자 AND @종료일자
			AND	A.민원인 LIKE '%'+@민원인+'%'
			AND	ISNULL(A.관련사원코드,'') LIKE @관련사원코드+'%'
			AND A.민원구분 LIKE @민원구분 + '%'
			AND A.민원유형_대분류 LIKE @민원유형_대분류 + '%'
			AND A.민원유형_소분류 LIKE @민원유형_소분류 + '%'
			AND A.요청내용 LIKE @요청내용 + '%'	-- 2024.02.23 하명준 추가
			AND ISNULL(A.매칭여부,'Y') = 'Y'

			AND (	CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE A.증권번호 
					END
			) LIKE (CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE '%'+@증권번호+'%'
					END
			)

			AND (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE A.처리결과
					END
			) = (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE @처리결과
					END
			)

			AND (	CASE WHEN ISNULL(@접수처,'')='' THEN 'A'
					ELSE A.보험사코드 
					END
			) = (CASE WHEN ISNULL(@접수처,'')='' THEN 'A'
					ELSE @접수처
					END
			)

			order by 접수일 desc
		END

		IF @tabindex = '1'
		bEGIN
			SELECT 접수번호
					, A.매칭여부
					, A.비매칭사유
					, A.접수일
					, A.민원구분
					, A.민원유형_대분류
					, A.민원유형_소분류
					, ISNULL(A.민원유형_상세사유,'') AS 민원유형_상세사유
					, A.민원인
					, A.요청내용
					, hu2.사업단명 AS 사업단명
					, hu2.본부명 AS 본부명
					, hu2.지점명 AS 지점명
					, A.관련사원코드
					, hu2.사원명 AS 사원명

					, ISNULL(A.처리결과,'') AS 처리결과
					, A.종결일자
					, A.증권번호
					, A.보험사코드
					, CD.NM_CODE AS 보험사명
					, B.보종코드 AS 보종
					, B.실보험료 AS 보험료
					, B.최종납입회차 AS 회차
					, B.계약자명 AS 계약자
					, B.계약일자
					, B.계약상태명 AS 계약상태
					, B.상품명
					, B.모집_사원명 AS 모집인
					, D.사원명 AS 수금인
					, 0 AS CHK

			FROM	리스크_보험사VOC민원 AS A (NOLOCK)
			LEFT OUTER JOIN 
					사원마스터v AS hu2 (NOLOCK)
			ON		A.관련사원코드 = hu2.사원코드
			LEFT OUTER JOIN 
					SY_HRCODE AS CD (NOLOCK)
			ON		A.보험사코드 = CD.CD_CODE
			AND		CD.CL_CODE = 'IS01'

			LEFT OUTER JOIN 
					계약마스터2V AS B (NOLOCK)		-- 2024.02.06 유정목 수정 : 보종코드 -> 중분류로 변경
			ON		A.보험사코드=B.보험사코드
			AND		A.증권번호 = B.증권번호		
		
			LEFT OUTER JOIN 
					사원마스터 AS D (NOLOCK)
			ON		D.사원코드 = B.수금사원코드 

			LEFT OUTER JOIN
					F_ORG_TopDown(@점포코드) F 
			on		hu2.직상점포코드 = F.점포코드

			WHERE A.접수일 BETWEEN @시작일자 AND @종료일자
			AND	A.민원인 LIKE '%'+@민원인+'%'
	--		AND ISNULL(A.관련사원코드,'') = ''
			AND ISNULL(A.매칭여부,'Y') = 'N' 
			AND A.민원구분 LIKE @민원구분 + '%'
			AND A.민원유형_대분류 LIKE @민원유형_대분류 + '%'
			AND A.민원유형_소분류 LIKE @민원유형_소분류 + '%'
			AND A.요청내용 LIKE @요청내용 + '%' -- 2024.02.23 하명준 추가

			AND (	CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE A.증권번호 
					END
			) LIKE (CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE '%'+@증권번호+'%'
					END
			)

			AND (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE A.처리결과
					END
			) = (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE @처리결과
					END
			)

			AND (	CASE WHEN ISNULL(@접수처,'')='' THEN 'A'
					ELSE A.보험사코드 
					END
			) = (CASE WHEN ISNULL(@접수처,'')='' THEN 'A'
					ELSE @접수처
					END
			)

			order by 접수일 desc
			
		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
