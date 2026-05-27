

-- =============================================
-- Author:		김정기
-- Create date: 2019-05-30
-- Description:	인사관리화면에서 상세조회

-- exec P_SawonRegMain_각화면Popup_조회 '신계약입력정지','','000014'
-- exec P_SawonRegMain_각화면Popup_조회 '활동중지대상','','000457'
-- exec P_SawonRegMain_각화면Popup_조회 '영업정지','','000954'
-- exec P_SawonRegMain_각화면Popup_조회 '자격정지','00023','000018'
-- exec P_SawonRegMain_각화면Popup_조회 '자격정지','00032','000447'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonRegMain_각화면Popup_조회]
	@업무구분	VARCHAR(20)  = ''
	,@직책코드	VARCHAR(10) = ''	
	,@사원코드	VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @업무구분 = '신계약입력정지'
	BEGIN
		SELECT	A.적용년월
				, A.사원코드
				, A.사원명
				, A.본부명
				, A.지점명
				, A.직책
				, A.권한명
				, A.사용인코드
				, A.입력정지상태
				, A.유지율
				, A.미환수수당
				, A.영윤희결과
				--, A.입력정지_사유
				, B.NM_CODE AS 입력정지사유
				, ISNULL(A.입력정지_시작일자,'') AS 시작일자
				, ISNULL(A.입력정지_종료일자,'') AS 종료일자
				, ISNULL(A.입력정지_작업자,'') AS 입력정지_작업자
				, ISNULL(A.입력해지_사유,'') AS 입력해지_사유
				, ISNULL(C.NM_CODE, '') AS 입력해지_사유명
				, ISNULL(A.입력해지_적용일자,'') AS 입력해지_적용일자
				, ISNULL(A.입력해지_작업자,'') AS 입력해지_작업자
				, ISNULL(A.등록구분,'') AS 등록구분
		FROM	사원_신계약입력정지V AS A
		LEFT OUTER JOIN
				SY_HRCODE AS B
		ON		A.입력정지_사유 = B.CD_CODE
		AND		B.CL_CODE = 'HU215'
		LEFT OUTER JOIN
				SY_HRCODE AS C
		ON		A.입력정지_사유 = C.CD_CODE
		AND		B.CL_CODE = 'HU216'
		WHERE	A.사원코드 = @사원코드
		AND		ISNULL(A.입력정지_시작일자, '') <> ''
		--AND		ISNULL(A.입력정지_종료일자, '') <> ''
		ORDER BY A.적용년월 DESC
	END

	IF @업무구분 = '활동중지대상'
	BEGIN
		SELECT	A.사원코드
				, B.본부명
				, B.지점명
				, B.사원명
				, B.권한명 AS 직책
				, B.위촉일자
				, A.신청일자
				, A.영업정지여부
				--, A.활동중지사유
				, C.NM_CODE AS 활동중지사유
				, A.활동중지개월
				, A.활동중지시작일
				, A.활동중지종료일
				, A.활동중지해제일자
				, A.강제해제일자
				, A.비고
				--, (CASE WHEN  A.활동중지해제일자  > CONVERT(VARCHAR(8),GETDATE(),112) THEN '01' ELSE '02' END) AS 활동상태구분
				, E.NM_CODE AS 활동상태구분
		FROM   사원_활동중지관리 A
		INNER JOIN 
				사원마스터v AS B (NOLOCK) 
		ON		A.사원코드 = B.사원코드 
		LEFT OUTER JOIN
				SY_HRCODE AS C
		ON		A.활동중지사유 = C.CD_CODE
		AND		C.CL_CODE = 'HU121'
		LEFT OUTER JOIN
				SY_HRCODE AS D
		ON		A.승인상태 = D.CD_CODE
		AND		D.CL_CODE = 'HU122'
		LEFT OUTER JOIN
				SY_HRCODE AS E
		ON		(CASE WHEN  A.활동중지해제일자  > CONVERT(VARCHAR(8),GETDATE(),112) THEN '01' ELSE '02' END) = E.CD_CODE
		AND		E.CL_CODE = 'HU120'
		WHERE	A.사원코드 = @사원코드
		ORDER BY A.신청일자 DESC
	END
	
	IF @업무구분 = '영업정지'
	BEGIN
		create table #tmp_FP(
		   사원코드    varchar(10), 
		   직전일년    int default 0,
		   누적점수    int default 0
		   --최종처분이후누적점수  int default 0
		 )
		 -- 직책별, 사원코드별로, 집계
		INSERT INTO #TMP_FP(사원코드, 누적점수)

		SELECT A.사원코드,ISNULL(SUM(A.제재점수),0) AS 누적점수
		FROM 사원_제재이력관리 A(NOLOCK)
		INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) B ON B.조치일자 = A.조치일자 AND B.원심_일련번호 = A.원심_일련번호
		WHERE ISNULL(A.조치일자,'') <> ''
		GROUP BY A.사원코드

		UPDATE A SET 직전일년 = 직전일년누적
		FROM #TMP_FP A
		INNER JOIN (
		SELECT B.사원코드,ISNULL(SUM(B.제재점수),0) 직전일년누적 FROM #TMP_FP A
		INNER JOIN 사원_제재이력관리 B ON A.사원코드 = B.사원코드 AND B.조치일자 BETWEEN CONVERT(VARCHAR(8),DATEADD(YEAR,-1,GETDATE()),112) AND CONVERT(VARCHAR(8),GETDATE(),112)
		INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) C ON C.조치일자 = B.조치일자 AND C.원심_일련번호 = B.원심_일련번호
		GROUP BY B.사원코드) B ON A.사원코드 = B.사원코드

		
		-- #TMP_FP 끝

		SELECT	a.귀속영윤위월 AS 영윤위회차
				, b.본부명
				, b.지점명
				, B.권한명 AS 직책
				, a.사원코드
				, b.사원명
				, a.정지시작일, a.정지종료일
				--, a.영윤위제재양정항목
				, c.NM_CODE AS 영윤위제재양정항목
				



				, a.제재기관구분
				, a.제재기관코드

				, a.위반기간시작일 , a.위반기간종료일
				, a.위반세부
				, a.비고
				, a.구분
				, a.제재양정항목
				, a.세부사항
				, a.조항
				, a.경감여부
				, a.증권번호
				, '' AS 증번건수
				, a.상위MGR상이
				, a.LMS통지
				, a.제재확정일
				, a.조치일자
				, a.위원회개최일
				, a.제재시효만료일
				, a.제재점수
				, a.재심의여부
				
				, a.최종여부
				, a.금융사고여부

				, a.Mentor AS 멘토코드
				, mentorM.사원명 AS 멘토명
				, a.MP
				, MPM.사원명 AS 지점장명
				, a.EP
				, EPM.사원명 AS	본부장명
				, b.Mentor사번 AS 마스터Mentor
				, b.MP사번 AS 마스터MP
				, b.EP사번 AS 마스터EP
				
				, TMP.직전일년 AS 직전1년제재점수
				, TMP.누적점수 AS 총제재점수

		FROM 사원_제재이력관리 a
		INNER JOIN 사원마스터V b on a.사원코드 = b.사원코드
		LEFT OUTER JOIN 사원마스터V mentorM on a.Mentor = mentorM.사원코드
		LEFT OUTER JOIN 사원마스터V MPM on a.MP = MPM.사원코드
		LEFT OUTER JOIN 사원마스터V EPM on a.EP = EPM.사원코드
		LEFT OUTER JOIN #tmp_FP TMP ON a.사원코드 = TMP.사원코드
		LEFT OUTER JOIN SY_HRCODE AS C ON A.영윤위제재양정항목 = C.CD_CODE AND C.CL_CODE = 'HU140'
		WHERE	a.사원코드 = @사원코드
		AND		a.최종여부 = 'Y'
		ORDER BY b.본부명, b.지점명,a.원심_일련번호, 사원코드,구분 , a.위반기간시작일 desc
	END

	IF @업무구분 = '자격정지'
	BEGIN
		IF @직책코드 = '00023' -- 00023 : 멘토
		BEGIN

			SELECT	평가년도+'년 '+평가반기+'월' AS 평가반기
					,B.본부명
					,B.지점명
					,A.대상사원코드 AS 사원코드
					,B.사원명
					,위촉차월        
					,멘토위임차월 AS Mentor위임차월
					,본인NMC         
					,멘티인정NMC     
					,본인신인NC      
					,멘티인정신인NC  
					,본인NMC + 본인신인NC + 멘티인정NMC +멘티인정신인NC AS 전체NMC         
					,유지율          
					,당기평가결과    
					,직전평가결과    
					--,결과반영여부
					,c.NM_CODE AS 결과반영여부
					,A.비고
					,A.시작년월  
					,E.사용인코드 AS 사용인코드
					,A.임시평가결과
			FROM	사원_평가관리_멘토자격 AS A
			INNER JOIN
					사원마스터V AS B 
			ON		A.대상사원코드 = B.사원코드
			LEFT OUTER JOIN
					사원_사용인코드 AS E 
			ON		A.대상사원코드 = E.사원코드 
			AND		보험사코드 = 'ISR112'
			LEFT OUTER JOIN
					SY_HRCODE AS C 
			ON		A.결과반영여부 = C.CD_CODE 
			AND		C.CL_CODE = 'HU217'
			AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자  	
			WHERE	A.대상사원코드 = @사원코드
			ORDER BY A.평가년도 DESC, A.평가반기 DESC

		END ELSE -- 00032 : 독립
		BEGIN
			
			SELECT	평가년도+'년 '+평가분기+'월' AS 평가분기
					,B.본부명
					,B.지점명
					,대상사원코드 AS 사원코드
					,B.사원명
					,E.사용인코드   
					,위촉차월       
					,독립FP위임차월 
					,본인NMC        
					,본인신인NC     
					,전체업적       
					,유지율         
					,전전분기평가결과
					,전분기평가결과 
					,당기평가결과
					--,결과반영여부
					,c.NM_CODE AS 결과반영여부  
					,A.비고 
					,A.시작년월
					,A.임시평가결과   
			FROM	사원_평가관리_독립FP자격 A
			INNER JOIN	
					사원마스터V AS B 
			ON		A.대상사원코드 = B.사원코드
			LEFT OUTER JOIN
					사원_사용인코드 AS E 
			ON		A.대상사원코드 = E.사원코드 
			AND		보험사코드 = 'ISR112'
			LEFT OUTER JOIN
					SY_HRCODE AS C 
			ON		A.결과반영여부 = C.CD_CODE 
			AND		C.CL_CODE = 'HU217'
			AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자  
			WHERE	A.대상사원코드 = @사원코드
			ORDER BY A.평가년도 DESC, A.평가분기 DESC
			
		END
	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
