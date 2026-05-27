-- =============================================
-- Author:		박지영
-- Create date: 2019.12.24
-- Description:	FP민원현황 조회

-- 0000000005 //메가본사

-- select * from 리스크_민원관리v
-- EXEC P_FPComplainManagementPgm_FP민원현황_조회 '', '0000000000', '', '' ,'20000101','99991231','','','','','','','','','admin'
-- EXEC P_FPComplainManagementPgm_FP민원현황_조회 '81', '0000000000'
-- EXEC P_FPComplainManagementPgm_FP민원현황_조회 '2904',
-- =============================================
CREATE PROCEDURE [dbo].[P_FPComplainManagementPgm_FP민원현황_조회]
	 @접수번호		INT			= ''
	,@점포코드		VARCHAR(10)	= ''
	,@민원인		VARCHAR(10)	= ''
	,@관련사원코드	VARCHAR(10)	= ''
	,@시작일자		VARCHAR(8)	= ''
	,@종료일자		VARCHAR(8)	= ''
	,@진행상태		VARCHAR(10)	= ''
	,@처리결과		VARCHAR(10)	= ''
	,@증권번호		VARCHAR(50)	= ''
	,@접수처명		VARCHAR(50) = ''
	,@민원구분		VARCHAR(10)	= ''
	,@민원유형_대분류 VARCHAR(10)	= ''
	,@민원유형_소분류 VARCHAR(10)	= ''
	,@등록자사업단코드 VARCHAR(80)	= ''

	,@로그인사원코드 VARCHAR(10) = ''

AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE  @권한코드 VARCHAR(10)
			,@오늘	  VARCHAR(8);

	SET @권한코드 = (SELECT 권한코드 FROM 사원마스터V WHERE 사원코드 = @로그인사원코드);
	SET @점포코드 = ISNULL(@점포코드,'0000000000');
	SET	@오늘 = CONVERT(VARCHAR(8),GETDATE(),112);

	IF (ISNULL(@접수번호,0) = 0 ) 
	BEGIN  -- 조건별 조회
		IF @진행상태 = '99'
		BEGIN
			SELECT	 A.접수번호
					,A.접수일
					,A.진행상태
					,A.제출기일
					,A.민원구분
					,A.민원유형_대분류
					,A.민원유형_소분류
					,A.민원유형_상세사유
					,A.민원인
					,A.요청내용
					,HU2.사업단명 AS 사업단명
					,HU2.본부명 AS 본부명
					,HU2.지점명 AS 지점명
					,A.관련사원코드
					,A.관련사원명 AS 사원명
					,A.증권번호

					,A.등록사원코드
					,A.등록사원명 AS 등록자
					,T.사업단명 AS 등록자사업단명

					,A.담당사원코드
					,A.담당사원명 AS 사업단담당자
					,C.보험사코드 AS 보험사
					,C.보종코드 AS 보종
					,C.실보험료 AS 보험료
					,C.최종납입회차 AS 회차
					,C.계약자명 AS 계약자
					,C.계약일자
					,C.계약상태
					,C.상품명

					,C.모집_사원명 AS 모집인
					,C.모집사원코드
					,D.사원명 AS 수금인
					,D.사원코드 AS 수금인사원코드

					,A.접수처명
					,A.접수경로
					,A.접수처담당자
					,A.접수서류첨부파일
					,A.처리결과
					,A.종결일자
					,A.답변서등록일자
					,A.비고
					,A.처리내용

					,0 AS CHK
					,(CASE WHEN A.제출기일 < @오늘 AND A.진행상태 <> 'S04'  THEN 'red' ELSE 'blace' END) AS color
			FROM	리스크_민원관리V AS A (NOLOCK)
			INNER JOIN 
					사원마스터V AS HU2 (NOLOCK)
			ON		A.관련사원코드 = HU2.사원코드
			LEFT OUTER JOIN
					계약마스터V AS C (NOLOCK)
			ON		A.증권번호= C.증권번호
			AND		A.접수처명= C.보험사명
			LEFT OUTER JOIN 
					사원마스터 AS D (NOLOCK)
			ON		C.수금사원코드 = D.사원코드
			INNER JOIN 
					사원마스터V AS T (NOLOCK)
			ON		A.등록사원코드 = T.사원코드
			LEFT OUTER JOIN
					점포마스터V AS E (NOLOCK)
			ON		T.점포코드 = E.점포코드
			INNER JOIN
					F_ORG_TOPDOWN(@점포코드) AS B 
			ON		A.관련사원_직상점포코드 = B.점포코드 
			WHERE	A.접수일 BETWEEN @시작일자 AND @종료일자
			AND		A.민원인 LIKE '%'+@민원인+'%'
			AND		A.관련사원코드 LIKE @관련사원코드+'%'
			AND		A.접수처명 LIKE '%'+@접수처명+'%'
			AND		A.민원구분 LIKE @민원구분 +'%'
			AND		A.민원유형_대분류 LIKE @민원유형_대분류 + '%'
			AND		A.민원유형_소분류 LIKE @민원유형_소분류 + '%'
			AND		ISNULL(E.사업단,'') = (
						CASE WHEN @등록자사업단코드 = '1' THEN '0000000005' --1(본사)면, E.사업단=0000000005
							 WHEN (ISNULL(@등록자사업단코드,'') = ''  OR @등록자사업단코드 = '2') THEN ISNULL(E.사업단,'') --NULL이거나 2(본사아님)이면, E.사업단 = NULL
						END		
					) 
			AND		ISNULL(E.사업단,'') <> (
					CASE WHEN @등록자사업단코드 = '2' THEN '0000000005' --2(본사아님)이면 E.사업단<>0000000005
					WHEN (ISNULL(@등록자사업단코드,'') = ''  OR @등록자사업단코드 = '1') THEN 'A' --NULL이거나 1(본사)면, E.사업단<>A  (즉, 모든값)
					END		
					) 
			AND (	CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'	-- 증번 NULL이면, A LIKE A
					ELSE A.증권번호								-- 증번 있으면, A.증권번호 LIKE %@증권번호%
					END
			) LIKE (CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE '%'+@증권번호+'%'
					END
			)
			AND (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'	-- 처리결과 NULL이면, A=A
					ELSE A.처리결과								-- 처리결과 있으면, A.처리결과 = @처리결과
					END
			) = (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE @처리결과
					END
			)
			AND (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A'  -- 권한코드 00001(본사)면,  A <> B
					ELSE A.진행상태							-- 권한코드 본사아니면, A.진행상태 <> S01(본사접수)
					END
			) <> (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'B' 
					ELSE 'S01'
					END
			) 
			AND		A.진행상태 <> 'S04' --본사승인
			ORDER BY 접수번호, 접수일
		END
		ELSE
		BEGIN
			SELECT	 A.접수번호
					,A.접수일
					,A.진행상태
					,A.제출기일
					,A.민원구분
					,A.민원유형_대분류
					,A.민원유형_소분류
					,A.민원유형_상세사유
					,A.민원인
					,A.요청내용
					,HU2.사업단명 AS 사업단명
					,HU2.본부명 AS 본부명
					,HU2.지점명 AS 지점명
					,A.관련사원코드
					,A.관련사원명 AS 사원명
					,A.증권번호

					,A.등록사원코드
					,A.등록사원명 AS 등록자
					,T.사업단명 AS 등록자사업단명

					,A.담당사원코드
					,A.담당사원명 AS 사업단담당자
					,C.보험사코드 AS 보험사
					,C.보종코드 AS 보종
					,C.실보험료 AS 보험료
					,C.최종납입회차 AS 회차
					,C.계약자명 AS 계약자
					,C.계약일자
					,C.계약상태
					,C.상품명

					,C.모집_사원명 AS 모집인
					,C.모집사원코드
					,D.사원명 AS 수금인
					,D.사원코드 AS 수금인사원코드

					,A.접수처명
					,A.접수경로
					,A.접수처담당자
					,A.접수서류첨부파일
					,A.처리결과
					,A.종결일자
					,A.답변서등록일자
					,A.비고
					,A.처리내용

					,0 AS CHK
					,(CASE WHEN A.제출기일 < @오늘 AND A.진행상태 <> 'S04'  THEN 'red' ELSE 'blace' END) AS color
			FROM	리스크_민원관리V AS A (NOLOCK)
			INNER JOIN 
					사원마스터V AS HU2 (NOLOCK)
			ON		A.관련사원코드 = HU2.사원코드
			LEFT OUTER JOIN
					계약마스터V AS C (NOLOCK)
			ON		A.증권번호= C.증권번호
			AND		A.접수처명= C.보험사명
			LEFT OUTER JOIN 
					사원마스터 AS D (NOLOCK)
			ON		C.수금사원코드 = D.사원코드
			INNER JOIN 
					사원마스터V AS T (NOLOCK)
			ON		A.등록사원코드 = T.사원코드
			LEFT OUTER JOIN
					점포마스터V AS E (NOLOCK)
			ON		T.점포코드 = E.점포코드
			INNER JOIN
					F_ORG_TOPDOWN(@점포코드) AS B 
			ON		A.관련사원_직상점포코드 = B.점포코드 
			WHERE	A.접수일 BETWEEN @시작일자 AND @종료일자
			AND		A.민원인 LIKE '%'+@민원인+'%'
			AND		A.관련사원코드 LIKE @관련사원코드+'%'
			AND		A.접수처명 LIKE '%'+@접수처명+'%'
			AND		A.민원구분 LIKE @민원구분 +'%'
			AND		A.민원유형_대분류 LIKE @민원유형_대분류 + '%'
			AND		A.민원유형_소분류 LIKE @민원유형_소분류 + '%'
			AND		ISNULL(E.사업단,'') = (
						CASE WHEN @등록자사업단코드 = '1' THEN '0000000005' --1(본사)면, E.사업단=0000000005
							 WHEN (ISNULL(@등록자사업단코드,'') = ''  OR @등록자사업단코드 = '2') THEN ISNULL(E.사업단,'') --NULL이거나 2(본사아님)이면, E.사업단 = NULL
						END		
					) 
			AND		ISNULL(E.사업단,'') <> (
					CASE WHEN @등록자사업단코드 = '2' THEN '0000000005' --2(본사아님)이면 E.사업단<>0000000005
					WHEN (ISNULL(@등록자사업단코드,'') = ''  OR @등록자사업단코드 = '1') THEN 'A' --NULL이거나 1(본사)면, E.사업단<>A  (즉, 모든값)
					END		
					) 
			AND (	CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'	-- 증번 NULL이면, A LIKE A
					ELSE A.증권번호								-- 증번 있으면, A.증권번호 LIKE %@증권번호%
					END
			) LIKE (CASE WHEN ISNULL(@증권번호,'')='' THEN 'A'
					ELSE '%'+@증권번호+'%'
					END
			)
			AND (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'	-- 처리결과 NULL이면, A=A
					ELSE A.처리결과								-- 처리결과 있으면, A.처리결과 = @처리결과
					END
			) = (	CASE WHEN ISNULL(@처리결과,'')='' THEN 'A'
					ELSE @처리결과
					END
			)
			AND A.진행상태 LIKE @진행상태 + '%'
			AND (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'A'  -- 권한코드 00001(본사)면,  A <> B
					ELSE A.진행상태							-- 권한코드 본사아니면, A.진행상태 <> S01
					END
			) <> (	CASE WHEN @권한코드 in ('00001','00005','00007') THEN 'B' 
					ELSE 'S01'
					END
			) 
			ORDER BY 접수번호, 접수일

		END
	END

	ELSE
	BEGIN   -- 접수번호를 가지고 상세 조회
		SELECT	 A.접수번호
				,A.접수일
				,A.진행상태
				,A.제출기일
				,A.민원구분
				,A.민원유형_대분류
				,A.민원유형_소분류
				,A.민원유형_상세사유
				,A.민원인
				,A.요청내용

				,HU2.사업단명 AS 관련사원사업단명
				,HU2.본부명 AS 관련사원본부명
				,HU2.지점명 AS 관련사원지점명 
				,A.관련사원코드
				,A.관련사원명
				--, HU2.소속조직명 --사업단>본부>지점 되있는 컬럼

				,A.등록사원코드
				,A.등록사원명 AS 등록자

				,A.담당사원코드
				,A.담당사원명 AS 사업단담당자
				,E.휴대폰 AS 사업단담당자전화번호

				,A.증권번호
				,C.보험사코드
				,C.보종코드
				,C.실보험료
				,C.최종납입회차
				,C.계약자명
				,C.계약일자
				,C.계약상태
				,C.상품명
				,C.주피보험자명

				,C.모집_사원명 AS 모집인사원명
				,C.모집사원코드 AS 모집인사원코드
				--, F.소속조직명 --사업단>본부>지점 되있는 컬럼
				,F.사업단명 AS 모집인사업단
				,F.본부명 AS 모집인본부
				,F.지점명 AS 모집인지점 
				,F.휴대폰 AS 모집인연락처
				,F.입사일자 AS 모집인입사일자
				,F.퇴직일자 AS 모집인퇴직일자

				,F.본부장사번 AS 모집인본부장코드
				,G.사원명 AS 모집인본부장
				,F.지점장사번 AS 모집인지점장코드
				,H.사원명 AS 모집인지점장
			
				,D.사원명 AS 수금인사원명
				,D.사원코드 AS 수금인사원코드
				--, D.소속조직명 --사업단>본부>지점 되있는 컬럼
				,D.사업단명 AS 수금인사업단
				,D.본부명 AS 수금인본부
				,D.지점명 AS 수금인지점 
				,D.입사일자 AS 수금인입사일자
				,D.퇴직일자 AS 수금인퇴직일자

				,A.접수처명
				,A.접수경로
				,A.접수처담당자
				,A.접수서류첨부파일
				,A.처리요청첨부파일
				,A.답변서첨부파일
				,A.답변서등록일자
				,A.접수서류첨부파일경로
				,A.처리요청첨부파일경로
				,A.답변서첨부파일경로

				,A.처리결과
				,A.종결일자
				,A.비고
				,A.처리내용
				,BO.가입금액

		FROM 리스크_민원관리V AS A (NOLOCK)
		INNER JOIN 
				사원마스터V AS HU2 (NOLOCK)
		ON		A.관련사원코드 = HU2.사원코드
		LEFT OUTER JOIN
				계약마스터V AS C (NOLOCK)
		ON		A.증권번호 = C.증권번호
        AND     A.접수처명 = C.보험사명 -- 2024.09.10 유정목 추가
		LEFT OUTER JOIN 
				사원마스터V AS D (NOLOCK)
		ON		D.사원코드 = C.수금사원코드 
		LEFT OUTER JOIN 
				사원마스터V AS E (NOLOCK)
		ON		E.사원코드 = A.담당사원코드 
		LEFT OUTER JOIN 
				사원마스터V AS F (NOLOCK)
		ON		F.사원코드 = C.모집사원코드 
		LEFT JOIN 사원마스터V AS G (NOLOCK)
		ON		F.본부장사번 = G.사원코드

		LEFT JOIN 사원마스터V AS H (NOLOCK)
		ON		F.지점장사번 = H.사원코드
		LEFT OUTER JOIN (   -- 보증보험 관련 가입합계금액.
					SELECT 사원코드, SUM(가입금액) 가입금액 
					FROM	사원_재정보증 (NOLOCK)
					WHERE	보험계약상태 ='01' 
					AND		가입방식 IN ('A','B','C','D','F','G')
					GROUP BY 사원코드 
				) AS BO 
		ON		C.모집사원코드 = BO.사원코드
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) AS B 
		ON		A.관련사원_직상점포코드 = B.점포코드
		WHERE   접수번호 = @접수번호

	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
 