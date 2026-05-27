-- =============================================
-- Author:      김정기
-- Create date: 2019.06.21
-- Description: 휴가신청팝업

-- exec P_MyVacationMag_휴가신청팝업 '2019','0000000001','000456','','',''
-- exec P_MyVacationMag_휴가신청팝업 '','0000000000','','','','F'




-- =============================================
CREATE PROCEDURE [dbo].[P_MyVacationMag_휴가신청팝업]
	@조회년월	VARCHAR(4)	= ''
	,@점포코드	VARCHAR(10)	= ''
	,@사원코드	VARCHAR(10)	= ''
	,@사원명	VARCHAR(50)	= ''
	,@권한코드	VARCHAR(10)	= ''
	,@퇴직여부	VARCHAR(1)	= ''
AS
BEGIN

    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	-- 1. 사원정보 추출
		SELECT	B.사원코드, B.사원명, B.직책코드, B.직책, B.재직구분명 AS 재직여부,B.퇴직여부, B.퇴직일자, B.소속조직명, B.점포코드, B.점포명
				, B.채널, B.채널명, B.사업단, B.사업단명, B.본부, B.본부명, B.지점, B.지점명, B.센터, B.센터명, B.팀, B.팀명
				, B.이메일, CASE WHEN ISNULL(B.휴대폰,'') = '' THEN C.휴대전화1+C.휴대전화2+C.휴대전화3 ELSE B.휴대폰 END AS 휴대전화
		        , B.주민번호, B.현주소1+' '+현주소2 AS 주소
				, CASE WHEN ISNULL(B.위촉일자,'') = '' THEN B.입사일자 ELSE B.위촉일자 END AS 위촉일자
				, ISNULL(B.입사일자,'') AS 입사일자, B.위촉차월수
				, D.최초협회등록일, CASE WHEN E.협회말소일자 = '99991231' THEN '' ELSE  E.협회말소일자 END AS 협회말소일자
				, B.직상점포코드
				, B.MENTOR사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.MENTOR사번) AS MENTOR성명
				, B.현주소우편번호, B.현주소1, B.현주소2, B.해촉일자
				, B.권한코드, B.권한명
		        , HU2.위촉예정일
				, B.사원구분
				, B.조직권한코드
				, ISNULL(F.변경일자,'') AS 점포및직책변경일자
				, ISNULL(G.연차,'') AS 연차
				, ISNULL(G.복리,'') AS 복리
				, CONVERT(NUMERIC(2, 1),0) AS 사용연차	
				, CONVERT(NUMERIC(2, 1),0) AS 사용복리
				, CONVERT(NUMERIC(2, 1),0) AS 사용연차2
				, CONVERT(NUMERIC(2, 1),0) AS 사용복리2
		INTO	#TMP_사원정보
		FROM	F_ORG_TOPDOWN(@점포코드) AS A
				INNER JOIN 사원마스터V AS B  ON A.점포코드 =  B.직상점포코드
				LEFT OUTER JOIN 사원_상세1 AS C ON B.사원코드 = C.사원코드 
				LEFT OUTER JOIN ( SELECT 사원코드, MIN(협회등록일자) AS 최초협회등록일
								  FROM	 사원_생손보협회등록말소이력 
								  GROUP BY 사원코드) D ON B.사원코드 = D.사원코드
				LEFT OUTER JOIN ( SELECT 사원코드, MAX(CASE WHEN ISNULL(협회말소일자, '') = '' THEN '99991231' ELSE 협회말소일자 END) AS 협회말소일자
								  FROM 사원_생손보협회등록말소이력 
								  GROUP BY 사원코드
								 ) AS E ON D.사원코드 = E.사원코드
				LEFT OUTER JOIN 사원_입사신청서 AS HU2 ON B.사원코드 = HU2.입사자_사원코드
				LEFT OUTER JOIN	( SELECT 사원코드, MAX(변경일자) AS 변경일자
								  FROM 사원점포변경이력 
								  WHERE	종료년월 = '999912' 
								  AND	직책코드 IN ('00025', '00027')
								  GROUP BY 사원코드
								  ) AS F ON B.사원코드 = F.사원코드
				LEFT OUTER JOIN 사원_상세1 AS G ON B.사원코드 = G.사원코드
		WHERE	b.내근여부 = 'T'
		and		ISNULL(b.사원코드 ,'')	like '%'+ISNULL(@사원코드,'')+'%'
		and		ISNULL(b.사원명	  ,'')	like '%'+ISNULL(@사원명,'')+'%'
		and		ISNULL(b.권한코드 ,'')	like	 ISNULL(@권한코드,'')+'%'
		and		ISNULL(b.퇴직여부 ,'')	like	 ISNULL(@퇴직여부,'')+'%'
		ORDER BY 사원코드	


		-- 2. 연차 ,복리 업데이트
		UPDATE	A
		SET		A.사용연차 = ISNULL(X.사용연차,0)
		FROM	#TMP_사원정보 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.사용연차,0)) AS 사용연차
						  FROM	사원_상세1 AS A 
						  where	A.내근여부 = 'T'
						  AND	CONVERT(VARCHAR(8),GETDATE(),112) <= '20191231' -- 2019/12/31까지만 데이터 필요함
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드

		UPDATE	A
		SET		A.사용복리 = ISNULL(X.사용복리,0)
		FROM	#TMP_사원정보 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.사용복리,0)) AS 사용복리
						  FROM	사원_상세1 AS A 
						  where		A.내근여부 = 'T'
						  AND	CONVERT(VARCHAR(8),GETDATE(),112) <= '20191231' -- 2019/12/31까지만 데이터 필요함
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드


		UPDATE	A
		SET		A.사용연차2 = ISNULL(X.사용연차,0)
		FROM	#TMP_사원정보 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.휴가기간,0)) AS 사용연차
						  FROM	사원_휴가신청 AS A
						  WHERE	LEFT(휴가시작일자,4) = @조회년월
						  AND	A.휴가구분 IN ('A','C')
						  AND	A.승인상태 = '02' --승인
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드

		UPDATE	A
		SET		A.사용복리2 = ISNULL(X.사용복리,0)
		FROM	#TMP_사원정보 AS A 
		LEFT OUTER JOIN (SELECT A.사원코드
								, SUM(ISNULL(A.휴가기간,0)) AS 사용복리
						  FROM	사원_휴가신청 AS A
						  WHERE	LEFT(휴가시작일자,4) = @조회년월
						  AND	A.휴가구분 = 'B'
						  AND	A.승인상태 = '02' --승인
						  GROUP BY A.사원코드) AS X
						  ON A.사원코드 = X.사원코드

		
		-- 3. 결과
		SELECT	A.사원코드, A.사원명, A.직책코드, A.직책, A.재직여부, A.퇴직여부, A.퇴직일자, A.소속조직명, A.점포코드, A.점포명
				, A.채널, A.채널명, A.사업단, A.사업단명, A.본부, A.본부명, A.지점, A.지점명, A.센터, A.센터명, A.팀, A.팀명
				, A.이메일, A.휴대전화
		        , A.주민번호, A.주소, A.입사일자, A.위촉일자, A.위촉차월수
				, A.최초협회등록일, A.협회말소일자
				, A.직상점포코드
				, A.MENTOR사번, A.MENTOR성명
				, A.현주소우편번호, A.현주소1, A.현주소2, A.해촉일자
				, A.권한코드, A.권한명
		        , A.위촉예정일
				, A.사원구분
				, A.조직권한코드
				, A.점포및직책변경일자
				, A.연차
				, A.복리
				, A.사용연차+A.사용연차2 AS 사용연차
				, A.연차 - (A.사용연차+A.사용연차2) AS 남은연차
				, A.사용복리+A.사용복리2 AS 사용복리
				, A.복리 - (A.사용복리+A.사용복리2) AS 남은복리
		FROM	#TMP_사원정보 AS A
		
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
