-- =============================================
-- Author:		김진영
-- Create date: 2019.10.22
-- Description:	산재보험 신청관리 - 조회
-- exec P_BranchCodeApplication_지점코드신청_상세조회 '0000003264',''
-- SELECT * FROM 점포_보험사지점코드신청_마스터
-- SELECT * FROM 점포_보험사지점코드신청_상세 where 신청일련번호 = '141'
-- =============================================
CREATE PROCEDURE [dbo].[P_BranchCodeApplication_지점코드신청_상세조회]
	@점포코드		VARCHAR(10) =''
,	@보험사구분		VARCHAR(10) =''
AS
BEGIN	
	SET NOCOUNT ON;

		IF (SELECT 협회폐쇄일 FROM 점포마스터V WHERE 점포코드 = @점포코드) <> '99991231' --폐쇄
		BEGIN
			
			SELECT	0 AS 상세일련번호
			,		T.일련번호 AS 신청일련번호
			,		A.점포코드
			,		'02' AS 신청구분
			,		A.보험사코드
			,		'' AS 보험사별상세
			,		A.등록지사코드 AS 보험사지점코드
	--		,		A.관리지점장 AS 지점장명
			,		B.사원명 AS 지점장명
			,		A.관리지점장코드 AS 지점장사원코드
			,		C.사용인코드 AS 지점장위촉코드
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE '' 
								END	AS 신청여부
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE 'N' 
								END	AS 서류제출여부
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE '' 
								END	AS 비고
			,		'' AS 본사처리내용
			,		'' AS 본사처리상태
			,		'' AS 본사처리완료예정일
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN 'N'
					ELSE 'Y'
					END	AS 가능여부
			,		CONVERT(VARCHAR(8),GETDATE(),112) AS 신청일자
			,		0 AS CHK
			FROM 점포_원수사등록지사코드 AS A (NOLOCK)
			INNER JOIN 점포_보험사지점코드신청_마스터 (NOLOCK) AS T ON T.점포코드 = A.점포코드
			LEFT OUTER JOIN 사원마스터V AS B ON A.관리지점장코드 = B.사원코드
			LEFT OUTER JOIN 점포_보험사지점코드신청_상세 (NOLOCK) AS T2 ON T2.보험사코드 = A.보험사코드 AND isnull(T2.지점장사원코드,'') = isnull(A.관리지점장코드,'')
			LEFT OUTER JOIN 사원_사용인코드 AS C ON A.관리지점장코드 = C.사원코드 AND C.보험사코드 = A.보험사코드
			LEFT OUTER JOIN SY_HRCODE CD ON A.보험사코드 = CD.CD_CODE AND CD.CL_CODE = 'IS01' 
			WHERE A.점포코드 = @점포코드
	--		AND		ISNULL(C.해촉일자,'99991231') <> '99991231'
			AND		T2.신청일자 IS NULL
			AND		CD.STR_RELATION2 = (
					CASE WHEN @보험사구분 = '생보'
					THEN 'L'
					WHEN @보험사구분 = '손보'
					THEN 'N'
					WHEN ISNULL(@보험사구분,'') =''
					THEN CD.STR_RELATION2
					END
			)
			UNION 
			SELECT	A.상세일련번호
			,		A.신청일련번호
			,		@점포코드 AS 점포코드
			,		A.신청구분
			,		A.보험사코드
			,		A.보험사별상세
			,		JC.등록지사코드 AS 보험사지점코드
			,		A.지점장명
			,		A.지점장사원코드

			,		C.사용인코드 AS 지점장위촉코드
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE A.신청여부
								END	AS 신청여부
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE A.서류제출여부
								END	AS 서류제출여부
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
								ELSE A.비고
								END	AS 비고
			,		A.본사처리내용
			,		A.본사처리상태
			,		A.본사처리완료예정일
			,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN 'N'
								ELSE 'Y'
								END	AS 가능여부
			,		A.신청일자
			,		0 AS CHK
			FROM 점포_보험사지점코드신청_상세(NOLOCK) AS A
			INNER JOIN 점포_보험사지점코드신청_마스터 (NOLOCK) AS T ON T.점포코드 = @점포코드
			LEFT OUTER JOIN 사원마스터V AS B ON A.지점장사원코드 = B.사원코드 -- 2025.04.03 수정 : LEFT로 변경
			LEFT OUTER JOIN 점포_원수사등록지사코드(NOLOCK) AS JC ON T.점포코드 = JC.점포코드 AND A.보험사코드 = JC.보험사코드
			LEFT OUTER JOIN SY_HRCODE CD ON A.보험사코드 = CD.CD_CODE AND CD.CL_CODE = 'IS01' 
			LEFT OUTER JOIN 사원_사용인코드 AS C ON A.지점장사원코드 = C.사원코드 AND C.보험사코드 = A.보험사코드 and c.등록일자 = (select max(등록일자) from 사원_사용인코드 where 사원코드 = c.사원코드 and 보험사코드 = c.보험사코드)
			WHERE	A.신청일련번호 = T.일련번호
			AND		CD.STR_RELATION2 = (
					CASE WHEN @보험사구분 = '생보'
					THEN 'L'
					WHEN @보험사구분 = '손보'
					THEN 'N'
					WHEN ISNULL(@보험사구분,'') =''
					THEN CD.STR_RELATION2
					END
			)
			RETURN;

		END

		-- 개설
		
		SELECT	DISTINCT A.상세일련번호
		,		A.신청일련번호
		,		A.신청구분
		,		A.보험사코드
		,		A.보험사별상세
		,		A.지점코드
		,		B.사원명 AS 지점장명
		,		A.지점장사원코드
	--	,		JC.등록지사코드 AS 지점코드
	--	,		JC.관리지점장	AS 지점장명

		,		C.사용인코드 AS 지점장위촉코드
		,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
							ELSE A.신청여부
							END	AS 신청여부
		,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
							ELSE A.서류제출여부
							END	AS 서류제출여부
		,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN '신청불가'
							ELSE A.비고
							END	AS 비고
		,		A.본사처리내용
		,		A.본사처리상태
		,		A.본사처리완료예정일
		,		CASE WHEN	CD.STR_RELATION8 = '신청불가' THEN 'N'
							ELSE 'Y'
							END	AS 가능여부
		,		A.신청일자
		,		JC.등록지사코드 AS 보험사지점코드
		,		C.해촉일자
	
		FROM 점포_보험사지점코드신청_상세(NOLOCK) AS A
		INNER JOIN 점포_보험사지점코드신청_마스터 (NOLOCK) AS T ON T.점포코드 = @점포코드
		INNER JOIN 사원마스터(NOLOCK) AS B ON A.지점장사원코드 = B.사원코드
		LEFT OUTER JOIN 점포_원수사등록지사코드(NOLOCK) AS JC ON T.점포코드 = JC.점포코드 AND A.보험사코드 = JC.보험사코드
		LEFT OUTER JOIN SY_HRCODE CD ON A.보험사코드 = CD.CD_CODE AND CD.CL_CODE = 'IS01' 
		LEFT OUTER JOIN 
			사원_사용인코드 AS C
		ON	A.지점장사원코드 = C.사원코드 AND C.보험사코드 = A.보험사코드 
		AND ISNULL(C.해촉일자,'99991231') = '99991231'
		--AND c.등록일자 = (select max(등록일자) from 사원_사용인코드 where 사원코드 = c.사원코드 and 보험사코드 = c.보험사코드)
		WHERE	A.신청일련번호 = T.일련번호
		AND		CD.STR_RELATION2 = (
				CASE WHEN @보험사구분 = '생보'
				THEN 'L'
				WHEN @보험사구분 = '손보'
				THEN 'N'
				WHEN ISNULL(@보험사구분,'') =''
				THEN CD.STR_RELATION2
				END
		)
	--	AND ISNULL(C.해촉일자,'99991231') = '99991231'
		

END
