





-- ==================================================
-- Author:      Y.H.Y
-- Create date: 2019-03-21
-- Description: JointWork 조회

-- exec P_JointWorkSearch_조회 '0000000617','20190301'
-- ==================================================
CREATE PROCEDURE [dbo].[P_JointWorkSearch_조회_20190730_백업]
@점포코드		AS VARCHAR(10)
,@조회년월첫일	AS VARCHAR(8)

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		BEGIN	
			--MAIN 조회(지점,MENTOR,멘티(명),JW(횟수))
			SELECT
				TMP1.본부명, TMP1.본부, TMP1.지점명, TMP1.지점, TMP1.멘토명 멘토명, TMP1.멘토사원코드 멘토사번, TMP1.멘티수, ISNULL(TMP2.JW횟수,0) jw횟수
			FROM
			(
				--멘토별 멘티수 추출
				SELECT
					TMP.본부명 본부명,TMP.본부 본부, TMP.지점명,TMP.지점,TMP.멘토명 멘토명, TMP.멘토사원코드, COUNT(멘티사원명) AS 멘티수
				FROM
				(
					SELECT  
						DISTINCT
						HU.본부명			AS 본부명
						,HU.본부			AS 본부
						,HU2.사원명			AS 멘토명
						,HU2.사원코드		AS 멘토사원코드
						,HU.지점명			AS 지점명
						,HU.지점			AS 지점
						,HU.사원명			AS 멘티사원명

					FROM 사원_JOINTWORK A

					RIGHT OUTER JOIN 사원마스터V HU ON A.멘티사원코드 = HU.사원코드					--hu.사원명 == Mentee 사원명 의미
					INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드			--조직별
					LEFT OUTER JOIN SY_HRCODE B1 ON A.JW구분 = B1.CD_CODE AND B1.CL_CODE = 'HU238'	--JointWork 구분(HU238)		, 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
					LEFT OUTER JOIN SY_HRCODE B2 ON A.결과 = B2.CD_CODE AND B2.CL_CODE = 'HU239'	--JointWork 결과처리(HU239)	, 01:신청중, 02:완료, 03:반려
					LEFT OUTER JOIN 사원마스터V HU2 ON A.멘토사번 = HU2.사원코드					--hu2.사원명 == Mentor 사원명 의미
					LEFT OUTER JOIN 사원마스터V HU3 ON A.MP사번 = HU3.사원코드						--hu3.사원명 == MP 사원명 의미
					WHERE 
						hu.재직여부 = '재직' and hu.권한코드 = '00025'	--재직인 경우만 count 처리.
						AND	ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )	--관리자는 count에서 미포함
				)TMP	--멘티수(명) 추출용
				GROUP BY 본부명,본부,지점명,지점,멘토명,멘토사원코드
			)TMP1	--TMP2(J/W횟수 추출용)와 JOIN하여 멘티수와 J/W횟수 같이 출력
			LEFT outer JOIN 
			(
				--멘티별 멘토가 승인처리한 JW횟수 추출
				SELECT  
					HU.본부명			AS 본부명
					,HU.본부			AS 본부
					,HU.지점명			AS 지점명
					,HU.지점			AS 지점
					,HU2.사원명			AS 멘토명
					,HU2.사원코드		AS 멘토사원코드
					,COUNT(CASE WHEN ISNULL(멘토코멘트,'') = '' THEN 'N' ELSE 'Y' END) JW횟수
				FROM 사원_JOINTWORK A

				INNER JOIN 사원마스터V HU ON A.멘티사원코드 = HU.사원코드						--hu.사원명 == Mentee 사원명 의미
				INNER JOIN F_ORG_TOPDOWN(@점포코드) GR ON HU.직상점포코드 = GR.점포코드			--조직별
				LEFT OUTER JOIN SY_HRCODE B1 ON A.JW구분 = B1.CD_CODE AND B1.CL_CODE = 'HU238'	--JointWork 구분(HU238)		, 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
				LEFT OUTER JOIN SY_HRCODE B2 ON A.결과 = B2.CD_CODE AND B2.CL_CODE = 'HU239'	--JointWork 결과처리(HU239)	, 01:신청중, 02:완료, 03:반려
				LEFT OUTER JOIN 사원마스터V HU2 ON A.멘토사번 = HU2.사원코드					--hu2.사원명 == Mentor 사원명 의미
				LEFT OUTER JOIN 사원마스터V HU3 ON A.MP사번 = HU3.사원코드						--hu3.사원명 == MP 사원명 의미
				WHERE 
					ISNULL(멘토코멘트,'') <> '' 
					AND 결과 = '02'	--01:신청중,02:승인,03:반려
					AND jw일자 >= CONVERT(VARCHAR,(DATENAME(YEAR,@조회년월첫일) + DATENAME(month,@조회년월첫일)+'01'),112 )
					AND jw일자 <= CONVERT(VARCHAR,(DATEADD(day, -1,DATEADD(MONTH, 1,DATENAME(YEAR,@조회년월첫일) + DATENAME(month,@조회년월첫일)+'01'))),112)
					AND	ISNULL(HU2.사원코드,'') NOT IN ( '', 'ADMIN', '130001' )	--관리자 미포함
				GROUP BY HU.본부명,HU.본부, HU.지점명, HU.지점,HU2.사원명, HU2.사원코드
			)TMP2	--TMP1(멘티수(명) 추출용)와 JOIN하여 멘티수와 J/W횟수 같이 출력
			ON TMP1.멘토사원코드 = TMP2.멘토사원코드



		END ----MAIN 조회(지점,MENTOR,멘티(명),JW(횟수)) ------------------//끝

	
    --JointWork 조회 ------------------------------//끝
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


